// SQL off the game's thread: on GMJobs' threads when the game has that extension, else on one thread of our own.
// On HTML5 a Web Worker does what only reads, with a copy of the database (tools/web/bridge.js); the rest runs between two frames.
#include "sq_packed.h"

#if !defined(__EMSCRIPTEN__)
#include "gmjobs.h"

#include <algorithm>
#include <thread>
#else
#include "sq_web.h"
#endif

namespace gmsqlite
{

namespace
{

void finish(const std::shared_ptr<Job>& j, Outcome&& o)
{
    if (j->done)
        j->done(j->id, std::move(o));
}

void finishCancelled(const std::shared_ptr<Job>& j)
{
    Outcome o;
    o.error.set(Cancelled, "cancelled");
    finish(j, std::move(o));
}

void perform(Job& j, Connection& c, Outcome& o)
{
    if (j.kind == JobRun)
        c.run(j.request, o);
    else if (j.kind == JobScript)
        c.script(j.request.sql, o);
    else
    {
        const double start = nowMs();
        backupTo(c.handle(), j.request.sql, &j.cancel, 30000, o.error);
        o.milliseconds = nowMs() - start;
    }
}

#if !defined(__EMSCRIPTEN__)

// --- our own thread --------------------------------------------------------------------------------------------------
struct Threads
{
    std::mutex lock;
    std::condition_variable wake;
    std::deque<std::shared_ptr<Lane>> lanes;
    std::thread thread;
    bool running = false, stop = false;
    std::vector<gmjobs_id> tickets; // of GMJobs

