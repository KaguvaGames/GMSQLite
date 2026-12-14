// Databases, statements and results behind numbers
#include "sq_packed.h"

#include <algorithm>

namespace gmsqlite
{

Store& store()
{
    static Store* s = new Store();
    return *s;
}

u64 nextId()
{
    static std::atomic<u64> last{0};
    return ++last;
}

namespace
{
u64 idOf(double v) { return v >= 1 && v < 9007199254740992.0 ? static_cast<u64>(v) : 0; }

std::string comparable(std::string p)
{
    for (char& c : p)
    {
        if (c == '\\')
            c = '/';
#if defined(_WIN32)
        if (c >= 'A' && c <= 'Z')
            c = static_cast<char>(c + 32);
#endif
    }
    return p;
}
} // namespace

Database* findDatabase(double id)
{
    const auto it = store().databases.find(idOf(id));
    if (it != store().databases.end())
    {
        succeed();
        return it->second.get();
    }
    fail(InvalidHandle, id == 0 ? "this database was never opened (0)" : "no such database: it was closed, or this is not the number of a database");
    return nullptr;
}

Statement* findStatement(double id)
{
    const auto it = store().statements.find(idOf(id));
    if (it != store().statements.end())
    {
        succeed();
        return it->second.get();
    }
    fail(InvalidHandle, "no such statement: it was finalized, its database was closed, or sqlite_prepare failed");
    return nullptr;
}

std::shared_ptr<Result> findResult(double id)
{
    std::lock_guard<std::mutex> l(store().resultLock);
    const auto it = store().results.find(idOf(id));
    if (it != store().results.end())
    {
        succeed();
        return it->second;
    }
    fail(InvalidHandle, "no such result");
    return nullptr;
}

double keepResult(Bytes packed, std::vector<Bytes> blobs)
{
    auto r = std::make_shared<Result>();
    r->packed = std::move(packed);
    r->blobs = std::move(blobs);
    const u64 id = nextId();
    std::lock_guard<std::mutex> l(store().resultLock);
    store().results[id] = std::move(r);
    return static_cast<double>(id);
}

// ---------------------------------------------------------------------------------------------------------------------

static Database* make(const Location& where, const std::string& shown, const Settings& s)
{
    auto db = std::make_unique<Database>();
    if (db->main.open(where, s, false, lastError()) != Ok)
        return nullptr;
    db->id = nextId();
    db->where = where;
    db->shownPath = shown;
    db->lane = std::make_shared<Lane>();
    db->lane->change(where, s);
#if defined(__EMSCRIPTEN__)
    db->lane->game = &db->main;
    sqlite3_file_control(db->main.handle(), "main", SQLITE_FCNTL_FILE_POINTER, &db->lane->file);
#endif
    Database* p = db.get();
    store().databases[p->id] = std::move(db);
    return p;
}

double openDatabase(const Location& where, const std::string& shown, const Settings& s)
{
    succeed();
    const Database* db = make(where, shown, s);
    return db ? static_cast<double>(db->id) : 0;
}

// Bytes as a database of its own, for copying from
static sqlite3* openBytes(const u8* bytes, std::size_t size, ErrorInfo& e)
{
    sqlite3* h = nullptr;
    int rc = sqlite3_open_v2(":memory:", &h, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_NOMUTEX, vfsName());
    auto* copy = rc == SQLITE_OK ? static_cast<u8*>(sqlite3_malloc64(size)) : nullptr;
    if (rc == SQLITE_OK && !copy)
        rc = SQLITE_NOMEM;
    if (copy)
    {
        std::memcpy(copy, bytes, size);
        if (size > 19 && copy[18] == 2)
            copy[18] = copy[19] = 1; // the mark of a write-ahead log, which memory has not
        rc = sqlite3_deserialize(h, "main", copy, static_cast<i64>(size), static_cast<i64>(size), SQLITE_DESERIALIZE_FREEONCLOSE);
        if (rc == SQLITE_OK)
            rc = sqlite3_exec(h, "SELECT count(*) FROM sqlite_schema", nullptr, nullptr, nullptr);
    }
    if (rc == SQLITE_OK)
        return h;
    e.set(-(rc & 0xFF), h ? sqlite3_errmsg(h) : sqlite3_errstr(rc), rc);
    sqlite3_close(h);
    return nullptr;
}

static int copyInto(sqlite3* to, sqlite3* from, ErrorInfo& e)
{
    sqlite3_backup* b = sqlite3_backup_init(to, "main", from, "main");
    int rc = b ? sqlite3_backup_step(b, -1) : sqlite3_extended_errcode(to);
    if (b)
    {
        const int end = sqlite3_backup_finish(b);
        if (rc == SQLITE_DONE)
            rc = end;
    }
    if (rc != SQLITE_OK)
        e.set(-(rc & 0xFF), (rc & 0xFF) == SQLITE_BUSY || (rc & 0xFF) == SQLITE_LOCKED ? "a statement or a job still uses the database" : sqlite3_errstr(rc), rc);
    return rc == SQLITE_OK ? int(Ok) : -(rc & 0xFF);
}

double openMemory(const u8* bytes, std::size_t size)
{
    succeed();
    sqlite3* source = nullptr;
    if (size && !(source = openBytes(bytes, size, lastError())))
        return 0;
    Location w;
    w.memory = true;
    w.path = "/gmsqlite_" + std::to_string(nextId());
    Database* db = make(w, ":memory:", Settings());
    if (db && source && copyInto(db->main.handle(), source, lastError()) != Ok)
    {
        closeDatabase(*db);
        db = nullptr;
    }
    sqlite3_close(source);
    return db ? static_cast<double>(db->id) : 0;
}

void closeDatabase(Database& db)
{
    auto& all = store().statements;
    for (auto it = all.begin(); it != all.end();)
    {
        if (it->second->db != &db)
        {
            ++it;
            continue;
        }
        sqlite3_finalize(it->second->s);
        it = all.erase(it);
    }
    db.lane->stop();
#if defined(__EMSCRIPTEN__)
    db.lane->game = nullptr;
#endif
    db.main.close(); // what is not committed is taken back
    store().databases.erase(db.id);
}

void closeAll()
{
    while (!store().databases.empty())
        closeDatabase(*store().databases.begin()->second);
    stopThreads();
    std::lock_guard<std::mutex> l(store().resultLock);
    store().results.clear();
    store().stage.clear();
}

bool isInUse(const std::string& path)
{
    const std::string p = comparable(path);
    for (const auto& d : store().databases)
        if (!d.second->where.memory && comparable(d.second->where.path) == p)
            return true;
    return false;
}

static int serialize(sqlite3* db, Bytes& out)
{
    sqlite3_int64 size = 0;
    u8* p = sqlite3_serialize(db, "main", &size, 0);
    if (!p && size > 0)
        return fail(OutOfMemory, "not enough memory for a copy of the database");
    if (p)
        out.assign(p, p + size);
    sqlite3_free(p);
    if (out.size() > 19)
        out[18] = out[19] = 1; // complete in itself: no write-ahead log beside it
    return Ok;
}

int serialize(Database& db, Bytes& out) { return serialize(db.main.handle(), out); }

int restoreFrom(Database& db, const Location& from)
{
    ErrorInfo& e = lastError();
    if (db.where.readOnly)
        return fail(ReadOnly, "this database was opened read-only");
    if (db.transactions() > 0)
        return fail(Busy, "a transaction is open");
    Connection source;
    Settings s;
    if (source.open(from, s, true, e) != Ok) // true: the file keeps its kind of journal
        return e.code;
    Outcome check;
    static const u8 none[9] = {1, 0, 0, 0, 0, 0, 0, 0, 0}; // one set of no values
    if (source.run("PRAGMA quick_check(1)", none, sizeof none, {}, check) != Ok)
    {
        e = check.error;
        return e.code;
    }
    Reader r(check.packed.data(), check.packed.size());
    r.get<u32>();
    r.text();
    r.get<u32>();
    r.get<u8>();
    const std::string_view answer = r.text();
    if (answer != "ok")
        return fail(Corrupt, "the file is damaged: " + std::string(answer));
    db.main.forget();
    if (db.where.memory)
    {
        // Page by page would also copy the mark of a write-ahead log, which memory has not
        Bytes all;
        sqlite3* copy = serialize(source.handle(), all) == Ok ? openBytes(all.data(), all.size(), e) : nullptr;
        if (copy)
            copyInto(db.main.handle(), copy, e);
        sqlite3_close(copy);
        return e.code;
    }
    int code = copyInto(db.main.handle(), source.handle(), e);
    if (code == ReadOnly)
    {
        // another page size, which a write-ahead log can't change
        ErrorInfo ignored;
        e.clear();
        if (db.main.exec("PRAGMA journal_mode=DELETE", e) == Ok)
            code = copyInto(db.main.handle(), source.handle(), e);
        db.main.apply(db.main.settings, true, ignored);
    }
    else if (code == Ok)
        db.main.apply(db.main.settings, true, e);
    return e.code;
}

int Database::transactions()
{
    if (sqlite3_get_autocommit(main.handle()))
        depth = 0;
    else if (depth == 0)
        depth = 1; // begun in SQL
    return depth;
}

} // namespace gmsqlite
