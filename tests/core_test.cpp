// Tests of the C++ without GameMaker: tests/run.sh builds and runs it, with sanitizers and with a process that is killed
// while it writes.
#include "core/sq_core.h"
#include "core/sq_packed.h"
#include "native/GMSQLiteInternal_native.h"

#include <chrono>
#include <cmath>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <limits>
#include <string>
#include <sys/stat.h>
#include <sys/wait.h>
#include <thread>
#include <unistd.h>

#if defined(__linux__)
#include <dlfcn.h>
#endif

using namespace gmsqlite;
using gm::wire::GMBuffer;

static int gPassed = 0, gFailed = 0;
#define CHECK(x, ...)                                          \
    do                                                         \
    {                                                          \
        if (x)                                                 \
            gPassed++;                                         \
        else if (gFailed++ < 40)                               \
        {                                                      \
            std::printf("FAILED line %d: %s  ", __LINE__, #x); \
            std::printf("" __VA_ARGS__);                       \
            std::printf("  [%s, %d]\n", lastError().message.c_str(), lastError().extended); \
        }                                                      \
    } while (0)

static std::string gFolder;

struct Random
{
    u64 s;
    u64 next()
    {
        s ^= s << 13;
        s ^= s >> 7;
        s ^= s << 17;
        return s * 2685821657736338717ull;
    }
    int range(int a, int b) { return a + static_cast<int>((next() >> 33) % static_cast<u64>(b - a + 1)); }
};

// --- what GMSQLite_Tools does, in C++ --------------------------------------------------------------------------------

struct Value
{
    u8 type = CellNull;
    double d = 0;
    i64 i = 0;
    std::string t;
    bool operator==(const Value& o) const
    {
        if (type == CellNumber || type == CellReal)
            return o.type == type && std::memcmp(&d, &o.d, 8) == 0; // bit by bit: -0.0 is not 0
        return type == o.type && i == o.i && t == o.t;
    }
};
static Value num(double v) { Value x; x.type = CellNumber; x.d = v; return x; }
static Value flt(double v) { Value x; x.type = CellReal; x.d = v; return x; }
static Value big(i64 v) { Value x; x.type = CellInt64; x.i = v; return x; }
static Value txt(std::string v) { Value x; x.type = CellText; x.t = std::move(v); return x; }
static Value blob(std::string v) { Value x; x.type = CellBlob; x.t = std::move(v); return x; }

using Row = std::vector<Value>;
struct Table
{
    int code = 0;
    double changes = 0, last = 0;
    std::vector<std::string> columns;
    std::vector<Row> rows;
};

static void unpack(const Bytes& packed, const std::vector<Bytes>& blobs, Table& t)
{
    if (packed.empty())
        return;
    Reader r(packed.data(), packed.size());
    t.columns.resize(r.get<u32>());
    for (auto& c : t.columns)
        c = std::string(r.text());
    t.rows.resize(r.get<u32>());
    for (Row& row : t.rows)
        for (std::size_t c = 0; c < t.columns.size(); c++)
        {
            Value v;
            v.type = r.get<u8>();
            if (v.type == CellNumber || v.type == CellReal)
                v.d = r.get<double>();
            else if (v.type == CellInt64)
                v.i = r.get<i64>();
            else if (v.type == CellText)
                v.t = std::string(r.text());
            else if (v.type == CellBlob)
            {
                const u32 size = r.get<u32>(), at = r.get<u32>();
                v.t.assign(blobs[at].begin(), blobs[at].end());
                CHECK(size == v.t.size());
            }
            row.push_back(std::move(v));
        }
    CHECK(r.ok() && r.left() == 0);
}

static Bytes pack(const std::vector<Row>& sets)
{
    Bytes p;
    u32 staged = 0;
    put(p, static_cast<u32>(sets.size()));
    for (const Row& s : sets)
    {
        put(p, u8(s.empty() ? 0 : 1), static_cast<u32>(s.size()));
        for (const Value& v : s)
        {
            put(p, v.type);
            if (v.type == CellNumber || v.type == CellReal)
                put(p, v.d);
            else if (v.type == CellInt64)
                put(p, v.i);
            else if (v.type == CellText)
                putText(p, v.t);
            else if (v.type == CellBlob)
            {
                CHECK(__sqlite_stage_blob(GMBuffer(const_cast<char*>(v.t.data()), v.t.size()), 0, static_cast<double>(v.t.size())) == int(staged));
                put(p, staged++);
            }
        }
    }
    return p;
}

static Table runSets(double db, const std::string& sql, const std::vector<Row>& sets, std::size_t room = 4096)
{
    Bytes p = pack(sets), out(room);
    Table t;
    t.code = __sqlite_run(db, sql, GMBuffer(p.data(), p.size()), GMBuffer(out.data(), out.size()));
    Reader r(out.data(), out.size());
    CHECK(r.get<int>() == t.code);
    t.changes = r.get<double>();
    t.last = r.get<double>();
    const double result = r.get<double>();
    const u32 size = r.get<u32>();
    Bytes packed(out.begin() + 32, out.begin() + 32 + (size <= room - 32 ? size : 0));
    std::vector<Bytes> blobs;
    if (result > 0)
    {
        if (packed.empty())
        {
            CHECK(__sqlite_result_size(result) == size);
            packed.resize(size);
            CHECK(__sqlite_result_read(result, 0, GMBuffer(packed.data(), size), 0) == size);
        }
        blobs = findResult(result)->blobs;
        CHECK(__sqlite_result_free(result) == 0);
    }
    unpack(packed, blobs, t);
    return t;
}
static Table run(double db, const std::string& sql, const Row& values = {}, std::size_t room = 4096) { return runSets(db, sql, {values}, room); }
static Value one(double db, const std::string& sql, const Row& values = {})
{
    const Table t = run(db, sql, values);
    return t.rows.size() == 1 && t.rows[0].size() == 1 ? t.rows[0][0] : txt("<" + std::to_string(t.rows.size()) + " rows: " + lastError().message + ">");
}

static void clean()
{
    sqlite_shutdown();
    CHECK(std::system(("rm -rf '" + gFolder + "' && mkdir -p '" + gFolder + "/save' '" + gFolder + "/included'").c_str()) == 0);
    __sqlite_set_folders(gFolder + "/save", gFolder + "/included/", "Test");
}

// ---------------------------------------------------------------------------------------------------------------------

static void testValues(Random& r)
{
    const double inf = std::numeric_limits<double>::infinity();
    const double db = __sqlite_open("values.db", 0);
    CHECK(db > 0);
    CHECK(__sqlite_script(db, "CREATE TABLE v(n INTEGER PRIMARY KEY, x)") == 0);
    Row all = {Value(), num(0), num(1), num(-1), num(9007199254740992.0), num(-9007199254740992.0), big(9007199254740993), big(INT64_MAX), big(INT64_MIN), big(-9007199254740993),
               flt(0.1), flt(-0.0), flt(5.0), flt(1e308), flt(5e-324), flt(inf), flt(-inf), flt(1.0 / 3), flt(9007199254740992.0), flt(1e300), txt(""), txt("a"), txt("ñandú ☃ 😀 'quote' \"two\" \\ \n\t"),
               txt(std::string(100000, 'x')), blob(""), blob(std::string("\0\1\0\xff", 4)), blob(std::string(300000, '\0'))};
    for (int i = 0; i < 200; i++)
    {
        const u64 bits = r.next();
        double d;
        std::memcpy(&d, &bits, 8);
        if (d == d)
            all.push_back(flt(d));
        const i64 n = static_cast<i64>(bits) >> r.range(0, 10);
        all.push_back(n >= -9007199254740992 && n <= 9007199254740992 ? num(static_cast<double>(n)) : big(n));
        std::string b(static_cast<std::size_t>(r.range(0, 2000)), 0);
        for (char& c : b)
            c = static_cast<char>(r.next());
        all.push_back(blob(b));
    }
    std::vector<Row> sets;
    for (const Value& v : all)
        sets.push_back({v});
    const Table in = runSets(db, "INSERT INTO v(x) VALUES(?)", sets);
    CHECK(in.code == 0 && in.changes == double(all.size()) && in.last == double(all.size()), "%d %g %g", in.code, in.changes, in.last);
    for (int round = 0; round < 2; round++)
    {
        const double d = round ? __sqlite_open("values.db", 2) : db;
        const Table out = run(d, "SELECT x, typeof(x) FROM v ORDER BY n", {}, round ? 64 : 10000000);
        CHECK(out.rows.size() == all.size());
        for (std::size_t i = 0; i < out.rows.size(); i++)
        {
            CHECK(out.rows[i][0] == all[i], "value %d: type %d -> %d, %s", int(i), all[i].type, out.rows[i][0].type, out.rows[i][1].t.c_str());
            const char* want[] = {"null", "integer", "integer", "real", "text", "blob"};
            CHECK(out.rows[i][1].t == want[all[i].type], "value %d is %s", int(i), out.rows[i][1].t.c_str());
        }
        // row by row
        const double s = sqlite_prepare(d, "SELECT x FROM v ORDER BY n");
        std::size_t i = 0;
        while (sqlite_step(s) == 1)
        {
            const Value& v = all[i++];
            const int type = sqlite_column_type(s, 0);
            CHECK(type == (v.type == 0 ? 0 : v.type <= 2 ? 1 : v.type - 1), "%d %d", type, v.type);
            if (v.type == CellNumber || v.type == CellReal)
            {
                const double x = sqlite_column_number(s, 0);
                CHECK(std::memcmp(&x, &v.d, 8) == 0);
            }
            else if (v.type == CellInt64)
                CHECK(static_cast<i64>(sqlite_column_int64(s, 0)) == v.i);
            else if (v.type == CellText)
                CHECK(sqlite_column_text(s, 0) == v.t && sqlite_column_size(s, 0) == double(v.t.size()));
            else if (v.type == CellBlob)
            {
                std::string b(v.t.size() + 3, 'q');
                CHECK(sqlite_column_blob(s, 0, GMBuffer(&b[0], b.size()), 3) == double(v.t.size()) && b.compare(3, std::string::npos, v.t) == 0);
                if (!v.t.empty())
                    CHECK(sqlite_column_blob(s, 0, GMBuffer(&b[0], v.t.size() - 1), 0) == BufferTooSmall);
            }
        }
        CHECK(i == all.size() && lastError().code == 0);
        CHECK(sqlite_finalize(s) == 0 && sqlite_finalize(s) == InvalidHandle);
        if (round)
        {
            CHECK(run(d, "INSERT INTO v(x) VALUES(1)").code == ReadOnly);
            CHECK(sqlite_close(d) == 0);
        }
    }
    // the other way of binding
    const double s = sqlite_prepare(db, "SELECT :a, :b, :c, :d, :e, :f");
    const std::string bytes("\0z", 2);
    CHECK(sqlite_bind_count(s) == 6 && sqlite_bind_index(s, "c") == 3 && sqlite_bind_index(s, ":c") == 3 && sqlite_bind_index(s, "zz") == 0);
    CHECK(sqlite_bind_number(s, 1, 7) == 0 && sqlite_bind_real(s, 2, 7) == 0 && sqlite_bind_int64(s, 3, static_cast<u64>(INT64_MIN)) == 0 && sqlite_bind_text(s, 4, "hi") == 0 && sqlite_bind_null(s, 5) == 0);
    CHECK(sqlite_bind_blob(s, 6, GMBuffer(const_cast<char*>(bytes.data()), 2), 0, -1) == 0);
    CHECK(sqlite_bind_number(s, 7, 7) == -25 && sqlite_bind_number(s, 0, 7) == -25);
    CHECK(sqlite_column_number(s, 0) == 0 && lastError().code == Misuse);
    CHECK(sqlite_step(s) == 1 && sqlite_column_type(s, 0) == 1 && sqlite_column_type(s, 1) == 2 && sqlite_column_int64(s, 2) == static_cast<u64>(INT64_MIN) && sqlite_column_text(s, 3) == "hi" && sqlite_column_type(s, 4) == 0 && sqlite_column_size(s, 5) == 2);
    CHECK(sqlite_column_count(s) == 6 && sqlite_column_name(s, 1) == ":b" && sqlite_column_type(s, 6) == -25);
    CHECK(sqlite_bind_number(s, 1, 8.5) == 0 && sqlite_step(s) == 1 && sqlite_column_number(s, 0) == 8.5 && sqlite_column_number(s, 1) == 7);
    CHECK(sqlite_step(s) == 0 && sqlite_step(s) == 1 && sqlite_reset(s) == 0);
    CHECK(sqlite_bind_number(s, 1, std::nan("")) == 0 && sqlite_step(s) == 1 && sqlite_column_type(s, 0) == 0);
    sqlite_close(db);
    CHECK(sqlite_step(s) == InvalidHandle);
    CHECK(sqlite_close(db) == InvalidHandle && sqlite_is_open(db) == false);
}

static void testErrors()
{
    const double db = sqlite_open_memory();
    CHECK(__sqlite_script(db, "CREATE TABLE t(a UNIQUE, b NOT NULL);\nINSERT INTO t VALUES(1, 2);") == 1);
    CHECK(run(db, "SELECT *\nFROM t WHERE ñ = 1 AND zz = 1").code == Error);
    CHECK(sqlite_last_error_line() == 2 && sqlite_last_error_column() == 14 && sqlite_last_error_position() == 23, "%d %d %d", sqlite_last_error_line(), sqlite_last_error_column(), sqlite_last_error_position());
    CHECK(sqlite_last_error().find("no such column") != std::string::npos && sqlite_last_error().find("line 2, column 14") != std::string::npos);
    CHECK(__sqlite_script(db, "SELECT 1;\n\n  SELEC 2;") == Error && sqlite_last_error_line() == 3 && sqlite_last_error_column() == 3);
    CHECK(run(db, "INSERT INTO t VALUES(1, 3)").code == -19 && sqlite_last_error_extended() == 2067 && sqlite_last_error() == "UNIQUE constraint failed: t.a" && sqlite_last_error_sql() == "INSERT INTO t VALUES(1, 3)");
    CHECK(run(db, "INSERT INTO t VALUES(2, NULL)").code == -19 && sqlite_last_error_extended() == 1299);
    CHECK(run(db, "SELECT 1; SELECT 2").code == InvalidArgument && sqlite_last_error_column() == 11);
    CHECK(run(db, "SELECT 1; -- the end\n /* really */ ;").code == 0);
    CHECK(run(db, "  -- nothing").code == InvalidArgument);
    CHECK(run(db, "SELECT ?, ?", {num(1)}).code == MissingValue && run(db, "SELECT 1", {num(1)}).code == MissingValue);
    CHECK(run(db, "SELECT \"nothing\"").code == Error); // not a text
    CHECK(__sqlite_script(db, "SELECT ?") == MissingValue);
    CHECK(run(0, "SELECT 1").code == InvalidHandle && run(-5, "SELECT 1").code == InvalidHandle && run(1e300, "SELECT 1").code == InvalidHandle && run(std::nan(""), "SELECT 1").code == InvalidHandle);
    CHECK(run(db, "SELECT 1").code == 0 && sqlite_last_error().empty() && sqlite_last_error_code() == 0);
    // all sets or none
    CHECK(runSets(db, "INSERT INTO t VALUES(?, 1)", {{num(10)}, {num(11)}, {num(10)}}).code == -19 && one(db, "SELECT count(*) FROM t").d == 1 && sqlite_transaction_depth(db) == 0);
    // a script that fails doesn't leave its transaction open
    CHECK(__sqlite_script(db, "BEGIN; INSERT INTO t VALUES(20, 1); INSERT INTO t VALUES(20, 1); COMMIT;") == -19 && sqlite_transaction_depth(db) == 0 && one(db, "SELECT count(*) FROM t").d == 1);
    // damaged packed values
    Bytes out(100);
    for (Bytes bad : {Bytes{1, 0, 0, 0, 1, 5, 0, 0, 0, 1}, Bytes{1, 0, 0, 0, 1, 1, 0, 0, 0, 99}, Bytes{1, 0, 0, 0, 1, 1, 0, 0, 0, 4, 65}, Bytes{1, 0, 0, 0, 1, 1, 0, 0, 0, 5, 9, 0, 0, 0}})
        CHECK(__sqlite_run(db, "SELECT ?", GMBuffer(bad.data(), bad.size()), GMBuffer(out.data(), out.size())) < 0);
    // a limit
    CHECK(sqlite_set_option(db, 3, 50) == 0);
    const double start = nowMs();
    CHECK(run(db, "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) SELECT count(*) FROM n").code == TimeLimit && nowMs() - start < 3000);
    CHECK(sqlite_set_option(db, 3, 0) == 0);
    CHECK(sqlite_set_option(db, 9, 0) == InvalidArgument && sqlite_set_option(db, 1, 3) == InvalidArgument && sqlite_set_option(db, 1, 0.5) == InvalidArgument);
    CHECK(sqlite_error_name(-19) == "Constraint");
    // features
    CHECK(one(db, "SELECT json_extract('{\"a\":[1,2,{\"b\":\"x\"}]}', '$.a[2].b')").t == "x");
    CHECK(__sqlite_script(db, "CREATE VIRTUAL TABLE f USING fts5(name, body); INSERT INTO f VALUES('Iron sword', 'sharp'), ('Wooden shield', 'heavy');"
                              "CREATE VIRTUAL TABLE r USING rtree(id, x0, x1, y0, y1); INSERT INTO r VALUES(1, 0, 10, 0, 10), (2, 20, 30, 20, 30);") == 4);
    CHECK(one(db, "SELECT name FROM f WHERE f MATCH 'swo*'").t == "Iron sword" && one(db, "SELECT id FROM r WHERE x1 >= 25 AND x0 <= 26").d == 2);
    CHECK(one(db, "SELECT sqrt(16)").d == 4);
    // not through SQL
    CHECK(__sqlite_script(db, "PRAGMA writable_schema=1; UPDATE sqlite_schema SET sql = 'x'") < 0);
    sqlite_close(db);
}

static void testTransactions()
{
    const double db = __sqlite_open("tx.db", 0);
    __sqlite_script(db, "CREATE TABLE t(a)");
    const auto count = [&] { return one(db, "SELECT count(*) FROM t").d; };
    const auto add = [&] { run(db, "INSERT INTO t VALUES(1)"); };
    CHECK(sqlite_commit(db) == Misuse && sqlite_rollback(db) == Misuse);
    CHECK(sqlite_begin(db) == 0 && sqlite_transaction_depth(db) == 1);
    add();
    CHECK(sqlite_begin(db) == 0 && sqlite_transaction_depth(db) == 2);
    add();
    CHECK(sqlite_begin(db) == 0);
    add();
    CHECK(count() == 3 && sqlite_rollback(db) == 0 && count() == 2 && sqlite_rollback(db) == 0 && count() == 1 && sqlite_transaction_depth(db) == 1);
    CHECK(sqlite_begin(db) == 0);
    add();
    CHECK(sqlite_commit(db) == 0 && count() == 2 && sqlite_commit(db) == 0 && sqlite_transaction_depth(db) == 0 && count() == 2);
    CHECK(sqlite_begin(db) == 0);
    add();
    CHECK(sqlite_backup(db, "x.db") == Busy && sqlite_set_option(db, 0, 1) == Busy && sqlite_set_option(db, 2, 100) == 0);
    sqlite_close(db); // takes it back
    const double again = __sqlite_open("tx.db", 1);
    CHECK(one(again, "SELECT count(*) FROM t").d == 2);
    // somebody else writes
    const double other = __sqlite_open("tx.db", 0);
    CHECK(other > 0 && sqlite_set_option(other, 2, 50) == 0 && sqlite_begin(again) == 0 && sqlite_begin(other) == Busy && one(other, "SELECT count(*) FROM t").d == 2);
    CHECK(sqlite_rollback(again) == 0 && sqlite_begin(other) == 0 && sqlite_rollback(other) == 0);
    CHECK(sqlite_file_delete("tx.db") == Busy);
    sqlite_close(other);
    sqlite_close(again);
    CHECK(sqlite_file_exists("tx.db") && !fileExists(savePath("tx.db-wal")));
    CHECK(sqlite_file_delete("tx.db") == 0 && !sqlite_file_exists("tx.db") && sqlite_file_delete("tx.db") == NotFound);
}

static void testFiles()
{
    CHECK(__sqlite_open("none.db", 1) == 0 && sqlite_last_error_code() == NotFound && __sqlite_open("none.db", 2) == 0 && __sqlite_open("none.db", 3) == 0 && __sqlite_open("", 0) == 0 && __sqlite_open("a.db", 7) == 0);
    // an included file, with capitals in its name that GameMaker made small, and with a write-ahead log's mark
    {
        const double made = __sqlite_open("made.db", 0);
        __sqlite_script(made, "CREATE TABLE items(name); INSERT INTO items VALUES('lamp');");
        CHECK(sqlite_get_option(made, 0) == 0);
        sqlite_close(made);
        Bytes all;
        std::string why;
        CHECK(fileRead(savePath("made.db"), all) && all[18] == 2 && fileWriteWhole(gFolder + "/included/data/items é.db", all.data(), all.size(), why));
        chmod((gFolder + "/included/data/items é.db").c_str(), 0444);
        chmod((gFolder + "/included/data").c_str(), 0555);
    }
    for (const int mode : {2, 3})
    {
        const double i = __sqlite_open("Data/Items é.db", mode);
        CHECK(i > 0 && one(i, "SELECT name FROM items").t == "lamp" && run(i, "DELETE FROM items").code == ReadOnly && sqlite_begin(i) == 0 && sqlite_commit(i) == 0);
        sqlite_close(i);
    }
    const double copy = __sqlite_open("Data/Items é.db", 0);
    CHECK(copy > 0 && run(copy, "INSERT INTO items VALUES('rope')").changes == 1 && sqlite_get_path(copy) == gFolder + "/save/Data/Items é.db");
    sqlite_close(copy);
    const double now = __sqlite_open("Data/Items é.db", 2), old = __sqlite_open("Data/Items é.db", 3);
    CHECK(one(now, "SELECT count(*) FROM items").d == 2 && one(old, "SELECT count(*) FROM items").d == 1);
    sqlite_shutdown();
    chmod((gFolder + "/included/data").c_str(), 0755);

    // bytes
    const double db = __sqlite_open("b.db", 0);
    __sqlite_script(db, "CREATE TABLE t(a); WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 5000) INSERT INTO t SELECT i FROM n;");
    const double bytes = __sqlite_serialize(db);
    const double size = __sqlite_result_size(bytes);
    Bytes buffer(static_cast<std::size_t>(size) + 10);
    CHECK(size > 10000 && __sqlite_result_read(bytes, 0, GMBuffer(buffer.data(), buffer.size()), 10) == size && __sqlite_result_free(bytes) == 0);
    const double mem = sqlite_open_buffer(GMBuffer(buffer.data(), buffer.size()), 10, -1);
    CHECK(mem > 0 && one(mem, "SELECT sum(a) FROM t").d == 12502500 && sqlite_get_path(mem) == ":memory:" && sqlite_check(mem) == "ok" && run(mem, "DELETE FROM t").changes == 5000);
    CHECK(sqlite_open_buffer(GMBuffer(buffer.data(), buffer.size()), 11, -1) == 0 && sqlite_open_buffer(GMBuffer(buffer.data(), 5), 0, 9) == 0 && sqlite_open_buffer(GMBuffer(), 0, -1) == 0);
    const double inc = __sqlite_open_included("i.db", 3, GMBuffer(buffer.data() + 10, buffer.size() - 10), size);
    CHECK(inc > 0 && one(inc, "SELECT count(*) FROM t").d == 5000 && run(inc, "DELETE FROM t").code == ReadOnly);
    const double inc2 = __sqlite_open_included("sub/dir/i.db", 0, GMBuffer(buffer.data() + 10, buffer.size() - 10), size);
    CHECK(inc2 > 0 && run(inc2, "DELETE FROM t").changes == 5000 && sqlite_file_exists("sub/dir/i.db"));

    // backup and restore
    CHECK(sqlite_backup(db, "backup/one.db") == 0 && sqlite_backup(db, "b.db") == Busy && !fileExists(savePath("backup/one.db.gmsqlite-new")) && !fileExists(savePath("backup/one.db-journal")));
    __sqlite_script(db, "DELETE FROM t; CREATE TABLE more(a);");
    CHECK(sqlite_restore(db, "backup/one.db") == 0 && one(db, "SELECT sum(a) FROM t").d == 12502500 && run(db, "SELECT * FROM more").code == Error && sqlite_get_option(db, 0) == 0);
    CHECK(sqlite_restore(mem, "backup/one.db") == 0 && one(mem, "SELECT sum(a) FROM t").d == 12502500);
    CHECK(sqlite_restore(inc, "backup/one.db") == ReadOnly && sqlite_restore(db, "nothing.db") == NotFound);
    {
        const double p = __sqlite_open("wal.db", 0); // a file with a write-ahead log
        __sqlite_script(p, "CREATE TABLE t(a); INSERT INTO t VALUES(43);");
        CHECK(sqlite_restore(mem, "wal.db") == 0 && one(mem, "SELECT a FROM t").d == 43);
        CHECK(sqlite_restore(db, "wal.db") == 0 && one(db, "SELECT a FROM t").d == 43);
        sqlite_close(p);
    }
    {
        const double p = __sqlite_open("pages.db", 0); // other page size
        __sqlite_script(p, "PRAGMA journal_mode=DELETE; PRAGMA page_size=1024; VACUUM; CREATE TABLE t(a); INSERT INTO t VALUES(42);");
        sqlite_close(p);
        CHECK(sqlite_restore(db, "pages.db") == 0 && one(db, "SELECT a FROM t").d == 42 && sqlite_get_option(db, 0) == 0, "%g", sqlite_get_option(db, 0));
        CHECK(sqlite_restore(db, "backup/one.db") == 0 && one(db, "SELECT sum(a) FROM t").d == 12502500);
    }
    // damaged files
    {
        Bytes all;
        std::string why;
        fileRead(savePath("backup/one.db"), all);
        for (std::size_t i = 4096 * 3; i < 4096 * 4; i++)
            all[i] = 0xA5;
        fileWriteWhole(savePath("bad.db"), all.data(), all.size(), why);
        CHECK(sqlite_restore(db, "bad.db") == Corrupt && one(db, "SELECT sum(a) FROM t").d == 12502500);
        const double bad = __sqlite_open("bad.db", 1);
        CHECK(bad > 0 && sqlite_check(bad) != "ok" && run(bad, "SELECT sum(a) FROM t").code == Corrupt);
        sqlite_close(bad);
        std::fill(all.begin(), all.end(), u8(7));
        fileWriteWhole(savePath("text.db"), all.data(), all.size(), why);
        CHECK(__sqlite_open("text.db", 0) == 0 && sqlite_last_error_code() == -26);
        CHECK(sqlite_backup(db, "text.db") == 0);
        const double good = __sqlite_open("text.db", 0);
        CHECK(good > 0 && one(good, "SELECT count(*) FROM t").d == 5000);
        sqlite_close(good);
    }
    // journal
    CHECK(sqlite_set_option(db, 0, 1) == 0 && sqlite_get_option(db, 0) == 1 && run(db, "INSERT INTO t VALUES(1)").code == 0 && !fileExists(savePath("b.db-wal")));
    CHECK(sqlite_set_option(db, 0, 0) == 0 && sqlite_get_option(db, 0) == 0 && run(db, "INSERT INTO t VALUES(1)").code == 0 && fileExists(savePath("b.db-wal")));
    CHECK(sqlite_flush(db, std::nullopt) == 0 && sqlite_flush(mem, std::nullopt) == 0 && sqlite_flush(99999, std::nullopt) == InvalidHandle);
    // foreign keys
    __sqlite_script(db, "CREATE TABLE p(id INTEGER PRIMARY KEY); CREATE TABLE c(p REFERENCES p(id));");
    CHECK(run(db, "INSERT INTO c VALUES(5)").code == -19 && sqlite_set_option(db, 4, 0) == 0 && run(db, "INSERT INTO c VALUES(5)").code == 0 && sqlite_get_option(db, 4) == 0);
    CHECK(sqlite_set_option(db, 5, 1) == 0 && one(db, "SELECT 5").type == CellInt64);
    // blobs in parts
    __sqlite_script(db, "CREATE TABLE files(id INTEGER PRIMARY KEY, data); INSERT INTO files VALUES(1, zeroblob(100)), (2, 'text'), (3, 5);");
    std::string part = "0123456789", back(10, ' ');
    CHECK(sqlite_blob_size(db, "files", "data", 1) == 100 && sqlite_blob_write(db, "files", "data", 1, 90, -1, GMBuffer(&part[0], 10), 5) == 5);
    CHECK(sqlite_blob_read(db, "files", "data", 1, 90, 5, GMBuffer(&back[0], 10), 2) == 5 && back == "  56789   ");
    CHECK(sqlite_blob_write(db, "files", "data", 1, 96, 5, GMBuffer(&part[0], 10), 0) == InvalidArgument && sqlite_blob_read(db, "files", "data", 1, 0, -1, GMBuffer(&back[0], 10), 0) == BufferTooSmall);
    CHECK(sqlite_blob_size(db, "files", "data", 3) < 0 && sqlite_blob_size(db, "files", "nope", 1) < 0 && sqlite_blob_size(db, "files", "data", 9) < 0);
    const auto info = sqlite_get_info();
    CHECK(info.databases == 4 && info.statements == 0 && info.results == 0 && info.jobs == 0, "%g %g %g %g", info.databases, info.statements, info.results, info.jobs);
    sqlite_shutdown();
    CHECK(sqlite_get_info().databases == 0);
}

// ---------------------------------------------------------------------------------------------------------------------

struct Waiter
{
    std::mutex m;
    std::condition_variable c;
    std::vector<std::pair<u64, Outcome>> got;
    void operator()(u64 id, Outcome&& o)
    {
        std::lock_guard<std::mutex> l(m);
        got.emplace_back(id, std::move(o));
        c.notify_all();
    }
    bool wait(std::size_t n)
    {
        std::unique_lock<std::mutex> l(m);
        return c.wait_for(l, std::chrono::seconds(60), [&] { return got.size() >= n; });
    }
};

static u64 start(double db, Waiter& w, const std::string& sql, int kind = JobRun, const std::vector<Row>& sets = {{}})
{
    auto j = std::make_shared<Job>();
    j->id = nextId();
    j->kind = kind;
    j->request.sql = sql;
    j->request.params = pack(sets);
    j->request.blobs = std::move(store().stage);
    store().stage.clear();
    j->done = [&w](u64 id, Outcome&& o) { w(id, std::move(o)); };
    const u64 id = j->id;
    findDatabase(db)->lane->add(std::move(j));
    return id;
}

static const char* kForever = "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) SELECT count(*) FROM n";

static void testJobs(Random& r, bool file)
{
    const double db = file ? __sqlite_open("jobs.db", 0) : sqlite_open_memory();
    __sqlite_script(db, "CREATE TABLE IF NOT EXISTS t(a INTEGER PRIMARY KEY, b)");
    {
        Waiter w;
        std::vector<u64> ids;
        for (int i = 0; i < 50; i++)
            ids.push_back(start(db, w, "INSERT INTO t(b) VALUES(?)", JobRun, {{num(i)}, {blob("xyz")}}));
        ids.push_back(start(db, w, "SELECT count(*), max(a) FROM t"));
        CHECK(w.wait(51));
        bool order = true;
        for (std::size_t i = 0; i < w.got.size(); i++)
            order = order && w.got[i].first == ids[i] && w.got[i].second.error.code == 0;
        CHECK(order, "%s", w.got[0].second.error.message.c_str());
        Table t;
        unpack(w.got[50].second.packed, w.got[50].second.blobs, t);
        CHECK(t.rows.size() == 1 && t.rows[0][0].d == 100, "%g", t.rows.empty() ? -1 : t.rows[0][0].d);
        CHECK(one(db, "SELECT count(*) FROM t").d == 100 && sqlite_jobs(db) == 0);
    }
    {
        Waiter w;
        const u64 a = start(db, w, kForever), b = start(db, w, "SELECT 1"), c = start(db, w, "SELEC"), d = start(db, w, "INSERT INTO t(b) SELECT i FROM (WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) SELECT i FROM n)");
        CHECK(sqlite_cancel(double(b)) == 0 && w.got.size() == 1 && w.got[0].first == b && w.got[0].second.error.code == Cancelled && sqlite_cancel(double(b)) == InvalidHandle);
        std::this_thread::sleep_for(std::chrono::milliseconds(r.range(0, 30)));
        CHECK(sqlite_cancel(double(a)) == 0 && w.wait(3) && w.got[1].first == a && w.got[1].second.error.code == Cancelled && w.got[2].first == c && w.got[2].second.error.code == Error && w.got[2].second.error.position == 1);
        std::this_thread::sleep_for(std::chrono::milliseconds(r.range(0, 30)));
        CHECK(sqlite_cancel(double(d)) == 0 && w.wait(4) && w.got[3].second.error.code == Cancelled && one(db, "SELECT count(*) FROM t").d == 100);
    }
    if (file)
    {
        // the game's transaction is open for a while: reading sees the old state, writing waits
        Waiter w;
        sqlite_begin(db);
        run(db, "DELETE FROM t");
        start(db, w, "SELECT count(*) FROM t");
        CHECK(w.wait(1));
        Table t;
        unpack(w.got[0].second.packed, {}, t);
        CHECK(t.rows[0][0].d == 100);
        start(db, w, "INSERT INTO t(b) VALUES('late')");
        std::this_thread::sleep_for(std::chrono::milliseconds(50));
        CHECK(w.got.size() == 1 && sqlite_commit(db) == 0 && w.wait(2) && w.got[1].second.error.code == 0 && w.got[1].second.changes == 1 && one(db, "SELECT count(*) FROM t").d == 1);
        // a backup, and the options of the job's connection
        CHECK(sqlite_set_option(db, 5, 1) == 0);
        start(db, w, savePath("copy.db"), JobBackup);
        start(db, w, "SELECT count(*) FROM t");
        CHECK(w.wait(4) && w.got[2].second.error.code == 0 && w.got[3].second.packed.size() > 9, "%s", w.got[2].second.error.message.c_str());
        Table big1;
        unpack(w.got[3].second.packed, {}, big1);
        CHECK(big1.rows[0][0].type == CellInt64 && sqlite_set_option(db, 5, 0) == 0);
        const double copy = __sqlite_open("copy.db", 1);
        CHECK(one(copy, "SELECT b FROM t").t == "late");
        sqlite_close(copy);
        CHECK(sqlite_set_option(db, 0, 1) == 0 && sqlite_set_option(db, 0, 0) == 0);
    }
    {
        // closing with jobs
        Waiter w;
        for (int i = 0; i < 5; i++)
            start(db, w, i == 1 ? "SELECT 1" : kForever);
        std::this_thread::sleep_for(std::chrono::milliseconds(r.range(0, 20)));
        if (r.range(0, 1))
            sqlite_close(db);
        else
            sqlite_shutdown();
        CHECK(w.wait(5));
        for (const auto& g : w.got)
            CHECK(g.second.error.code == Cancelled);
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        CHECK(w.got.size() == 5);
    }
    sqlite_shutdown();
}

// --- a process that is killed ----------------------------------------------------------------------------------------

static void writer(int out, int journal, int safety)
{
    __sqlite_set_folders(gFolder + "/save", "", "Test");
    const double db = __sqlite_open("kill.db", 0);
    if (db <= 0 || sqlite_set_option(db, 0, journal) != 0 || sqlite_set_option(db, 1, safety) != 0)
        _exit(1);
    // Every commit moves money between accounts (the sum stays), counts itself, and replaces a large text
    __sqlite_script(db, "CREATE TABLE IF NOT EXISTS gold(id INTEGER PRIMARY KEY, n); CREATE TABLE IF NOT EXISTS state(id INTEGER PRIMARY KEY, n, text);"
                        "INSERT OR IGNORE INTO gold SELECT value, 100 FROM json_each('[1,2,3,4,5,6,7,8,9,10]'); INSERT OR IGNORE INTO state VALUES(1, 0, '');");
    Random r{static_cast<u64>(getpid()) * 77777 + 1};
    for (;;)
    {
        sqlite_begin(db);
        const int a = r.range(1, 10), b = r.range(1, 10), n = r.range(1, 50);
        run(db, "UPDATE gold SET n = n - ? WHERE id = ?", {num(n), num(a)});
        run(db, "UPDATE state SET n = n + 1, text = ?", {txt(std::string(static_cast<std::size_t>(r.range(0, 60000)), 'a'))});
        run(db, "UPDATE gold SET n = n + ? WHERE id = ?", {num(n), num(b)});
        const double now = one(db, "SELECT n FROM state").d;
        if (sqlite_commit(db) != 0)
            _exit(2);
        if (write(out, &now, sizeof now) != sizeof now)
            _exit(3);
    }
}

static void testKill(Random& r, int rounds)
{
    const struct
    {
        int journal, safety;
    } kinds[] = {{0, 1}, {1, 1}, {0, 0}, {1, 0}};
    for (const auto& k : kinds)
    {
        clean();
        double committed = 0;
        for (int i = 0; i < rounds; i++)
        {
            int pipes[2];
            if (pipe(pipes) != 0)
                return;
            const pid_t child = fork();
            if (child == 0)
            {
                close(pipes[0]);
                writer(pipes[1], k.journal, k.safety);
            }
            close(pipes[1]);
            double last = 0;
            if (read(pipes[0], &last, sizeof last) == sizeof last) // it writes now
            {
                committed = last;
                usleep(static_cast<useconds_t>(r.range(0, 30000)));
            }
            kill(child, SIGKILL);
            while (read(pipes[0], &last, sizeof last) == sizeof last)
                committed = last;
            close(pipes[0]);
            int status = 0;
            waitpid(child, &status, 0);
            CHECK(WIFSIGNALED(status), "exit %d", WEXITSTATUS(status));
            const double db = __sqlite_open("kill.db", 0);
            const double n = one(db, "SELECT n FROM state").d;
            CHECK(sqlite_check(db) == "ok" && one(db, "SELECT sum(n) FROM gold").d == 1000);
            CHECK(n == committed || n == committed + 1, "told %g, has %g", committed, n);
            committed = n;
            sqlite_close(db);
        }
        std::printf("killed %d times with journal %d, safety %d: %g commits\n", rounds, k.journal, k.safety, committed);
    }
}

// Emoji as GameMaker's HTML5 runner writes them
static void testHalves()
{
    const auto join = [](std::string t) {
        std::string keep;
        return std::string(joinHalves(t, keep));
    };
    const std::string face = "\xED\xA0\xBD\xED\xB8\x80", good = "\xF0\x9F\x98\x80", lost = "\xEF\xBF\xBD";
    CHECK(join("") == "" && join("a\xE2\x98\x83") == "a\xE2\x98\x83" && join(good) == good);
    CHECK(join("\xED\x9F\xBF") == "\xED\x9F\xBF" && join("\xED") == "\xED" && join("\xED\xA0") == "\xED\xA0"); // U+D7FF, and cut texts
    CHECK(join(face) == good && join("a" + face + face + "b") == "a" + good + good + "b" && join("\xED\x9F\xBF" + face) == "\xED\x9F\xBF" + good);
    CHECK(join("\xED\xA0\x80\xED\xB0\x80") == "\xF0\x90\x80\x80" && join("\xED\xAF\xBF\xED\xBF\xBF") == "\xF4\x8F\xBF\xBF"); // the first and the last
    CHECK(join("\xED\xA0\xBD") == lost && join("x\xED\xB8\x80y") == "x" + lost + "y" && join("\xED\xA0\xBD" + face) == lost + good);
}

int main(int argc, char** argv)
{
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 10;
    testHalves();
    const bool kills = argc > 2 && std::string(argv[2]) == "kill";
    gFolder = "/tmp/gmsqlite_test_" + std::to_string(getpid());
    std::printf("%s, GMJobs: %s\n", sqlite_get_version().c_str(), usesGmJobs() ? "yes" : "no");
    if (kills)
    {
        Random r{99};
        testKill(r, rounds);
    }
    else
        for (int i = 0; i < rounds; i++)
        {
            Random r{static_cast<u64>(i) * 7919 + 12345};
            clean();
            testValues(r);
            testErrors();
            testTransactions();
            testFiles();
            testJobs(r, true);
            testJobs(r, false);
        }
    clean();
    CHECK(std::system(("rm -rf '" + gFolder + "'").c_str()) == 0);
    std::printf("%s %d passed, %d failed\n", gFailed ? "FAIL" : "PASS", gPassed, gFailed);
    return gFailed ? 1 : 0;
}