    void work()
    {
        std::unique_lock<std::mutex> l(lock);
        while (!stop)
        {
            if (lanes.empty())
            {
                wake.wait(l);
                continue;
            }
            std::shared_ptr<Lane> lane = std::move(lanes.front());
            lanes.pop_front();
            l.unlock();
            const bool more = lane->step();
            l.lock();
            if (more)
                lanes.push_back(std::move(lane)); // the databases take turns
        }
    }
};

Threads& threads()
{
    static Threads* t = new Threads(); // never destroyed: the game may end without telling
    return *t;
}

const gmjobs_table* pool()
{
    const gmjobs_table* g = gmjobs_api();
    return g && g->worker_count() > 0 ? g : nullptr;
}

gmjobs_step GMJOBS_CALL poolStep(gmjobs_ctx*, void* user) { return (*static_cast<std::shared_ptr<Lane>*>(user))->step() ? GMJOBS_MORE : GMJOBS_DONE; }

void GMJOBS_CALL poolEnd(gmjobs_id id, int status, void* user)
{
    auto* lane = static_cast<std::shared_ptr<Lane>*>(user);
    if (status != GMJOBS_STATUS_DONE)
        (*lane)->dropped();
    delete lane;
    Threads& t = threads();
    std::lock_guard<std::mutex> l(t.lock);
    t.tickets.erase(std::remove(t.tickets.begin(), t.tickets.end(), id), t.tickets.end());
}

void schedule(std::shared_ptr<Lane> lane)
{
    Threads& t = threads();
    std::unique_lock<std::mutex> l(t.lock);
    if (const gmjobs_table* g = pool())
    {
        l.unlock();
        gmjobs_desc d = GMJOBS_DESC_INIT;
        d.name = "sqlite";
        d.step = poolStep;
        d.finish = poolEnd;
        auto* user = new std::shared_ptr<Lane>(lane);
        d.user = user;
        const gmjobs_id id = g->submit(&d);
        l.lock();
        if (id)
        {
            if (g->status(id) < GMJOBS_STATUS_DONE && g->status(id) != GMJOBS_STATUS_NONE)
                t.tickets.push_back(id);
            return;
        }
        delete user;
    }
    t.lanes.push_back(std::move(lane));
    if (!t.running)
    {
        if (t.thread.joinable())
            t.thread.join();
        t.stop = false;
        t.running = true;
        t.thread = std::thread([&t] { t.work(); });
    }
    t.wake.notify_one();
}

#else

void schedule(const std::shared_ptr<Lane>&) { webPumpSoon(); }

#endif

} // namespace

bool usesGmJobs()
{
#if defined(__EMSCRIPTEN__)
    return false;
#else
    return pool() != nullptr;
#endif
}

void stopThreads()
{
#if !defined(__EMSCRIPTEN__)
    Threads& t = threads();
    std::vector<gmjobs_id> tickets;
    {
        std::lock_guard<std::mutex> l(t.lock);
        t.stop = true;
        tickets = t.tickets;
        t.wake.notify_all();
    }
    if (t.thread.joinable())
        t.thread.join();
    t.running = false;
    t.lanes.clear();
    if (const gmjobs_table* g = gmjobs_api())
        for (const gmjobs_id id : tickets)
        {
            g->cancel(id);
            g->wait(id, 10000);
        }
#endif
}

// ---------------------------------------------------------------------------------------------------------------------

void Lane::add(std::shared_ptr<Job> job)
{
    bool start;
    {
        std::lock_guard<std::mutex> l(m_lock);
        m_waiting.push_back(std::move(job));
        start = !m_scheduled;
        m_scheduled = true;
    }
    if (start)
        schedule(shared_from_this());
}

int Lane::count()
{
    std::lock_guard<std::mutex> l(m_lock);
    return static_cast<int>(m_waiting.size()) + (m_active ? 1 : 0);
}

void Lane::change(const Location& where, const Settings& s)
{
    std::lock_guard<std::mutex> l(m_lock);
    m_where = where;
    m_where.create = false;
    m_settings = s;
    m_changed = true;
}

bool Lane::cancel(u64 id)
{
    std::shared_ptr<Job> waiting;
    {
        std::lock_guard<std::mutex> l(m_lock);
        for (auto it = m_waiting.begin(); it != m_waiting.end(); ++it)
            if ((*it)->id == id)
            {
                waiting = std::move(*it);
                m_waiting.erase(it);
                break;
            }
        if (!waiting)
        {
            if (!m_active || m_active->id != id)
                return false;
            m_active->cancel = true;
#if defined(__EMSCRIPTEN__)
            waiting = std::move(m_active);
            m_active = nullptr;
            gmsq_remote_cancel(static_cast<double>(id));
            webPumpSoon();
#else
            return true;
#endif
        }
    }
    finishCancelled(waiting);
    return true;
}

void Lane::stop()
{
    std::deque<std::shared_ptr<Job>> dropped;
    {
        std::unique_lock<std::mutex> l(m_lock);
        dropped.swap(m_waiting);
#if defined(__EMSCRIPTEN__)
        if (m_active)
        {
            gmsq_remote_cancel(static_cast<double>(m_active->id));
            dropped.push_front(std::move(m_active));
            m_active = nullptr;
        }
        m_scheduled = false;
#else
        if (m_active)
            m_active->cancel = true;
        m_quiet.wait(l, [this] { return !m_active; });
#endif
        m_own.close();
    }
    for (const auto& j : dropped)
        finishCancelled(j);
}

void Lane::dropped()
{
    std::deque<std::shared_ptr<Job>> all;
    {
        std::lock_guard<std::mutex> l(m_lock);
        all.swap(m_waiting);
        m_scheduled = false;
    }
    for (const auto& j : all)
        finishCancelled(j);
}

#if !defined(__EMSCRIPTEN__)

bool Lane::step()
{
    std::shared_ptr<Job> job;
    Location where;
    Settings settings;
    bool changed;
    {
        std::lock_guard<std::mutex> l(m_lock);
        if (m_waiting.empty())
        {
            m_scheduled = false;
            return false;
        }
        job = std::move(m_waiting.front());
        m_waiting.pop_front();
        m_active = job;
        where = m_where;
        settings = m_settings;
        changed = m_changed;
        m_changed = false;
    }
    Outcome o;
    if (!m_own.handle())
        m_own.open(where, settings, true, o.error);
    else if (changed)
        m_own.apply(settings, false, o.error);
    if (o.error.code == Ok)
    {
        m_own.guard(&job->cancel, 0);
        perform(*job, m_own, o);
        m_own.guard(nullptr, 0);
    }
    {
        std::lock_guard<std::mutex> l(m_lock);
        m_active = nullptr;
        m_quiet.notify_all();
    }
    finish(job, std::move(o));
    return true;
}

#else

bool Lane::step() { return turn(); }

bool Lane::turn()
{
    if (m_waiting.empty())
    {
        m_scheduled = false;
        return false;
    }
    // Its own transaction may be open for some frames: a job neither sees nor joins it
    if (m_active || !game || !sqlite3_get_autocommit(game->handle()))
        return false;
    std::shared_ptr<Job> job = std::move(m_waiting.front());
    m_waiting.pop_front();
    if (job->kind == JobRun && file && !job->here)
    {
        ErrorInfo e;
        sqlite3_stmt* s = game->take(job->request.sql, e);
        const bool reads = s && sqlite3_stmt_readonly(s);
        if (s)
            game->release(s);
        if (reads)
        {
            Bytes request;
            writeRequest(job->request, game->settings.int64Always, request);
            m_active = job; // answer() may come at once
            if (webRemote(job->id, file, request))
                return true;
            m_active = nullptr;
        }
    }
    Outcome o;
    perform(*job, *game, o);
    finish(job, std::move(o));
    return true;
}

void Lane::answer(u64 id, const u8* p, std::size_t n)
{
    if (!m_active || m_active->id != id)
        return;
    std::shared_ptr<Job> job = std::move(m_active);
    m_active = nullptr;
    webPumpSoon();
    Outcome o;
    // An error may only mean that the copy has less, such as temporary tables: the real one decides
    if (!p || !readOutcome(p, n, o) || o.error.code == Error)
    {
        job->here = true;
        m_waiting.push_front(std::move(job));
        return;
    }
    finish(job, std::move(o));
}

#endif

} // namespace gmsqlite
