// GMSQLite's functions for GameMaker, over the engine in src/core. spec.gmidl describes each of them
#include "GMSQLite_native.h"

#include "core/sq_core.h"
#include "core/sq_packed.h"
#include "core/sq_web.h"

#include <algorithm>
#include <cmath>

using namespace gmsqlite;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

namespace
{

constexpr const char* kVersion = "1.0.0";
constexpr int kAskedGame = 16; // __sqlite_open: there is no included file, GameMaker looked

double real(u64 v) { return static_cast<double>(v); }

// HTML5: GameMaker's buffers are copied into WebAssembly's memory and back. These two say how much of one
#if defined(__EMSCRIPTEN__)
extern "C" void gmsq_reading(const void* p, double from, double size);
extern "C" void gmsq_written(const void* p, double from, double size);
void reading(const GMBuffer& b, double from, double size) { gmsq_reading(b.data(), from, size); }
void written(const GMBuffer& b, double from, double size) { gmsq_written(b.data(), from, size); }
#else
void reading(const GMBuffer&, double, double) {}
void written(const GMBuffer&, double, double) {}
#endif

struct Span
{
    u8* p = nullptr;
    std::size_t n = 0;
    explicit operator bool() const { return p != nullptr; }
};

// Part of a buffer that has to be inside it. size -1 = to the end
Span part(const GMBuffer& b, double offset, double size)
{
    const double all = static_cast<double>(b.length());
    if (!b.data())
    {
        fail(InvalidArgument, "this is not a buffer, or it is empty");
        return {};
    }
    if (size < 0)
        size = all - offset;
    if (!(offset >= 0) || !(size >= 0) || offset + size > all)
    {
        fail(InvalidArgument, "the buffer has " + std::to_string(static_cast<u64>(all)) + " bytes: the offset or the size goes beyond");
        return {};
    }
    return {static_cast<u8*>(b.data()) + static_cast<std::size_t>(offset), static_cast<std::size_t>(size)};
}

double copyOut(const u8* from, std::size_t size, const GMBuffer& b, double offset)
{
    const double room = b.data() && offset >= 0 ? static_cast<double>(b.length()) - offset : 0;
    if (!(room >= static_cast<double>(size)))
        return fail(BufferTooSmall, "the buffer needs " + std::to_string(size) + " bytes from the offset on");
    if (size)
    {
        std::memcpy(static_cast<u8*>(b.data()) + static_cast<std::size_t>(offset), from, size);
        written(b, offset, static_cast<double>(size));
    }
    return static_cast<double>(size);
}

// The time limit of the game's calls
struct Guard
{
    Connection& c;
    explicit Guard(Connection& connection) : c(connection)
    {
        if (c.settings.timeLimit > 0)
            c.guard(nullptr, c.settings.timeLimit);
    }
    ~Guard()
    {
        if (c.settings.timeLimit > 0)
            c.guard(nullptr, 0);
    }
};

bool ready()
{
    if (storageReady())
        return true;
    fail(NotReady, "the browser is still reading what it stored: wait for sqlite_is_ready() or use sqlite_on_ready()");
    return false;
}

bool goodName(std::string_view name)
{
    if (!name.empty())
        return true;
    fail(InvalidArgument, "the name of the file is empty");
    return false;
}

// The first column of all rows, one line for each
std::string pragma(Connection& c, const char* sql)
{
    static const u8 none[9] = {1, 0, 0, 0, 0, 0, 0, 0, 0}; // one set of no values
    Outcome o;
    c.run(sql, none, sizeof none, {}, o);
    if (o.error.code != Ok)
    {
        lastError() = o.error;
        return {};
    }
    Reader r(o.packed.data(), o.packed.size());
    const u32 columns = r.get<u32>();
    for (u32 i = 0; i < columns; i++)
        r.text();
    std::string all;
    for (u32 rows = r.get<u32>(); rows > 0 && r.ok(); rows--)
    {
        const u8 type = r.get<u8>();
        if (type != CellText || columns != 1)
            break;
        all += (all.empty() ? "" : "\n") + std::string(r.text());
    }
    return all;
}

double nothing(int code, std::string message, int extended = 0)
{
    fail(code, std::move(message), extended);
    return 0;
}

double openSaved(const std::string& path, bool create, bool readOnly)
{
    Location w;
    w.path = path;
    w.create = create;
    w.readOnly = readOnly;
    if (create)
        makeFolderFor(path);
    return openDatabase(w, path, Settings());
}

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------

std::string sqlite_get_version() { return std::string("GMSQLite ") + kVersion + " (SQLite " + sqlite3_libversion() + ")"; }

bool sqlite_is_ready() { return storageReady(); }

std::int32_t sqlite_on_ready(const GMFunction& callback)
{
    succeed();
    whenReady([callback] { callback.call(); });
    return Ok;
}

gm_structs::SqliteInfo sqlite_get_info()
{
    gm_structs::SqliteInfo i{};
    i.databases = real(store().databases.size());
    i.statements = real(store().statements.size());
    {
        std::lock_guard<std::mutex> l(store().resultLock);
        i.results = real(store().results.size());
    }
    for (const auto& d : store().databases)
        i.jobs += d.second->lane->count();
    i.gmjobs = usesGmJobs();
    return i;
}

gm_structs::SqliteStorageInfo sqlite_get_storage()
{
    const StorageInfo s = storageInfo();
    gm_structs::SqliteStorageInfo i{};
    i.state = s.state;
    i.saving = s.saving;
    i.error = s.error;
    i.bytes = s.bytes;
    return i;
}

std::int32_t sqlite_shutdown()
{
    closeAll();
    succeed();
    return Ok;
}

std::int32_t __sqlite_set_folders(std::string_view save, std::string_view included, std::string_view game)
{
    const auto folder = [](std::string_view f) {
        std::string t(f);
        if (!t.empty() && t.back() != '/' && t.back() != '\\')
            t += '/';
        return t;
    };
    folders().save = folder(save);
    folders().included = folder(included);
    storageStart(std::string(game));
    succeed();
    return Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// The last error
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t sqlite_last_error_code() { return lastError().code; }
std::string sqlite_last_error() { return lastError().message; }
std::int32_t sqlite_last_error_extended() { return lastError().extended; }
std::int32_t sqlite_last_error_position() { return lastError().position; }
std::int32_t sqlite_last_error_line() { return lastError().line; }
std::int32_t sqlite_last_error_column() { return lastError().column; }
std::string sqlite_last_error_sql() { return lastError().sql; }
std::int32_t __sqlite_fail(std::int32_t code, std::string_view message) { return fail(code, std::string(message)); }
std::string sqlite_error_name(std::int32_t code) { return codeName(code); }

// ---------------------------------------------------------------------------------------------------------------------
// Databases
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
// The bytes of an included file that C++ has no path for
double openIncluded(std::string_view name, int mode, const u8* p, std::size_t n)
{
    if ((mode & 3) == 0)
    {
        const std::string saved = savePath(name);
        std::string why;
        if (!fileWriteWhole(saved, p, n, why))
            return nothing(CannotOpen, "can't write " + saved + ": " + why);
        return openSaved(saved, false, false);
    }
    const double id = openMemory(p, n);
    if (Database* db = id > 0 ? findDatabase(id) : nullptr)
    {
        db->shownPath = std::string(name);
        db->where.readOnly = true;
        db->main.exec("PRAGMA query_only=1", lastError());
        db->lane->change(db->where, db->main.settings);
    }
    return id;
}
} // namespace

double __sqlite_open(std::string_view view, std::int32_t mode)
{
    if (!goodName(view) || !ready())
        return 0;
    const std::string name(view);
    if (name == ":memory:")
        return openMemory(nullptr, 0);
    const bool asked = (mode & kAskedGame) != 0;
    mode &= ~kAskedGame;
    if (mode < 0 || mode > 3)
        return nothing(InvalidArgument, "the mode must be one of SqliteOpen");

    const std::string saved = savePath(name);
    if (mode != 3 && fileExists(saved))
        return openSaved(saved, false, mode == 2);
    if (mode == 1)
        return nothing(NotFound, "there is no database " + saved);

    const std::string included = mode == 0 && isAbsolute(name) ? std::string() : includedPath(name);
    Bytes apk;
    if (included.empty() && !asked && !isAbsolute(name) && includedFromApk(name, apk))
        return openIncluded(name, mode, apk.data(), apk.size());
    if (included.empty() && includedNeedsGame() && !asked && !isAbsolute(name))
        return nothing(NotFound, "there is no database " + name, 1);
    if (mode == 0)
    {
        if (!included.empty())
        {
            Bytes all;
            std::string why;
            if (!fileRead(included, all))
                return nothing(InputOutput, "can't read the included file " + included);
            if (!fileWriteWhole(saved, all.data(), all.size(), why))
                return nothing(CannotOpen, "can't write " + saved + ": " + why);
        }
        return openSaved(saved, true, false);
    }
    if (included.empty())
        return nothing(NotFound, "there is no database " + name);
    Location w;
    w.path = included;
    w.readOnly = w.immutable = true;
    return openDatabase(w, included, Settings());
}

double __sqlite_open_included(std::string_view name, std::int32_t mode, GMBuffer buffer, double size)
{
    std::string keep;
    name = webText(name, keep);
    reading(buffer, 0, size);
    const Span s = part(buffer, 0, size);
    if (!s || !goodName(name) || !ready())
        return 0;
    return openIncluded(name, mode, static_cast<const u8*>(s.p), s.n);
}

double sqlite_open_memory() { return openMemory(nullptr, 0); }

double sqlite_open_buffer(GMBuffer buffer, double offset, double size)
{
    reading(buffer, offset, size);
    const Span s = part(buffer, offset, size);
    if (!s)
        return 0;
    if (!s.n)
        return nothing(InvalidArgument, "there are no bytes of a database");
    return openMemory(s.p, s.n);
}

std::int32_t sqlite_close(double id)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    closeDatabase(*db);
    return Ok;
}

