#include "sq_packed.h"

#include <algorithm>
#include <cstdio>

namespace gmsqlite
{

namespace
{

constexpr std::size_t kKept = 24; // prepared statements that wait to be used again

int primary(int rc) { return rc & 0xFF; }

std::string uriOf(const Location& w)
{
    if (w.memory)
        return "file:" + w.path + "?vfs=memdb";
    std::string out = "file:";
    if (w.path.size() > 1 && w.path[1] == ':')
        out += "///";
    for (const char c : w.path)
    {
        if (c == '%' || c == '?' || c == '#')
        {
            char hex[4];
            std::snprintf(hex, sizeof hex, "%%%02X", static_cast<unsigned>(static_cast<u8>(c)));
            out += hex;
        }
        else
            out += c == '\\' ? '/' : c;
    }
    return out + "?immutable=1";
}

} // namespace

// Where the SQL begins, behind spaces and comments
static std::size_t firstWord(std::string_view t)
{
    std::size_t i = 0;
    while (i < t.size())
    {
        const char c = t[i];
        std::size_t end;
        if (c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f' || c == ';')
            end = i + 1;
        else if (t.compare(i, 2, "--") == 0)
            end = t.find('\n', i);
        else if (t.compare(i, 2, "/*") == 0)
            end = t.find("*/", i + 2) == std::string_view::npos ? t.size() : t.find("*/", i + 2) + 2;
        else
            break;
        i = std::min(end, t.size());
    }
    return i;
}

bool onlyBlanks(std::string_view sql) { return firstWord(sql) == sql.size(); }

// ---------------------------------------------------------------------------------------------------------------------

bool Connection::stopped() const { return (m_cancel && m_cancel->load(std::memory_order_relaxed)) || (m_deadline > 0 && nowMs() > m_deadline); }

int Connection::onProgress(void* self) { return static_cast<Connection*>(self)->stopped() ? 1 : 0; }

int Connection::onBusy(void* self, int count)
{
    auto* c = static_cast<Connection*>(self);
#if defined(__EMSCRIPTEN__)
    (void)c;
    (void)count;
    return 0; // one thread: nobody else could finish
#else
    if (count == 0)
        c->m_busySince = nowMs();
    // A job waits longer: nobody sees it wait, and the game may keep a transaction open for some frames
    const double patience = c->m_second ? std::max(30000, c->settings.busyTimeout) : c->settings.busyTimeout;
    if (c->stopped() || nowMs() - c->m_busySince >= patience)
        return 0;
    sleepMs(count < 4 ? 1 : count < 20 ? 3 : 10);
    return 1;
#endif
}

void Connection::guard(const std::atomic<bool>* cancel, int limit)
{
    const bool had = m_cancel || m_deadline > 0;
    m_cancel = cancel;
    m_deadline = limit > 0 ? nowMs() + limit : 0;
    const bool has = m_cancel || m_deadline > 0;
    if (m_db && has != had)
        sqlite3_progress_handler(m_db, has ? 1000 : 0, has ? onProgress : nullptr, this);
}

int Connection::report(int rc, std::string_view sql, std::size_t base, ErrorInfo& e, bool preparing) const
{
    const bool waited = primary(rc) == SQLITE_INTERRUPT || primary(rc) == SQLITE_BUSY;
    if (waited && m_cancel && m_cancel->load())
        e.set(Cancelled, "cancelled", rc);
    else if (waited && m_deadline > 0 && nowMs() > m_deadline)
        e.set(TimeLimit, "stopped: it took longer than SqliteOption.TimeLimit", rc);
    else if (m_db && primary(rc) != SQLITE_NOMEM && primary(rc) != SQLITE_MISUSE)
        e.set(-primary(rc), sqlite3_errmsg(m_db), rc);
    else
        e.set(-primary(rc), sqlite3_errstr(rc), rc);
    const int at = preparing && m_db ? sqlite3_error_offset(m_db) : -1;
    const int code = e.code;
    if (at >= 0)
    {
        e.place(sql, base + static_cast<std::size_t>(at));
        e.message += " (line " + std::to_string(e.line) + ", column " + std::to_string(e.column) + ")";
    }
    else
        e.sql = std::string(sql);
    return code;
}

int Connection::exec(const char* sql, ErrorInfo& e)
{
    const int rc = sqlite3_exec(m_db, sql, nullptr, nullptr, nullptr);
    return rc == SQLITE_OK ? int(Ok) : report(rc, sql, 0, e);
}

int Connection::open(const Location& w, const Settings& s, bool second, ErrorInfo& e)
{
    close();
    m_second = second;
    settings = s;
    const bool uri = w.memory || w.immutable;
    const std::string name = uri && !vfsName() ? uriOf(w) : w.path;
    int flags = SQLITE_OPEN_NOMUTEX | SQLITE_OPEN_EXRESCODE | (uri ? SQLITE_OPEN_URI : 0);
    flags |= w.readOnly && !w.memory ? SQLITE_OPEN_READONLY : SQLITE_OPEN_READWRITE | (w.create || w.memory ? SQLITE_OPEN_CREATE : 0);
    const int rc = sqlite3_open_v2(name.c_str(), &m_db, flags, vfsName());
    if (rc != SQLITE_OK)
    {
        const int code = report(rc, {}, 0, e);
        close();
        return code;
    }
    sqlite3_busy_handler(m_db, onBusy, this);
    sqlite3_db_config(m_db, SQLITE_DBCONFIG_DEFENSIVE, 1, nullptr); // SQL can't damage the file on purpose
    // The file is first read here: "not a database" belongs to opening, not to the first query
    int code = exec("SELECT count(*) FROM sqlite_schema", e);
    if (code == Ok)
        code = apply(s, !w.memory && !w.readOnly && !second, e);
    if (code == Ok && w.memory && w.readOnly)
        code = exec("PRAGMA query_only=1", e);
    if (code != Ok)
        close();
    return code;
}

int Connection::apply(const Settings& s, bool journalToo, ErrorInfo& e)
{
    settings = s;
    std::string sql = "PRAGMA foreign_keys=" + std::to_string(int(s.foreignKeys)) + ";PRAGMA cache_size=-" + std::to_string(s.cacheSize) + ";";
    int code = exec(sql.c_str(), e);
    if (code == Ok && (journalToo || (m_second && s.journal == JournalMemory)))
        code = exec(vfsName() || s.journal == JournalMemory ? "PRAGMA journal_mode=MEMORY" : s.journal == JournalDelete ? "PRAGMA journal_mode=DELETE" : "PRAGMA journal_mode=WAL", e);
    if (code == Ok)
        code = exec(s.safety == 0 ? "PRAGMA synchronous=OFF" : s.safety == 1 ? "PRAGMA synchronous=NORMAL" : "PRAGMA synchronous=FULL", e);
#if defined(__APPLE__)
    // fsync on Apple's systems leaves the data in the drive's own memory. This also empties that
    if (code == Ok && s.safety > 0)
        code = exec(s.safety == 2 ? "PRAGMA fullfsync=1;PRAGMA checkpoint_fullfsync=1" : "PRAGMA fullfsync=0;PRAGMA checkpoint_fullfsync=1", e);
#endif
    return code;
}

void Connection::forget()
{
    for (Kept& k : m_kept)
        sqlite3_finalize(k.s);
    m_kept.clear();
}

void Connection::close()
{
    if (!m_db)
        return;
    guard(nullptr, 0);
    forget();
    sqlite3_close(m_db);
    m_db = nullptr;
}

sqlite3_stmt* Connection::prepare(std::string_view sql, ErrorInfo& e)
{
    if (sql.size() > 100000000)
    {
        e.set(TooBig, "the SQL is too long");
        return nullptr;
    }
    sqlite3_stmt* s = nullptr;
    const char* tail = nullptr;
    const int rc = sqlite3_prepare_v3(m_db, sql.data(), static_cast<int>(sql.size()), SQLITE_PREPARE_PERSISTENT, &s, &tail);
    if (rc != SQLITE_OK)
    {
        report(rc, sql, 0, e, true);
        return nullptr;
    }
    const std::size_t used = static_cast<std::size_t>(tail - sql.data());
    if (!s)
    {
        e.set(InvalidArgument, "there is no SQL in this text");
        e.sql = std::string(sql);
        return nullptr;
    }
    if (!onlyBlanks(sql.substr(used)))
    {
        sqlite3_finalize(s);
        std::size_t at = used;
        while (at < sql.size() && (sql[at] == ' ' || sql[at] == '\n' || sql[at] == '\r' || sql[at] == '\t'))
            at++;
        e.set(InvalidArgument, "only one statement can be run with values, and here a second one begins");
        e.place(sql, at);
        e.message += " (line " + std::to_string(e.line) + ", column " + std::to_string(e.column) + ")";
        return nullptr;
    }
    return s;
}

sqlite3_stmt* Connection::take(std::string_view sql, ErrorInfo& e)
{
    for (auto it = m_kept.begin(); it != m_kept.end(); ++it)
        if (!it->used && it->sql == sql)
        {
            it->used = true;
            m_kept.splice(m_kept.begin(), m_kept, it);
            return m_kept.front().s;
        }
    sqlite3_stmt* s = prepare(sql, e);
    if (!s)
        return nullptr;
    while (m_kept.size() >= kKept && !m_kept.back().used)
    {
        sqlite3_finalize(m_kept.back().s);
        m_kept.pop_back();
    }
    m_kept.push_front({std::string(sql), s, true});
    return s;
}

void Connection::release(sqlite3_stmt* s)
{
    sqlite3_reset(s);
    sqlite3_clear_bindings(s);
    for (Kept& k : m_kept)
        if (k.s == s)
            k.used = false;
}

int parameterIndex(sqlite3_stmt* s, std::string_view name)
{
    if (!name.empty() && (name[0] == ':' || name[0] == '@' || name[0] == '$'))
        return sqlite3_bind_parameter_index(s, std::string(name).c_str());
    std::string t = " " + std::string(name);
    for (const char c : {':', '@', '$'})
    {
        t[0] = c;
        if (const int i = sqlite3_bind_parameter_index(s, t.c_str()))
            return i;
    }
    return 0;
}

namespace
{

// CREATE and the like change tables of SQLite's own, which nobody wants to have counted
bool countsRows(std::string_view sql)
{
    std::string word;
    for (std::size_t i = firstWord(sql); i < sql.size() && word.size() < 8; i++)
        word += static_cast<char>(sql[i] >= 'a' && sql[i] <= 'z' ? sql[i] - 32 : sql[i]);
    for (const char* w : {"CREATE", "DROP", "ALTER", "VACUUM", "REINDEX", "ANALYZE", "PRAGMA"})
        if (word.compare(0, std::strlen(w), w) == 0)
            return false;
    return true;
}

int bindCell(sqlite3_stmt* s, int index, Reader& r, const std::vector<Blob>& blobs)
{
    const u8 type = r.get<u8>();
    switch (type)
    {
    case CellNumber: {
        const double v = r.get<double>();
        return index ? bindNumber(s, index, v) : SQLITE_OK;
    }
    case CellInt64: {
        const i64 v = r.get<i64>();
        return index ? sqlite3_bind_int64(s, index, v) : SQLITE_OK;
    }
    case CellReal: {
        const double v = r.get<double>();
        return index ? sqlite3_bind_double(s, index, v) : SQLITE_OK;
    }
    case CellText: {
        std::string keep;
        const std::string_view t = webText(r.text(), keep);
        return index ? sqlite3_bind_text64(s, index, t.data() ? t.data() : "", t.size(), keep.empty() ? SQLITE_STATIC : SQLITE_TRANSIENT, SQLITE_UTF8) : SQLITE_OK;
    }
    case CellBlob: {
        const u32 n = r.get<u32>();
        if (n >= blobs.size())
            return SQLITE_MISUSE;
        // a null pointer would bind NULL: an empty blob is not NULL
        return index ? (blobs[n]->empty() ? sqlite3_bind_zeroblob(s, index, 0) : sqlite3_bind_blob64(s, index, blobs[n]->data(), blobs[n]->size(), SQLITE_STATIC)) : SQLITE_OK;
    }
    default: return type == CellNull ? (index ? sqlite3_bind_null(s, index) : SQLITE_OK) : SQLITE_MISUSE;
    }
}

} // namespace

int Connection::run(const Request& r, Outcome& o) { return run(r.sql, r.params.data(), r.params.size(), r.blobs, o); }

int Connection::run(std::string_view sql, const u8* params, std::size_t n, const std::vector<Blob>& blobs, Outcome& o)
{
    const double start = nowMs();
    ErrorInfo& e = o.error;
    e.clear();
    sqlite3_stmt* s = take(sql, e);
    if (!s)
        return e.code;

    Reader r(params, n);
    const u32 sets = r.get<u32>();
    const int needed = sqlite3_bind_parameter_count(s), columns = sqlite3_column_count(s);
    const bool writes = !sqlite3_stmt_readonly(s);
    bool transaction = false;
    if (sets > 1 && writes && sqlite3_get_autocommit(m_db))
        transaction = exec("BEGIN IMMEDIATE", e) == Ok;

    u32 rows = 0;
    std::size_t rowsAt = 0;
    if (columns > 0)
    {
        put(o.packed, static_cast<u32>(columns));
        for (int i = 0; i < columns; i++)
            putText(o.packed, sqlite3_column_name(s, i));
        rowsAt = o.packed.size();
        put(o.packed, rows);
    }

    std::vector<u8> bound(static_cast<std::size_t>(needed) + 1);
    for (u32 set = 0; set < sets && e.code == Ok; set++)
    {
        std::fill(bound.begin(), bound.end(), u8(0));
        const u8 kind = r.get<u8>();
        const u32 count = r.get<u32>();
        if (kind != 2 && int(count) != needed && r.ok())
        {
            e.set(MissingValue, "the SQL needs " + std::to_string(needed) + (needed == 1 ? " value" : " values") + ", it got " + std::to_string(count));
            break;
        }
        int rc = SQLITE_OK;
        for (u32 i = 0; i < count && rc == SQLITE_OK && r.ok(); i++)
        {
            if (kind != 2)
            {
                rc = bindCell(s, int(i) + 1, r, blobs);
                bound[i + 1] = 1;
                continue;
            }
            // :name, @name and $name are three parameters for SQLite, and one for us
            std::string keep, name = " ";
            name += webText(r.text(), keep);
            const bool exact = name.size() > 1 && std::strchr(":@$", name[1]);
            const Reader at = r;
            rc = bindCell(s, 0, r, blobs); // a field that the SQL doesn't use is fine
            for (const char c : {':', '@', '$'})
            {
                name[0] = c;
                const int index = sqlite3_bind_parameter_index(s, name.c_str() + (exact ? 1 : 0));
                if (!index || rc != SQLITE_OK)
                    continue;
                Reader again = at;
                rc = bindCell(s, index, again, blobs);
                bound[static_cast<std::size_t>(index)] = 1;
            }
        }
        if (!r.ok())
            rc = SQLITE_MISUSE;
        if (rc != SQLITE_OK)
        {
            rc == SQLITE_MISUSE ? e.set(InvalidArgument, "damaged values") : report(rc, sql, 0, e);
            break;
        }
        for (int i = 1; i <= needed && e.code == Ok; i++)
            if (!bound[static_cast<std::size_t>(i)])
            {
                const char* name = sqlite3_bind_parameter_name(s, i);
                e.set(MissingValue, name ? std::string("there is no value for ") + name : "there is no value for number " + std::to_string(i) + ": a struct has only names");
            }
        if (e.code != Ok)
            break;

        const i64 before = sqlite3_total_changes64(m_db);
        while ((rc = sqlite3_step(s)) == SQLITE_ROW)
        {
            if (columns == 0)
                continue;
            writeRow(s, settings.int64Always, o.packed, o.blobs);
            rows++;
        }
        if (rc != SQLITE_DONE)
            report(rc, sql, 0, e);
        else if (sqlite3_total_changes64(m_db) != before && countsRows(sql))
            o.changes += static_cast<double>(sqlite3_changes64(m_db));
        sqlite3_reset(s);
    }
    release(s);
    if (e.code != Ok && e.sql.empty())
        e.sql = std::string(sql);
    if (transaction)
    {
        ErrorInfo second;
        if (e.code == Ok)
            exec("COMMIT", e);
        if (e.code != Ok && !sqlite3_get_autocommit(m_db))
            exec("ROLLBACK", second);
    }
    if (e.code != Ok)
    {
        o.packed.clear();
        o.blobs.clear();
        o.changes = 0;
    }
    else if (columns > 0)
        std::memcpy(o.packed.data() + rowsAt, &rows, sizeof rows);
    o.lastId = static_cast<double>(sqlite3_last_insert_rowid(m_db));
    o.milliseconds = nowMs() - start;
    return e.code;
}

int Connection::script(std::string_view sql, Outcome& o)
{
    const double start = nowMs();
    const bool outside = sqlite3_get_autocommit(m_db) != 0;
    ErrorInfo& e = o.error;
    e.clear();
    std::size_t at = 0;
    while (at < sql.size() && e.code == Ok)
    {
        const std::string_view rest = sql.substr(at);
        if (onlyBlanks(rest))
            break;
        sqlite3_stmt* s = nullptr;
        const char* tail = nullptr;
        int rc = sqlite3_prepare_v2(m_db, rest.data(), static_cast<int>(rest.size()), &s, &tail);
        if (rc != SQLITE_OK)
        {
            report(rc, sql, at, e, true);
            break;
        }
        if (s && sqlite3_bind_parameter_count(s) > 0)
            e.set(MissingValue, "this SQL needs values");
        else if (s)
        {
            const i64 before = sqlite3_total_changes64(m_db);
            while ((rc = sqlite3_step(s)) == SQLITE_ROW)
            {
            }
            if (rc != SQLITE_DONE)
                report(rc, sql, 0, e);
            else if (sqlite3_total_changes64(m_db) != before && countsRows(rest))
                o.changes += static_cast<double>(sqlite3_changes64(m_db));
        }
        if (e.code != Ok)
        {
            // no exact place: the statement that failed
            std::size_t first = at;
            while (first < sql.size() && static_cast<u8>(sql[first]) <= ' ')
                first++;
            e.place(sql, first);
        }
        sqlite3_finalize(s);
        at += static_cast<std::size_t>(tail - rest.data());
    }
    if (e.code != Ok && outside && !sqlite3_get_autocommit(m_db))
    {
        ErrorInfo second; // the script's own BEGIN must not stay open
        exec("ROLLBACK", second);
    }
    o.lastId = static_cast<double>(sqlite3_last_insert_rowid(m_db));
    o.milliseconds = nowMs() - start;
    return e.code;
}

// ---------------------------------------------------------------------------------------------------------------------

int backupTo(sqlite3* from, const std::string& path, const std::atomic<bool>* cancel, int patience, ErrorInfo& e)
{
    const std::string temp = path + ".gmsqlite-new";
    makeFolderFor(path);
    fileRemove(temp);
    Connection to;
    Location w;
    w.path = temp;
    w.create = true;
    Settings s;
    s.journal = JournalMemory;
    s.safety = 2;
    if (to.open(w, s, false, e) != Ok)
        return e.code;
    sqlite3_backup* b = sqlite3_backup_init(to.handle(), "main", from, "main");
    int rc = b ? SQLITE_OK : sqlite3_extended_errcode(to.handle());
    double busy = 0;
    while (b && rc == SQLITE_OK)
    {
        rc = sqlite3_backup_step(b, 512);
        const int p = primary(rc);
        if (cancel && cancel->load())
        {
            e.set(Cancelled, "cancelled");
            break;
        }
        if (p != SQLITE_BUSY && p != SQLITE_LOCKED)
        {
            busy = 0;
            continue;
        }
        if (busy == 0)
            busy = nowMs();
        if (nowMs() - busy > patience)
            break;
        sleepMs(5);
        rc = SQLITE_OK;
    }
    if (b)
    {
        const int end = sqlite3_backup_finish(b);
        if (rc == SQLITE_DONE)
            rc = end;
    }
    if (e.code == Ok && rc != SQLITE_OK)
        to.report(rc, {}, 0, e);
    // One file that needs nothing beside it
    if (e.code == Ok)
        to.exec("PRAGMA journal_mode=DELETE", e);
    to.close();
    std::string why;
    if (e.code == Ok)
    {
        // A -wal of the old file would be taken for the new one's: bring it in first
        if (!vfsName() && fileExists(path + "-wal"))
        {
            Connection old;
            ErrorInfo ignored;
            Location o;
            o.path = path;
            if (old.open(o, Settings(), false, ignored) != Ok)
                fileRemove(path + "-wal"); // not a database: it is replaced anyway
        }
        if (fileExists(path + "-wal"))
            e.set(int(Busy), "the old file is in use: " + path);
        else if (!fileReplace(temp, path, why))
            e.set(InputOutput, "can't write " + path + ": " + why);
    }
    if (e.code != Ok)
        fileRemove(temp);
    return e.code;
}

} // namespace gmsqlite
