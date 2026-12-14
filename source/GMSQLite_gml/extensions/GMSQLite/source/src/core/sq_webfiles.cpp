// HTML5: files are in WebAssembly's memory. After each commit tools/web/bridge.js stores the parts that changed in the
// browser's IndexedDB, all of one commit in one IndexedDB transaction, so what is stored is always a state between two commits.
#if defined(__EMSCRIPTEN__)
#include "sq_packed.h"
#include "sq_web.h"

#include <algorithm>
#include <cstdlib>
#include <ctime>
#include <unistd.h>

namespace gmsqlite
{

namespace
{

constexpr std::size_t kPart = 16384; // what is stored together: docs/HTML5.md has the measurements

struct File
{
    int id = 0;
    std::string name;
    u8* data = nullptr;
    std::size_t size = 0, capacity = 0;
    std::vector<u8> dirty; // a flag for each part
    bool changed = false;  // something is dirty, or the size is another one
    bool stored = false;   // a database of the game, not one in memory
    bool saving = false;
    bool strict = false; // SqliteSafety.Full: the browser waits for the disk
    int error = 0;
    std::vector<u32> taken; // the parts that are on their way
    double version = 1;     // of what is committed
    bool written = false;   // since the lock
    int opens = 0, readers = 0;
    void* writer = nullptr; // who has the right to write