bool sqlite_is_open(double id)
{
    for (const auto& d : store().databases)
        if (real(d.first) == id)
            return true;
    return false;
}

std::string sqlite_get_path(double id)
{
    const Database* db = findDatabase(id);
    return db ? db->shownPath : std::string();
}

std::int32_t sqlite_set_option(double id, std::int32_t option, double value)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    Settings s = db->main.settings;
    const bool whole = value >= 0 && value <= 1e9 && value == std::floor(value);
    const int v = whole ? static_cast<int>(value) : 0;
    bool good = whole, journal = false;
    switch (option)
    {
    case 0:
        good = good && v <= 2;
        journal = v != s.journal;
        s.journal = v;
        break;
    case 1:
        good = good && v <= 2;
        s.safety = v;
        break;
    case 2: s.busyTimeout = v; break;
    case 3: s.timeLimit = v; break;
    case 4:
        good = good && v <= 1;
        s.foreignKeys = v != 0;
        break;
    case 5:
        good = good && v <= 1;
        s.int64Always = v != 0;
        break;
    case 6: s.cacheSize = v; break;
    default: return fail(InvalidArgument, "there is no such option: use SqliteOption");
    }
    if (!good)
        return fail(InvalidArgument, "this option can't have the value " + std::to_string(value));
    if (option == 2 || option == 3 || option == 5)
    {
        db->main.settings = s; // nothing that SQLite has to know
        db->lane->change(db->where, s);
        return Ok;
    }
    if (db->transactions() > 0)
        return fail(Busy, "a transaction is open");
    if (db->where.memory || db->where.readOnly)
        journal = false;
    if (journal)
    {
        if (db->lane->count() > 0)
            return fail(Busy, "jobs still use the database");
        db->lane->stop(); // closes its connection: nobody else may have the file open
        db->main.forget();
    }
    const Settings before = db->main.settings;
    if (db->main.apply(s, journal, lastError()) != Ok)
    {
        ErrorInfo ignored;
        db->main.apply(before, false, ignored);
        return lastError().code;
    }
    db->lane->change(db->where, s);
    storageStrict(db->where.path, s.safety == 2);
    return Ok;
}

