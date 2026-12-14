// GMSQLite's engine: everything but GameMaker. The game's thread calls it, except where a comment says otherwise.
#pragma once

#include "gmsqlite_sqlite3.h"

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <cstring>
#include <deque>
#include <functional>
#include <list>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

namespace gmsqlite
{

using u8 = std::uint8_t;
using u32 = std::uint32_t;
using u64 = std::uint64_t;
using i64 = std::int64_t;
using Bytes = std::vector<u8>;

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------

// SqliteError of spec.gmidl. SQLite's own codes are -1 to -26
enum Code : int
{
    Ok = 0,
    Error = -1,
    Busy = -5,
    OutOfMemory = -7,
    ReadOnly = -8,
    InputOutput = -10,
    Corrupt = -11,
    NotFound = -12,
    Full = -13,
    CannotOpen = -14,
    TooBig = -18,
    Misuse = -21,
    InvalidHandle = -100,
    InvalidArgument = -101,
    MissingValue = -102,
    NotReady = -103,
    Cancelled = -104,
    TimeLimit = -105,
    BufferTooSmall = -106,
    NewerVersion = -107,
    StorageConflict = -108
};

struct ErrorInfo
{
    int code = Ok;
    int extended = 0;
    int position = 0, line = 0, column = 0; // in letters, the first is 1. 0 = unknown
    std::string message, sql;

    void clear()
    {
        if (code == Ok)
            return;
        *this = ErrorInfo();
    }
    int set(int c, std::string text, int ext = 0)
    {
        *this = ErrorInfo();
        code = c;
        extended = ext;
        message = std::move(text);
        return c;
    }
    // Where in `text` it is: an offset in bytes
    void place(std::string_view text, std::size_t offset);
};

const char* codeName(int code);

// What the last call of the game's thread did
ErrorInfo& lastError();
inline int fail(int code, std::string message, int extended = 0) { return lastError().set(code, std::move(message), extended); }
inline void succeed() { lastError().clear(); }

// ---------------------------------------------------------------------------------------------------------------------
// Files (sq_files.cpp; sq_webfiles.cpp on HTML5). Paths are UTF-8
// ---------------------------------------------------------------------------------------------------------------------

struct Folders
{
    std::string save, included;
};
Folders& folders();
bool isAbsolute(std::string_view name);
std::string savePath(std::string_view name);
std::string includedPath(std::string_view name); // "" = C++ can't find it
bool fileExists(const std::string& path);
bool fileRead(const std::string& path, Bytes& out);
// All or nothing, also when the power goes: another file is written, then takes the name
bool fileWriteWhole(const std::string& path, const u8* data, std::size_t size, std::string& why);
bool fileReplace(const std::string& from, const std::string& to, std::string& why);
void fileRemove(const std::string& path);
bool makeFolderFor(const std::string& path);
// True where included files have to come through GameMaker
bool includedNeedsGame();
bool includedFromApk(std::string_view name, std::vector<unsigned char>& out); // Android: an included file. False on the other platforms. Only on the game's thread
const char* vfsName(); // null = SQLite's default

// ---------------------------------------------------------------------------------------------------------------------
// Values. docs/PACKED.md
// ---------------------------------------------------------------------------------------------------------------------

using Blob = std::shared_ptr<const Bytes>;

enum Cell : u8
{
    CellNull = 0,
    CellNumber = 1, // f64 that came from or becomes an INTEGER when it is whole
    CellInt64 = 2,
    CellReal = 3,
    CellText = 4,
    CellBlob = 5
};

struct Outcome
{
    ErrorInfo error;
    double changes = 0, lastId = 0, milliseconds = 0;
    Bytes packed;             // columns and rows, empty when the SQL gives none
    std::vector<Bytes> blobs; // what the packed cells name by number
};

// Everything in one piece, for another WebAssembly module
void writeOutcome(const Outcome& o, Bytes& out);
bool readOutcome(const u8* p, std::size_t n, Outcome& out);

struct Job;

struct Request
{
    std::string sql;
    Bytes params;
    std::vector<Blob> blobs;
};
void writeRequest(const Request& r, bool int64Always, Bytes& out);
bool readRequest(const u8* p, std::size_t n, Request& out, bool& int64Always);

// ---------------------------------------------------------------------------------------------------------------------
// Connections
// ---------------------------------------------------------------------------------------------------------------------

enum Journal { JournalWal = 0, JournalDelete = 1, JournalMemory = 2 };

struct Settings
{
    int journal = JournalWal;
    int safety = 1;
    int busyTimeout = 2000;
    int timeLimit = 0;
    bool foreignKeys = true;
    bool int64Always = false;
    int cacheSize = 2000;
};

struct Location
{
    std::string path;    // or the shared name of one in memory
    bool memory = false;
    bool readOnly = false;
    bool immutable = false; // an included file: nobody changes it, and nothing can be written beside it
    bool create = false;
};

// One sqlite3 with a few prepared statements kept. One thread at a time
class Connection
{
public:
    Connection() = default;
    ~Connection() { close(); }
    Connection(const Connection&) = delete;
    Connection& operator=(const Connection&) = delete;

    int open(const Location& where, const Settings& s, bool second, ErrorInfo& e);
    void close();
    sqlite3* handle() const { return m_db; }

    int apply(const Settings& s, bool journalToo, ErrorInfo& e);

    // What stops a call: a flag of a job, or a number of milliseconds from now on (0 = none)
    void guard(const std::atomic<bool>* cancel, int limit);