    ~File() { std::free(data); }
    bool resize(std::size_t n)
    {
        if (n > capacity)
        {
            const std::size_t more = std::max(n + n / 2, std::size_t(65536));
            auto* p = static_cast<u8*>(std::realloc(data, more));
            std::size_t got = more;
            if (!p)
            {
                p = static_cast<u8*>(std::realloc(data, n));
                got = n;
            }
            if (!p)
                return false;
            data = p;
            capacity = got;
        }
        if (n > size)
            std::memset(data + size, 0, n - size);
        size = n;
        dirty.resize((n + kPart - 1) / kPart, 1);
        return true;
    }
    void mark(std::size_t from, std::size_t n)
    {
        for (std::size_t i = from / kPart; n && i <= (from + n - 1) / kPart; i++)
            dirty[i] = 1;
        changed = true;
    }
    bool clean() const { return !changed && !saving; }
};

struct Web
{
    std::map<std::string, std::unique_ptr<File>> files;
    int lastId = 0;
    int state = StorageLoading;
    std::string game;
    std::vector<std::function<void()>> ready;
    std::vector<std::pair<std::string, std::function<void(int)>>> saved;
    std::vector<u32> list; // for gmsq_file_take
    bool pumping = false;
};
Web& web()
{
    static Web* w = new Web();
    return *w;
}

File* byId(int id)
{
    for (auto& f : web().files)
        if (f.second->id == id)
            return f.second.get();
    return nullptr;
}
File* byName(const std::string& name)
{
    const auto it = web().files.find(name);
    return it == web().files.end() ? nullptr : it->second.get();
}
File& makeFile(const std::string& name)
{
    auto f = std::make_unique<File>();
    f->id = ++web().lastId;
    f->name = name;
    File& r = *f;
    web().files[name] = std::move(f);
    return r;
}

void changedStore(File& f)
{
    if (f.stored && f.changed)
        gmsq_store_changed(f.id);
}

void tellSaved()
{
    auto& all = web().saved;
    for (std::size_t i = 0; i < all.size();)
    {
        File* f = byName(all[i].first);
        if (f && !f->clean() && !f->error && web().state == StorageBrowser)
        {
            i++;
            continue;
        }
        const auto call = std::move(all[i].second);
        const int code = f ? f->error : 0;
        all.erase(all.begin() + static_cast<std::ptrdiff_t>(i));
        call(web().state == StorageMemoryOnly ? int(Full) : code);
    }
}

// --- SQLite's side ---------------------------------------------------------------------------------------------------

struct Open
{
    sqlite3_file base;
    File* f;
    int lock;
    bool temporary;
};
Open* self(sqlite3_file* p) { return reinterpret_cast<Open*>(p); }

int xClose(sqlite3_file* p)
{
    Open* o = self(p);
    File* f = o->f;
    if (f && --f->opens == 0 && (o->temporary || f->name[0] == '/'))
        web().files.erase(f->name); // in memory only
    o->f = nullptr;
    return SQLITE_OK;
}
int xRead(sqlite3_file* p, void* out, int n, sqlite3_int64 at)
{
    const File* f = self(p)->f;
    const std::size_t from = static_cast<std::size_t>(at), want = static_cast<std::size_t>(n);
    const std::size_t has = from < f->size ? std::min(want, f->size - from) : 0;
    if (has)
        std::memcpy(out, f->data + from, has);
    if (has == want)
        return SQLITE_OK;
    std::memset(static_cast<u8*>(out) + has, 0, want - has);
    return SQLITE_IOERR_SHORT_READ;
}
int xWrite(sqlite3_file* p, const void* in, int n, sqlite3_int64 at)
{
    File* f = self(p)->f;
    const std::size_t from = static_cast<std::size_t>(at), size = static_cast<std::size_t>(n);
    if (from + size > f->size && !f->resize(from + size))
        return SQLITE_FULL;
    std::memcpy(f->data + from, in, size);
    f->mark(from, size);
    f->written = true;
    return SQLITE_OK;
}
int xTruncate(sqlite3_file* p, sqlite3_int64 size)
{
    File* f = self(p)->f;
    if (!f->resize(static_cast<std::size_t>(size)))
        return SQLITE_FULL;
    f->changed = f->written = true;
    return SQLITE_OK;
}
int xSync(sqlite3_file*, int) { return SQLITE_OK; }
int xFileSize(sqlite3_file* p, sqlite3_int64* out)
{
    *out = static_cast<sqlite3_int64>(self(p)->f->size);
    return SQLITE_OK;
}
int xLock(sqlite3_file* p, int level)
{
    Open* o = self(p);
    File* f = o->f;
    if (level <= o->lock)
        return SQLITE_OK;
    if (f->writer && f->writer != o && (level >= SQLITE_LOCK_RESERVED || static_cast<Open*>(f->writer)->lock >= SQLITE_LOCK_PENDING))
        return SQLITE_BUSY;
    if (level >= SQLITE_LOCK_PENDING && f->readers > (o->lock >= SQLITE_LOCK_SHARED ? 1 : 0))
        return SQLITE_BUSY;
    if (o->lock == SQLITE_LOCK_NONE)
        f->readers++;
    if (level >= SQLITE_LOCK_RESERVED)
        f->writer = o;
    o->lock = level;
    return SQLITE_OK;
}
int xUnlock(sqlite3_file* p, int level)
{
    Open* o = self(p);
    File* f = o->f;
    if (level >= o->lock)
        return SQLITE_OK;
    if (f->writer == o && level < SQLITE_LOCK_RESERVED)
    {
        f->writer = nullptr;
        if (f->written)
        {
            f->written = false;
            f->version++;
            changedStore(*f);
        }
    }
    if (level == SQLITE_LOCK_NONE)
        f->readers--;
    o->lock = level;
    return SQLITE_OK;
}
int xCheckReservedLock(sqlite3_file* p, int* out)
{
    *out = self(p)->f->writer != nullptr;
    return SQLITE_OK;
}
int xFileControl(sqlite3_file*, int, void*) { return SQLITE_NOTFOUND; }
int xSectorSize(sqlite3_file*) { return 4096; }
int xDeviceCharacteristics(sqlite3_file*) { return SQLITE_IOCAP_ATOMIC | SQLITE_IOCAP_SAFE_APPEND | SQLITE_IOCAP_SEQUENTIAL | SQLITE_IOCAP_POWERSAFE_OVERWRITE; }

const sqlite3_io_methods kMethods = {1,         xClose,    xRead,   xWrite,  xTruncate, xSync, xFileSize, xLock, xUnlock, xCheckReservedLock, xFileControl, xSectorSize, xDeviceCharacteristics,
                                     nullptr, nullptr, nullptr, nullptr, nullptr, nullptr};

int vOpen(sqlite3_vfs*, const char* name, sqlite3_file* p, int flags, int* out)
{
    Open* o = self(p);
    std::memset(o, 0, sizeof *o);
    static int temps = 0;
    const std::string n = name ? std::string(name) : "/temp_" + std::to_string(++temps);
    File* f = byName(n);
    if (!f)
    {
        if (!(flags & SQLITE_OPEN_CREATE) && name)
            return SQLITE_CANTOPEN;
        f = &makeFile(n);
        // names of the game have no / in front: one in memory has
        f->stored = (flags & SQLITE_OPEN_MAIN_DB) && n[0] != '/' && n.find(".gmsqlite-new") == std::string::npos;
    }
    f->opens++;
    o->f = f;
    o->temporary = !name || (flags & SQLITE_OPEN_DELETEONCLOSE);
    o->base.pMethods = &kMethods;
    if (out)
        *out = flags;
    return SQLITE_OK;
}
int vDelete(sqlite3_vfs*, const char* name, int)
{
    web().files.erase(name);
    return SQLITE_OK;
}
int vAccess(sqlite3_vfs*, const char* name, int, int* out)
{
    *out = byName(name) != nullptr;
    return SQLITE_OK;
}
int vFullPathname(sqlite3_vfs*, const char* name, int n, char* out)
{
    sqlite3_snprintf(n, out, "%s", name);
    return SQLITE_OK;
}
int vRandomness(sqlite3_vfs*, int n, char* out)
{
    for (int i = 0; i < n; i += 256)
        getentropy(out + i, static_cast<std::size_t>(std::min(256, n - i)));
    return n;
}
int vSleep(sqlite3_vfs*, int) { return 0; }
int vCurrentTimeInt64(sqlite3_vfs*, sqlite3_int64* out)
{
    struct timespec t;
    clock_gettime(CLOCK_REALTIME, &t);
    *out = 210866760000000LL + static_cast<sqlite3_int64>(t.tv_sec) * 1000 + t.tv_nsec / 1000000;
    return SQLITE_OK;
}
int vCurrentTime(sqlite3_vfs* v, double* out)
{
    sqlite3_int64 t;
    vCurrentTimeInt64(v, &t);
    *out = static_cast<double>(t) / 86400000.0;
    return SQLITE_OK;
}
int vGetLastError(sqlite3_vfs*, int, char*) { return 0; }

sqlite3_vfs kVfs = {2,       sizeof(Open),  1024,    nullptr,     "gmsqlite", nullptr,      vOpen,         vDelete,          vAccess, vFullPathname, nullptr,
                    nullptr, nullptr, nullptr, vRandomness, vSleep,     vCurrentTime, vGetLastError, vCurrentTimeInt64, nullptr, nullptr,       nullptr};

} // namespace

// --- sq_core.h -------------------------------------------------------------------------------------------------------

Folders& folders()
{
    static Folders* f = new Folders();
    return *f;
}
const char* vfsName() { return "gmsqlite"; }
bool isAbsolute(std::string_view) { return false; }
std::string savePath(std::string_view name)
{
    std::string n(name);
    std::replace(n.begin(), n.end(), '\\', '/');
    while (!n.empty() && n[0] == '/')
        n.erase(0, 1);
    return n;
}
std::string includedPath(std::string_view) { return {}; }
bool includedNeedsGame() { return true; }
bool includedFromApk(std::string_view, std::vector<unsigned char>&) { return false; }
bool fileExists(const std::string& path) { return byName(path) != nullptr; }
bool fileRead(const std::string& path, Bytes& out)
{
    const File* f = byName(path);
    if (f)
        out.assign(f->data, f->data + f->size);
    return f != nullptr;
}
bool makeFolderFor(const std::string&) { return true; }
void fileRemove(const std::string& path)
{
    const File* f = byName(path);
    if (!f)
        return;
    if (f->stored)
        gmsq_store_delete(path.c_str());
    web().files.erase(path);
}
bool fileWriteWhole(const std::string& path, const u8* data, std::size_t size, std::string& why)
{
    File* f = byName(path);
    if (!f)
        f = &makeFile(path);
    if (!f->resize(0) || !f->resize(size))
    {
        why = "not enough memory";
        return false;
    }
    if (size)
        std::memcpy(f->data, data, size);
    if (size > 19 && data[18] == 2)
        f->data[18] = f->data[19] = 1; // the mark of a write-ahead log, which isn't used here
    f->stored = true;
    f->mark(0, size);
    f->changed = true;
    f->version++;
    changedStore(*f);
    return true;
}
bool fileReplace(const std::string& from, const std::string& to, std::string& why)
{
    const File* f = byName(from);
    if (!f)
    {
        why = "it is not there";
        return false;
    }
    const bool ok = fileWriteWhole(to, f->data, f->size, why);
    web().files.erase(from);
    return ok;
}

StorageInfo storageInfo()
{
    StorageInfo i;
    i.state = web().state;
    for (const auto& p : web().files)
    {
        const File& f = *p.second;
        if (!f.stored)
            continue;
        i.bytes += static_cast<double>(f.size);
        i.saving = i.saving || (web().state == StorageBrowser && !f.clean());
        if (f.error)
            i.error = f.error;
    }
    return i;
}
bool storageReady() { return web().state != StorageLoading; }
void storageStart(const std::string& game)
{
    if (web().game == game && !game.empty())
        return;
    web().game = game;
    web().state = StorageLoading;
    gmsq_store_start(game.c_str());
}
void whenReady(std::function<void()> f)
{
    if (storageReady())
        f();
    else
        web().ready.push_back(std::move(f));
}
void whenSaved(const std::string& path, std::function<void(int)> f)
{
    File* file = byName(path);
    if (file && file->error && file->error != StorageConflict)
    {
        file->error = 0; // try again
        changedStore(*file);
    }
    web().saved.emplace_back(path, std::move(f));
    webPumpSoon();
}

void storageStrict(const std::string& path, bool strict)
{
    if (File* f = byName(path))
        f->strict = strict;
}

void webPumpSoon(int ms)
{
    if (web().pumping && ms > 0)
        return;
    web().pumping = true;
    gmsq_later(ms);
}

bool webRemote(u64 job, sqlite3_file* file, const Bytes& request)
{
    const File* f = self(file)->f;
    return gmsq_remote(static_cast<double>(job), f->id, f->version, f->data, f->size, request.data(), request.size()) != 0;
}

} // namespace gmsqlite