double sqlite_get_option(double id, std::int32_t option)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    const Settings& s = db->main.settings;
    switch (option)
    {
    case 0: {
        const std::string now = pragma(db->main, "PRAGMA journal_mode"); // what it really is
        return now == "wal" ? JournalWal : now == "memory" ? JournalMemory : now == "delete" ? JournalDelete : s.journal;
    }
    case 1: return s.safety;
    case 2: return s.busyTimeout;
    case 3: return s.timeLimit;
    case 4: return s.foreignKeys;
    case 5: return s.int64Always;
    case 6: return s.cacheSize;
    default: return fail(InvalidArgument, "there is no such option: use SqliteOption");
    }
}

bool sqlite_file_exists(std::string_view name)
{
    if (!goodName(name) || !ready())
        return false;
    succeed();
    return fileExists(savePath(name));
}

std::int32_t sqlite_file_delete(std::string_view name)
{
    if (!goodName(name) || !ready())
        return lastError().code;
    const std::string path = savePath(name);
    if (isInUse(path))
        return fail(Busy, "it is open: " + path);
    if (!fileExists(path))
        return fail(NotFound, "there is no database " + path);
    fileRemove(path);
    if (fileExists(path))
        return fail(Busy, "can't delete " + path + ": another program uses it");
    for (const char* more : {"-wal", "-shm", "-journal"})
        fileRemove(path + more);
    succeed();
    return Ok;
}