    sqlite3_stmt* prepare(std::string_view sql, ErrorInfo& e); // exactly one statement; the caller finalizes it
    // A statement of the cache, ready to use, for the whole of sql. Give it back with release()
    sqlite3_stmt* take(std::string_view sql, ErrorInfo& e);
    void release(sqlite3_stmt* s);
    void forget(); // the cache

    int run(const Request& r, Outcome& o);
    int run(std::string_view sql, const u8* params, std::size_t n, const std::vector<Blob>& blobs, Outcome& o);
    int script(std::string_view sql, Outcome& o);
    int exec(const char* sql, ErrorInfo& e); // for our own SQL

    int report(int rc, std::string_view sql, std::size_t base, ErrorInfo& e, bool preparing = false) const;
    Settings settings;

private:
    struct Kept
    {
        std::string sql;
        sqlite3_stmt* s;
        bool used;
    };
    static int onProgress(void* self);
    static int onBusy(void* self, int count);
    bool stopped() const;

    sqlite3* m_db = nullptr;
    std::list<Kept> m_kept;
    const std::atomic<bool>* m_cancel = nullptr;
    double m_deadline = 0;
    [[maybe_unused]] double m_busySince = 0;
    bool m_second = false;
};

// Puts the cells of the current row behind out
void writeRow(sqlite3_stmt* s, bool int64Always, Bytes& out, std::vector<Bytes>& blobs);
int parameterIndex(sqlite3_stmt* s, std::string_view name); // with or without its : @ $. 0 = there is none
int bindNumber(sqlite3_stmt* s, int index, double value);
// Copies a whole database into a file. Any thread
int backupTo(sqlite3* from, const std::string& path, const std::atomic<bool>* cancel, int patience, ErrorInfo& e);
double nowMs();
void sleepMs(int ms);
bool onlyBlanks(std::string_view sql);

// ---------------------------------------------------------------------------------------------------------------------
// Jobs
// ---------------------------------------------------------------------------------------------------------------------

enum JobKind { JobRun = 0, JobScript = 1, JobBackup = 2 };

struct Job
{
    u64 id = 0;
    int kind = JobRun;
    Request request;
    std::atomic<bool> cancel{false};
    bool here = false; // HTML5: not in a worker
    std::function<void(u64 id, Outcome&&)> done; // once, on any thread
};

// The jobs of one database, one after the other, on a connection of their own
class Lane : public std::enable_shared_from_this<Lane>
{
public:
    void add(std::shared_ptr<Job> job);
    bool cancel(u64 id);
    int count();
    void change(const Location& where, const Settings& s);
    // Cancels everything and waits for the one that runs. Afterwards the lane is as new
    void stop();
    bool step();    // one job; false = there are none. Called by the threads
    void dropped(); // the threads are gone
#if defined(__EMSCRIPTEN__)
    Connection* game = nullptr; // there is only one thread, and one connection
    bool turn();                // false = nothing to do now
    void answer(u64 id, const u8* p, std::size_t n);
    sqlite3_file* file = nullptr;
#endif

private:
    std::mutex m_lock;
    std::condition_variable m_quiet;
    std::deque<std::shared_ptr<Job>> m_waiting;
    std::shared_ptr<Job> m_active;
    bool m_scheduled = false;
    Location m_where;
    Settings m_settings;
    bool m_changed = false;
    Connection m_own;
};

bool usesGmJobs();
void stopThreads();

// ---------------------------------------------------------------------------------------------------------------------
// Databases, statements, results: numbers for GameMaker
// ---------------------------------------------------------------------------------------------------------------------

struct Database
{
    u64 id = 0;
    Location where;
    std::string shownPath;
    Connection main;
    std::shared_ptr<Lane> lane;
    int depth = 0;

    int transactions(); // open ones, as SQLite sees it
};

struct Statement
{
    u64 id = 0;
    Database* db = nullptr;
    sqlite3_stmt* s = nullptr;
    std::string sql;
    bool row = false;
};

struct Result
{
    Bytes packed;
    std::vector<Bytes> blobs;
};

struct Store
{
    std::map<u64, std::unique_ptr<Database>> databases;
    std::map<u64, std::unique_ptr<Statement>> statements;
    std::mutex resultLock; // jobs put results here
    std::map<u64, std::shared_ptr<Result>> results;
    std::vector<Blob> stage;
};
Store& store();
u64 nextId(); // any thread

Database* findDatabase(double id); // sets lastError
Statement* findStatement(double id);
std::shared_ptr<Result> findResult(double id);
double keepResult(Bytes packed, std::vector<Bytes> blobs); // any thread

double openDatabase(const Location& where, const std::string& shown, const Settings& s);
double openMemory(const u8* bytes, std::size_t size); // size 0 = an empty one
void closeDatabase(Database& db);
void closeAll();
bool isInUse(const std::string& path);
int serialize(Database& db, Bytes& out);
int restoreFrom(Database& db, const Location& from);

// ---------------------------------------------------------------------------------------------------------------------
// HTML5: the browser's storage (sq_webfiles.cpp). The other platforms are always ready
// ---------------------------------------------------------------------------------------------------------------------

enum StorageState { StorageFiles = 0, StorageLoading = 1, StorageBrowser = 2, StorageMemoryOnly = 3 };

struct StorageInfo
{
    int state = StorageFiles;
    bool saving = false;
    int error = 0;
    double bytes = 0;
};
StorageInfo storageInfo();
bool storageReady();
void storageStart(const std::string& game);
void storageStrict(const std::string& path, bool strict);
void whenReady(std::function<void()> f);
void whenSaved(const std::string& path, std::function<void(int)> f);

} // namespace gmsqlite