// --- called by SQLite and by the bridge ------------------------------------------------------------------------------

using namespace gmsqlite;

#define WEB_EXPORT extern "C" __attribute__((used, visibility("default")))

extern "C" int sqlite3_os_init(void) { return sqlite3_vfs_register(&kVfs, 1); }
extern "C" int sqlite3_os_end(void) { return SQLITE_OK; }
extern "C" struct tm* gmsq_localtime(const time_t* t, struct tm* out)
{
    const time_t there = *t + static_cast<time_t>(gmsq_zone(static_cast<double>(*t)));
    return gmtime_r(&there, out);
}

// Between two frames: jobs, and answers about saving
WEB_EXPORT void gmsq_pump()
{
    web().pumping = false;
    tellSaved();
    const double end = nowMs() + 4;
    int again = 0;
    for (const auto& d : store().databases)
    {
        bool more = true;
        while (more && nowMs() < end)
            more = d.second->lane->turn();
        if (more)
            again = 1; // after the browser did something else
        else if (!again && d.second->lane->count() > 0 && !sqlite3_get_autocommit(d.second->main.handle()))
            again = 8; // the game's transaction is open
    }
    if (again)
        webPumpSoon(again);
}

// Memory for a file that the browser had. The bridge fills it
WEB_EXPORT u8* gmsq_file_new(const char* name, unsigned size)
{
    File& f = makeFile(name);
    f.stored = true;
    return f.resize(size) ? f.data : nullptr;
}
WEB_EXPORT void gmsq_store_ready(int state)
{
    web().state = state;
    if (state == StorageMemoryOnly)
        for (auto& f : web().files)
            f.second->changed = false;
    auto waiting = std::move(web().ready);
    web().ready.clear();
    for (const auto& f : waiting)
        f();
}
WEB_EXPORT int gmsq_store_state() { return web().state; }