std::int32_t sqlite_flush(double id, const std::optional<GMFunction>& callback)
{
    Database* db = findDatabase(id);
    const bool file = db && !db->where.memory && !db->where.readOnly;
#if !defined(__EMSCRIPTEN__)
    int rc = SQLITE_OK;
    if (file)
        for (const int what : {SQLITE_FCNTL_JOURNAL_POINTER, SQLITE_FCNTL_FILE_POINTER}) // the write-ahead log, then the file
        {
            sqlite3_file* f = nullptr;
            sqlite3_file_control(db->main.handle(), "main", what, &f);
            if (f && f->pMethods && rc == SQLITE_OK)
                rc = f->pMethods->xSync(f, SQLITE_SYNC_FULL);
        }
    if (rc != SQLITE_OK)
        db->main.report(rc, {}, 0, lastError());
#endif
    const int code = lastError().code;
    if (callback)
    {
        const GMFunction f = *callback;
        if (code == Ok && file)
            whenSaved(db->where.path, [f](int c) { f.call(static_cast<std::int32_t>(c)); });
        else
            f.call(static_cast<std::int32_t>(code));
    }
    return code;
}

std::int32_t sqlite_backup(double id, std::string_view name)
{
    Database* db = findDatabase(id);
    if (!db || !goodName(name) || !ready())
        return lastError().code;
    const std::string path = savePath(name);
    if (isInUse(path))
        return fail(Busy, "the other file is open: " + path);
    if (db->transactions() > 0)
        return fail(Busy, "a transaction is open");
    return backupTo(db->main.handle(), path, nullptr, db->main.settings.busyTimeout, lastError());
}

std::int32_t sqlite_restore(double id, std::string_view name)
{
    Database* db = findDatabase(id);
    if (!db || !goodName(name) || !ready())
        return lastError().code;
    Location from;
    from.path = savePath(name);
    if (!fileExists(from.path))
        return fail(NotFound, "there is no database " + from.path);
    if (db->lane->count() > 0)
        return fail(Busy, "jobs still use the database");
    db->lane->stop();
    return restoreFrom(*db, from);
}

std::string sqlite_check(double id)
{
    Database* db = findDatabase(id);
    return db ? pragma(db->main, "PRAGMA integrity_check") : std::string();
}

double __sqlite_serialize(double id)
{
    Database* db = findDatabase(id);
    Bytes all;
    if (!db || serialize(*db, all) != Ok)
        return 0;
    return keepResult(std::move(all), {});
}

// ---------------------------------------------------------------------------------------------------------------------
// Transactions
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t sqlite_begin(double id)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    const int depth = db->transactions();
    // IMMEDIATE: if somebody else is writing it waits here, not at the first INSERT, where waiting may be impossible
    const std::string sql = depth ? "SAVEPOINT gmsqlite_" + std::to_string(depth) : db->where.readOnly ? "BEGIN" : "BEGIN IMMEDIATE";
    if (db->main.exec(sql.c_str(), lastError()) == Ok)
        db->depth = depth + 1;
    return lastError().code;
}

namespace
{
int endTransaction(double id, bool keep)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    const int depth = db->transactions();
    if (depth == 0)
        return fail(Misuse, "no transaction is open (a serious error, such as a full disk, also ends it)");
    const std::string point = "gmsqlite_" + std::to_string(depth - 1);
    const std::string sql = depth == 1 ? (keep ? "COMMIT" : "ROLLBACK") : keep ? "RELEASE " + point : "ROLLBACK TO " + point + ";RELEASE " + point;
    if (db->main.exec(sql.c_str(), lastError()) == Ok)
        db->depth = depth - 1;
#if defined(__EMSCRIPTEN__)
    if (depth == 1)
        webPumpSoon(); // jobs wait for the end of the transaction
#endif
    return lastError().code;
}
} // namespace

std::int32_t sqlite_commit(double id) { return endTransaction(id, true); }
std::int32_t sqlite_rollback(double id) { return endTransaction(id, false); }
std::int32_t __sqlite_undo(double id)
{
    const ErrorInfo before = lastError();
    const int code = endTransaction(id, false);
    lastError() = before;
    return code;
}

std::int32_t sqlite_transaction_depth(double id)
{
    Database* db = findDatabase(id);
    return db ? db->transactions() : lastError().code;
}

double sqlite_changes(double id)
{
    const Database* db = findDatabase(id);
    return db ? static_cast<double>(sqlite3_changes64(db->main.handle())) : lastError().code;
}

double sqlite_last_insert_id(double id)
{
    const Database* db = findDatabase(id);
    return db ? static_cast<double>(sqlite3_last_insert_rowid(db->main.handle())) : 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// SQL in one call
// ---------------------------------------------------------------------------------------------------------------------

double __sqlite_script(double id, std::string_view sql)
{
    Database* db = findDatabase(id);
    if (!db)
        return lastError().code;
    Outcome o;
    const Guard g(db->main);
    db->main.script(sql, o);
    lastError() = std::move(o.error);
    return lastError().code == Ok ? o.changes : lastError().code;
}

std::int32_t __sqlite_run(double id, std::string_view sql, GMBuffer params, GMBuffer out)
{
    std::string keep;
    sql = webText(sql, keep);
    constexpr std::size_t kHead = 32;
    reading(params, 0, -1);
    Database* db = findDatabase(id);
    const std::vector<Blob> blobs = std::move(store().stage);
    store().stage.clear();
    Outcome o;
    if (db)
    {
        const Guard g(db->main);
        db->main.run(sql, static_cast<const u8*>(params.data()), static_cast<std::size_t>(params.length()), blobs, o);
        lastError() = std::move(o.error);
    }
    const int code = lastError().code;
    if (!out.data() || out.length() < kHead)
        return code == Ok ? fail(BufferTooSmall, "the buffer for the answer is too small") : code;
    const u32 size = static_cast<u32>(o.packed.size());
    const bool fits = out.length() >= kHead + size;
    u8* p = static_cast<u8*>(out.data());
    if (fits && size)
        std::memcpy(p + kHead, o.packed.data(), size);
    const double result = fits && o.blobs.empty() ? 0 : keepResult(std::move(o.packed), std::move(o.blobs));
    std::memcpy(p, &code, 4);
    std::memcpy(p + 4, &o.changes, 8);
    std::memcpy(p + 12, &o.lastId, 8);
    std::memcpy(p + 20, &result, 8);
    std::memcpy(p + 28, &size, 4);
    written(out, 0, static_cast<double>(kHead + (fits ? size : 0)));
    return code;
}

std::int32_t __sqlite_stage_blob(GMBuffer buffer, double offset, double size)
{
    reading(buffer, offset, size);
    auto b = std::make_shared<Bytes>();
    if (size != 0) // an empty blob needs no buffer
    {
        const Span s = part(buffer, offset, size);
        if (!s)
            return lastError().code;
        b->assign(s.p, s.p + s.n);
    }
    succeed();
    store().stage.push_back(std::move(b));
    return static_cast<std::int32_t>(store().stage.size()) - 1;
}

std::int32_t __sqlite_clear_stage()
{
    store().stage.clear();
    return Ok;
}

double __sqlite_result_size(double id)
{
    const auto r = findResult(id);
    return r ? static_cast<double>(r->packed.size()) : lastError().code;
}

double __sqlite_result_read(double id, double from, GMBuffer buffer, double offset)
{
    const auto r = findResult(id);
    if (!r)
        return lastError().code;
    const double size = static_cast<double>(r->packed.size());
    if (!(from >= 0) || from > size)
        return fail(InvalidArgument, "there are not so many bytes");
    const double room = buffer.data() && offset >= 0 ? static_cast<double>(buffer.length()) - offset : 0;
    return copyOut(r->packed.data() + static_cast<std::size_t>(from), static_cast<std::size_t>(std::max(0.0, std::min(size - from, room))), buffer, offset);
}

double __sqlite_result_blob(double id, std::int32_t index, GMBuffer buffer, double offset)
{
    const auto r = findResult(id);
    if (!r)
        return lastError().code;
    if (index < 0 || static_cast<std::size_t>(index) >= r->blobs.size())
        return fail(InvalidArgument, "there is no such blob");
    const Bytes& b = r->blobs[static_cast<std::size_t>(index)];
    return copyOut(b.data(), b.size(), buffer, offset);
}

std::int32_t __sqlite_result_free(double id)
{
    if (!findResult(id))
        return lastError().code;
    std::lock_guard<std::mutex> l(store().resultLock);
    store().results.erase(static_cast<u64>(id));
    return Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// Jobs
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
void tell(const GMFunction& f, u64 id, Outcome&& o) // any thread
{
    const ErrorInfo& e = o.error;
    const double result = e.code == Ok && !o.packed.empty() ? keepResult(std::move(o.packed), std::move(o.blobs)) : 0;
    f.call(real(id), static_cast<std::int32_t>(e.code), result, o.changes, o.lastId, o.milliseconds, e.message, static_cast<std::int32_t>(e.extended), static_cast<std::int32_t>(e.position),
           static_cast<std::int32_t>(e.line), static_cast<std::int32_t>(e.column));
}
} // namespace

double __sqlite_run_async(double id, std::string_view sql, GMBuffer params, std::int32_t kind, const GMFunction& callback)
{
    std::string keep;
    sql = webText(sql, keep);
    reading(params, 0, -1);
    Database* db = findDatabase(id);
    auto job = std::make_shared<Job>();
    job->request.blobs = std::move(store().stage);
    store().stage.clear();
    if (db && (kind < JobRun || kind > JobBackup))
        fail(InvalidArgument, "there is no such kind of job");
    if (db && kind == JobBackup && goodName(sql) && isInUse(savePath(sql)))
        fail(Busy, "the other file is open: " + savePath(sql));
    if (lastError().code != Ok)
    {
        Outcome o;
        o.error = lastError();
        tell(callback, 0, std::move(o));
        return 0;
    }
    job->id = nextId();
    job->kind = kind;
    job->request.sql = kind == JobBackup ? savePath(sql) : std::string(sql);
    if (kind == JobRun && params.data())
        job->request.params.assign(static_cast<const u8*>(params.data()), static_cast<const u8*>(params.data()) + params.length());
    job->done = [callback](u64 number, Outcome&& o) { tell(callback, number, std::move(o)); };
    const u64 number = job->id;
    db->lane->add(std::move(job));
    return real(number);
}

std::int32_t sqlite_cancel(double job)
{
    if (job >= 1 && job < 9007199254740992.0)
        for (const auto& d : store().databases)
            if (d.second->lane->cancel(static_cast<u64>(job)))
            {
                succeed();
                return Ok;
            }
    return fail(InvalidHandle, "no such job: it is finished");
}

std::int32_t sqlite_jobs(double id)
{
    const Database* db = findDatabase(id);
    return db ? db->lane->count() : lastError().code;
}

// ---------------------------------------------------------------------------------------------------------------------
// Statements
// ---------------------------------------------------------------------------------------------------------------------

double sqlite_prepare(double id, std::string_view sql)
{
    Database* db = findDatabase(id);
    sqlite3_stmt* s = db ? db->main.prepare(sql, lastError()) : nullptr;
    if (!s)
        return 0;
    auto t = std::make_unique<Statement>();
    t->id = nextId();
    t->db = db;
    t->s = s;
    t->sql = std::string(sql);
    const u64 number = t->id;
    store().statements[number] = std::move(t);
    return real(number);
}

std::int32_t sqlite_finalize(double id)
{
    const Statement* t = findStatement(id);
    if (!t)
        return lastError().code;
    sqlite3_finalize(t->s);
    store().statements.erase(t->id);
    return Ok;
}

std::int32_t sqlite_step(double id)
{
    Statement* t = findStatement(id);
    if (!t)
        return lastError().code;
    const Guard g(t->db->main);
    const int rc = sqlite3_step(t->s);
    t->row = rc == SQLITE_ROW;
    if (t->row)
        return 1;
    if (rc != SQLITE_DONE)
        t->db->main.report(rc, t->sql, 0, lastError());
    sqlite3_reset(t->s); // lets go of the file
    return lastError().code;
}

std::int32_t sqlite_reset(double id)
{
    Statement* t = findStatement(id);
    if (!t)
        return lastError().code;
    sqlite3_reset(t->s);
    t->row = false;
    return Ok;
}

std::int32_t sqlite_bind_count(double id)
{
    const Statement* t = findStatement(id);
    return t ? sqlite3_bind_parameter_count(t->s) : lastError().code;
}

std::int32_t sqlite_bind_index(double id, std::string_view name)
{
    const Statement* t = findStatement(id);
    return t ? parameterIndex(t->s, name) : lastError().code;
}

namespace
{
// Ready for a value: a statement in the middle of its rows starts again
Statement* forBinding(double id, int index)
{
    Statement* t = findStatement(id);
    if (!t)
        return nullptr;
    const int count = sqlite3_bind_parameter_count(t->s);
    if (index < 1 || index > count)
    {
        fail(-SQLITE_RANGE, "this SQL has " + std::to_string(count) + (count == 1 ? " value" : " values") + " (the first is 1), there is no number " + std::to_string(index));
        return nullptr;
    }
    if (t->row)
        sqlite3_reset(t->s);
    t->row = false;
    return t;
}
int bound(const Statement* t, int rc) { return rc == SQLITE_OK ? int(Ok) : t->db->main.report(rc, t->sql, 0, lastError()); }

const Statement* forColumn(double id, int column)
{
    const Statement* t = findStatement(id);
    if (!t)
        return nullptr;
    const int count = sqlite3_column_count(t->s);
    if (!t->row)
        fail(Misuse, "there is no row: sqlite_step() has to return 1 first");
    else if (column < 0 || column >= count)
        fail(-SQLITE_RANGE, "the row has " + std::to_string(count) + " columns (the first is 0), there is no number " + std::to_string(column));
    return lastError().code == Ok ? t : nullptr;
}
} // namespace

std::int32_t sqlite_bind_number(double id, std::int32_t index, double value)
{
    const Statement* t = forBinding(id, index);
    return t ? bound(t, bindNumber(t->s, index, value)) : lastError().code;
}

std::int32_t sqlite_bind_real(double id, std::int32_t index, double value)
{
    const Statement* t = forBinding(id, index);
    return t ? bound(t, sqlite3_bind_double(t->s, index, value)) : lastError().code;
}

std::int32_t sqlite_bind_int64(double id, std::int32_t index, std::uint64_t value)
{
    const Statement* t = forBinding(id, index);
    return t ? bound(t, sqlite3_bind_int64(t->s, index, static_cast<i64>(value))) : lastError().code;
}

std::int32_t sqlite_bind_text(double id, std::int32_t index, std::string_view value)
{
    const Statement* t = forBinding(id, index);
    return t ? bound(t, sqlite3_bind_text64(t->s, index, value.data() ? value.data() : "", value.size(), SQLITE_TRANSIENT, SQLITE_UTF8)) : lastError().code;
}

std::int32_t sqlite_bind_null(double id, std::int32_t index)
{
    const Statement* t = forBinding(id, index);
    return t ? bound(t, sqlite3_bind_null(t->s, index)) : lastError().code;
}

std::int32_t sqlite_bind_blob(double id, std::int32_t index, GMBuffer buffer, double offset, double size)
{
    reading(buffer, offset, size);
    const Statement* t = forBinding(id, index);
    if (!t)
        return lastError().code;
    if (size == 0)
        return bound(t, sqlite3_bind_zeroblob(t->s, index, 0));
    const Span s = part(buffer, offset, size);
    if (!s)
        return lastError().code;
    return bound(t, s.n ? sqlite3_bind_blob64(t->s, index, s.p, s.n, SQLITE_TRANSIENT) : sqlite3_bind_zeroblob(t->s, index, 0));
}

std::int32_t sqlite_column_count(double id)
{
    const Statement* t = findStatement(id);
    return t ? sqlite3_column_count(t->s) : lastError().code;
}

std::string sqlite_column_name(double id, std::int32_t column)
{
    const Statement* t = findStatement(id);
    const char* n = t && column >= 0 && column < sqlite3_column_count(t->s) ? sqlite3_column_name(t->s, column) : nullptr;
    if (t && !n)
        fail(-SQLITE_RANGE, "there is no column " + std::to_string(column));
    return n ? n : "";
}

std::int32_t sqlite_column_type(double id, std::int32_t column)
{
    const Statement* t = forColumn(id, column);
    if (!t)
        return lastError().code;
    switch (sqlite3_column_type(t->s, column))
    {
    case SQLITE_INTEGER: return 1;
    case SQLITE_FLOAT: return 2;
    case SQLITE_TEXT: return 3;
    case SQLITE_BLOB: return 4;
    default: return 0;
    }
}

double sqlite_column_number(double id, std::int32_t column)
{
    const Statement* t = forColumn(id, column);
    return t ? sqlite3_column_double(t->s, column) : 0;
}

std::uint64_t sqlite_column_int64(double id, std::int32_t column)
{
    const Statement* t = forColumn(id, column);
    return t ? static_cast<u64>(sqlite3_column_int64(t->s, column)) : 0;
}

std::string sqlite_column_text(double id, std::int32_t column)
{
    const Statement* t = forColumn(id, column);
    const unsigned char* p = t ? sqlite3_column_text(t->s, column) : nullptr;
    return p ? reinterpret_cast<const char*>(p) : "";
}

double sqlite_column_size(double id, std::int32_t column)
{
    const Statement* t = forColumn(id, column);
    return t ? sqlite3_column_bytes(t->s, column) : lastError().code;
}

double sqlite_column_blob(double id, std::int32_t column, GMBuffer buffer, double offset)
{
    const Statement* t = forColumn(id, column);
    if (!t)
        return lastError().code;
    const void* p = sqlite3_column_blob(t->s, column);
    return copyOut(static_cast<const u8*>(p), static_cast<std::size_t>(p ? sqlite3_column_bytes(t->s, column) : 0), buffer, offset);
}

// ---------------------------------------------------------------------------------------------------------------------
// Parts of blobs
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
struct OpenBlob
{
    Database* db;
    sqlite3_blob* b = nullptr;
    OpenBlob(double id, std::string_view table, std::string_view column, double rowid, bool write) : db(findDatabase(id))
    {
        if (!db)
            return;
        std::string keep[2];
        const std::string t(webText(table, keep[0])), c(webText(column, keep[1]));
        const int rc = sqlite3_blob_open(db->main.handle(), "main", t.c_str(), c.c_str(), static_cast<sqlite3_int64>(rowid), write, &b);
        if (rc == SQLITE_OK)
            return;
        db->main.report(rc, {}, 0, lastError());
        close();
    }
    OpenBlob(const OpenBlob&) = delete;
    OpenBlob& operator=(const OpenBlob&) = delete;
    int close()
    {
        const int rc = sqlite3_blob_close(b);
        b = nullptr;
        return rc;
    }
    ~OpenBlob() { close(); }
};
} // namespace