// What has to be stored: name, data, size, size of a part, wait for the disk, how many parts, their numbers. 0 = nothing now
WEB_EXPORT u32* gmsq_file_take(int id)
{
    File* f = byId(id);
    if (!f || !f->stored || !f->changed || f->saving || f->writer || f->error == StorageConflict)
        return nullptr; // a writer is in the middle: xUnlock tells again
    f->taken.clear();
    for (std::size_t i = 0; i < f->dirty.size(); i++)
        if (f->dirty[i])
            f->taken.push_back(static_cast<u32>(i));
    std::fill(f->dirty.begin(), f->dirty.end(), u8(0));
    f->changed = false;
    f->saving = true;
    auto& l = web().list;
    l = {static_cast<u32>(reinterpret_cast<std::uintptr_t>(f->name.c_str())), static_cast<u32>(reinterpret_cast<std::uintptr_t>(f->data)), static_cast<u32>(f->size), static_cast<u32>(kPart),
         static_cast<u32>(f->strict), static_cast<u32>(f->taken.size())};
    l.insert(l.end(), f->taken.begin(), f->taken.end());
    return l.data();
}
// code: 0 = stored
WEB_EXPORT void gmsq_file_done(int id, int code)
{
    File* f = byId(id);
    if (f)
    {
        f->saving = false;
        f->error = code;
        if (code)
        {
            for (const u32 i : f->taken)
                if (i < f->dirty.size())
                    f->dirty[i] = 1;
            f->changed = true;
        }
    }
    if (!web().saved.empty())
        webPumpSoon();
    if (f && !code && f->changed)
        changedStore(*f);
}

WEB_EXPORT void gmsq_remote_done(double job, const u8* p, unsigned n)
{
    const u64 id = static_cast<u64>(job);
    for (const auto& d : store().databases)
        d.second->lane->answer(id, p, n);
}

// Inside a Web Worker: the copy of a database, which the bridge puts into `data` (malloc), and a request for it
WEB_EXPORT u32* gmsq_worker_run(u8* data, unsigned size, int fresh, const u8* request, unsigned bytes)
{
    static Connection* c = nullptr;
    static Bytes* out = nullptr;
    static u32 answer[2];
    if (!c)
    {
        c = new Connection();
        out = new Bytes();
    }
    Outcome o;
    if (fresh)
    {
        c->close();
        web().files.erase("/copy");
        File& f = makeFile("/copy");
        f.data = data;
        f.size = f.capacity = size;
        f.dirty.resize((size + kPart - 1) / kPart);
        f.opens = 1; // stays when the connection closes
        Location w;
        w.path = "/copy";
        w.readOnly = true;
        c->open(w, Settings(), false, o.error);
    }
    Request r;
    bool int64Always = false;
    if (o.error.code == Ok && readRequest(request, bytes, r, int64Always))
    {
        c->settings.int64Always = int64Always;
        c->run(r, o);
    }
    out->clear();
    writeOutcome(o, *out);
    answer[0] = static_cast<u32>(reinterpret_cast<std::uintptr_t>(out->data()));
    answer[1] = static_cast<u32>(out->size());
    return answer;
}
#endif