double sqlite_blob_size(double id, std::string_view table, std::string_view column, double rowid)
{
    const OpenBlob b(id, table, column, rowid, false);
    return b.b ? sqlite3_blob_bytes(b.b) : lastError().code;
}

double sqlite_blob_read(double id, std::string_view table, std::string_view column, double rowid, double from, double size, GMBuffer buffer, double offset)
{
    const OpenBlob b(id, table, column, rowid, false);
    if (!b.b)
        return lastError().code;
    const double all = sqlite3_blob_bytes(b.b);
    if (size < 0)
        size = all - from;
    if (!(from >= 0) || !(size >= 0) || from + size > all)
        return fail(InvalidArgument, "the blob has " + std::to_string(static_cast<u64>(all)) + " bytes");
    if (size == 0)
        return 0;
    if (!buffer.data() || !(offset >= 0) || offset + size > static_cast<double>(buffer.length()))
        return fail(BufferTooSmall, "the buffer needs " + std::to_string(static_cast<u64>(size)) + " bytes from the offset on");
    const int rc = sqlite3_blob_read(b.b, static_cast<u8*>(buffer.data()) + static_cast<std::size_t>(offset), static_cast<int>(size), static_cast<int>(from));
    if (rc != SQLITE_OK)
        return b.db->main.report(rc, {}, 0, lastError());
    written(buffer, offset, size);
    return size;
}

double sqlite_blob_write(double id, std::string_view table, std::string_view column, double rowid, double from, double size, GMBuffer buffer, double offset)
{
    reading(buffer, offset, size);
    OpenBlob b(id, table, column, rowid, true);
    if (!b.b)
        return lastError().code;
    const Span s = part(buffer, offset, size);
    if (!s)
        return lastError().code;
    const double all = sqlite3_blob_bytes(b.b);
    if (!(from >= 0) || from + static_cast<double>(s.n) > all)
        return fail(InvalidArgument, "the blob has " + std::to_string(static_cast<u64>(all)) + " bytes, and writing doesn't make it longer");
    int rc = sqlite3_blob_write(b.b, s.p, static_cast<int>(s.n), static_cast<int>(from));
    const int end = b.close(); // without a transaction, this is the commit
    if (rc == SQLITE_OK)
        rc = end;
    return rc == SQLITE_OK ? static_cast<double>(s.n) : b.db->main.report(rc, {}, 0, lastError());
}
