// The autotest: calls every function of GMSQLite. What it reads also goes into one checksum (HASH), which must be the same on
// every platform.

function qt_start()
{
    random_set_seed(1);
    global.qt = { passed: 0, failed: 0, lines: [], part: "", index: -1, done: false, hash: "", waiting: undefined, since: 0, before: 0, bad: 0, time: 0, db: 0, files: [], got: [] };
    global.qt.parts = [
        ["general", qt_general], ["values", qt_values], ["names", qt_names], ["queries", qt_queries], ["writing", qt_writing], ["blobs", qt_blobs], ["errors", qt_errors],
        ["transactions", qt_transactions], ["statements", qt_statements], ["included files", qt_included], ["files", qt_files], ["backups", qt_backups], ["options", qt_options],
        ["key-value table", qt_kv], ["versions", qt_migrate], ["json", qt_json], ["search", qt_search], ["r-tree", qt_rtree], ["dates", qt_dates], ["large", qt_large],
        ["jobs", qt_jobs], ["jobs and changes", qt_jobs_order], ["cancel", qt_cancel], ["jobs while closing", qt_jobs_close], ["job with a transaction", qt_jobs_transaction],
        ["backup job", qt_jobs_backup], ["flush", qt_flush], ["speed", qt_speed], ["shutdown", qt_shutdown]];
}

/// Call every frame until global.qt.done. A part may give back a function: it is called every frame until it returns true
function qt_step()
{
    var _t = global.qt;
    if (_t.done) return;
    if (_t.waiting != undefined)
    {
        var _f = _t.waiting, _over = false;
        try { _over = _f(); } catch (_e) { qt_ok(false, $"stopped: {_e.longMessage}"); _over = true; }
        if (!_over && current_time - _t.since > 60000) { qt_ok(false, "nothing came for a minute"); _over = true; }
        if (!_over) return;
        _t.waiting = undefined;
        qt_part_end();
        return;
    }
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        qt_clean();
        qt_log($"HASH {_t.hash}");
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.since = current_time;
    _t.got = [];
    var _f = _t.parts[_t.index][1];
    try { _t.waiting = _f(); } catch (_e) { qt_ok(false, $"stopped: {_e.longMessage}"); _t.waiting = undefined; }
    if (_t.waiting == undefined) qt_part_end();
}

function qt_part_end()
{
    var _t = global.qt;
    qt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms, {string_copy(_t.hash, 1, 8)}");
}

function qt_log(_line) { array_push(global.qt.lines, _line); show_debug_message("SQ: " + _line); }

function qt_ok(_good, _what)
{
    if (_good) { global.qt.passed++; return true; }
    global.qt.failed++;
    qt_log($"  FAILED {global.qt.part}: {_what}   [{sqlite_last_error_code()} {sqlite_last_error()}]");
    return false;
}

/// A text that is different for every other value, also for the last bit of a number. int64 below 2^53 count as numbers: GameMaker makes them of enums and
/// large literals on some platforms.
///
/// Careful with [first(), second()] in these tests: GameMaker runs the calls in an array (or of arguments) from right to left, but not on HTML5
function qt_text(_v)
{
    static _b = buffer_create(16, buffer_fixed, 1);
    if (is_string(_v)) return "s" + _v;
    if (is_undefined(_v)) return "null";
    if (is_int64(_v) || is_numeric(_v))
    {
        if (is_int64(_v) && abs(real(_v)) < 9007199254740992) _v = real(_v);
        buffer_poke(_b, 0, is_int64(_v) ? buffer_u64 : buffer_f64, _v);
        return (is_int64(_v) ? "i" : "n") + string_format(real(buffer_peek(_b, 4, buffer_u32)), 1, 0) + "." + string_format(real(buffer_peek(_b, 0, buffer_u32)), 1, 0);
    }
    if (is_array(_v)) { var _s = "["; for (var _i = 0; _i < array_length(_v); _i++) _s += qt_text(_v[_i]) + ","; return _s + "]"; }
    if (is_instanceof(_v, SqliteBlob)) return "b" + string(_v.size) + (_v.size > 0 ? buffer_md5(_v.buffer, _v.offset, _v.size) : "");
    var _names = __sqlite_names(_v), _values = __sqlite_values(_v, _names), _s = "{";
    for (var _i = 0; _i < array_length(_names); _i++) _s += _names[_i] + ":" + qt_text(_values[_i]) + ",";
    return _s + "}";
}

/// value must be exactly this, with the same type
function qt_is(_value, _expected, _what)
{
    var _a = qt_text(_value), _b = qt_text(_expected);
    // json_stringify writes 1 as 1.0, but not on HTML5, and an emoji has other bytes in buffers and in md5_string_utf8 there
    global.qt.hash = md5_string_utf8(global.qt.hash + string_replace_all(string_replace_all(_a, ".0", ""), "😀", "(emoji)"));
    return qt_ok(_a == _b, $"{_what}: got |{string_copy(_a, 1, 300)}|, expected |{string_copy(_b, 1, 300)}|");
}

/// The call before this must have failed with this SqliteError
function qt_code(_expected, _what) { return qt_ok(sqlite_last_error_code() == _expected && (_expected == SqliteError.Ok) == (sqlite_last_error() == ""), $"{_what}: expected the code {_expected}"); }

/// A name for a file of the test, new each time
function qt_file(_name)
{
    _name = "gmsqlite_autotest_" + _name;
    if (sqlite_file_exists(_name)) sqlite_file_delete(_name);
    array_push(global.qt.files, _name);
    return _name;
}

function qt_clean()
{
    sqlite_shutdown();
    for (var _i = 0; _i < array_length(global.qt.files); _i++) if (sqlite_file_exists(global.qt.files[_i])) sqlite_file_delete(global.qt.files[_i]);
}

// ---------------------------------------------------------------------------------------------------------------------

function qt_general()
{
    qt_is(sqlite_get_version(), "GMSQLite 1.0.0 (SQLite 3.55.0)", "version");
    qt_ok(sqlite_is_ready(), "ready");
    var _state = sqlite_get_storage().state;
    qt_ok(os_browser == browser_not_a_browser ? _state == SqliteStorage.Files : (_state == SqliteStorage.Browser || _state == SqliteStorage.MemoryOnly), $"storage {_state}");
    qt_log($"storage {_state}, GMJobs {sqlite_get_info().gmjobs}");
    var _db = sqlite_open_memory();
    qt_ok(_db > 0 && sqlite_is_open(_db) && sqlite_get_path(_db) == ":memory:", "in memory");
    qt_is(sqlite_query_value(_db, "SELECT sqlite_version()"), "3.55.0", "SQLite");
    qt_is(sqlite_get_info().databases, 1, "one database");
    qt_is(sqlite_close(_db), 0, "close");
    qt_ok(!sqlite_is_open(_db) && sqlite_close(_db) == SqliteError.InvalidHandle, "closed");
    qt_code(SqliteError.InvalidHandle, "closing twice");
    qt_is(sqlite_error_name(SqliteError.Constraint), "Constraint", "name of an error");
    qt_is(sqlite_quote_name("a \"b\""), "\"a \"\"b\"\"\"", "quote");
    var _ready = { n: 0 };
    global.qt.got = _ready;
    sqlite_on_ready(method(_ready, function() { n++; }));
    return function() { if (global.qt.got.n == 0) return false; qt_is(global.qt.got.n, 1, "sqlite_on_ready"); return true; };
}

function qt_values()
{
    var _name = qt_file("values.db"), _db = sqlite_open(_name);
    qt_ok(_db > 0, "open");
    qt_is(sqlite_exec(_db, "CREATE TABLE v(n INTEGER PRIMARY KEY, x)"), 0, "create");
    var _big = int64("9007199254740993"), _min = int64("-9223372036854775808"), _max = int64("9223372036854775807"), _long = string_repeat("lorem ipsum ☃ ", 8000);
    var _in = [undefined, 0, 1, -1, 123456789012, 9007199254740992, -9007199254740992, _big, int64("-9007199254740993"), _max, _min, 0.1, -0.5, 1 / 3, real("5e-324"), real("1.7976931348623157e308"), infinity, -infinity,
        "", "a", "ñandú ☃ 😀 'quote' \"two\" \\ ?1 :x ; -- no comment\n\t", _long];
    var _a = 1, _b = 1; // not irandom: it gives other numbers on HTML5
    for (var _i = 0; _i < 100; _i++)
    {
        _a = (_b * 16807) % 2147483647;
        _b = (_a * 16807) % 2147483647;
        array_push(_in, (_a - _b) / (1 + _b) * 0.001);
        array_push(_in, (int64(_a) << 32) | int64(_b));
    }
    for (var _i = 0; _i < array_length(_in); _i++) qt_ok(sqlite_exec(_db, "INSERT INTO v(x) VALUES(?)", [_in[_i]]) == 1, $"insert {_i}");
    for (var _round = 0; _round < 2; _round++)
    {
        var _out = sqlite_query_column(_db, "SELECT x FROM v ORDER BY n");
        qt_is(array_length(_out), array_length(_in), "how many");
        for (var _i = 0; _i < array_length(_in); _i++)
        {
            var _want = _in[_i];
            if (_i <= 6 && _i > 0) _want = real(_want); // up to 2^53 they come as numbers; GML itself makes an int64 of such a large one
            qt_is(_out[_i], _want, $"value {_i}");
        }
        var _types = sqlite_query_column(_db, "SELECT typeof(x) FROM v ORDER BY n LIMIT 22");
        qt_is(_types, ["null", "integer", "integer", "integer", "integer", "integer", "integer", "integer", "integer", "integer", "integer", "real", "real", "real", "real", "real", "real", "real", "text", "text", "text", "text"], "types");
        sqlite_close(_db);
        _db = sqlite_open(_name, SqliteOpen.Existing); // once more from the file
    }
    // kinds that change on the way
    qt_is(sqlite_query_row(_db, "SELECT ? AS a, ? AS b, ? AS c, ? AS d, ? AS e, typeof(?) AS f", [true, int64(5), [1, "x"], { q: 1 }, NaN, new SqliteReal(5)]),
        { a: 1, b: 5, c: json_stringify([1, "x"]), d: json_stringify({ q: 1 }), e: undefined, f: "real" }, "other types");
    qt_is(sqlite_query_value(_db, "SELECT typeof(?)", 2.5), "real", "a single value");
    var _bits = buffer_create(8, buffer_fixed, 1);
    buffer_poke(_bits, 4, buffer_u32, $80000000);
    var _minus_zero = buffer_peek(_bits, 0, buffer_f64); // neither -0.0 nor real("-0.0") keeps the sign on all platforms
    buffer_delete(_bits);
    qt_is(sqlite_query_value(_db, "SELECT ?", _minus_zero), _minus_zero, "minus zero");
    // the bytes in the file are UTF-8 on all platforms, also above 65535, where HTML5's own strings have two characters
    qt_is(sqlite_query_value(_db, "SELECT hex(?)", ["a☃😀"]), "61E29883F09F9880", "UTF-8 of a value");
    qt_is(sqlite_query_value(_db, "SELECT hex('a☃😀')"), "61E29883F09F9880", "UTF-8 in SQL");
    qt_is(sqlite_query_value(_db, "SELECT hex(?)", [["😀"]]), "5B22F09F9880225D", "UTF-8 in JSON");
    qt_is(sqlite_query_value(_db, "SELECT length(?)", ["a☃😀"]), 3, "letters");
    var _many = string_repeat("😀", 3000);
    qt_is(sqlite_query_row(_db, "SELECT length(a) AS n, hex(substr(a, 2999)) AS h, b FROM (SELECT ? AS a, ? AS b)", [_many, 7]), { n: 3000, h: "F09F9880F09F9880", b: 7 }, "many emoji, then a number");
    qt_is(sqlite_query_row(_db, "SELECT length('" + _many + "') AS n, ? AS b", [7]), { n: 3000, b: 7 }, "many emoji in SQL");
    qt_ok(sqlite_query_value(_db, "SELECT ?", [_many]) == _many, "many emoji and back");
    qt_ok(sqlite_query_value(_db, "SELECT char(97, 9731, 128512)") == "a☃😀", "an emoji from SQL");
    qt_ok(sqlite_query_row(_db, "SELECT char(128512) AS a, 5 AS b").a == "😀", "an emoji in a row");
    qt_ok(sqlite_query_table(_db, "SELECT 1 AS \"😀\"").columns[0] == "😀", "an emoji in a name");
    qt_is(sqlite_query_value(_db, "SELECT 7 / 2"), 3, "integers are divided as integers");
    qt_is(sqlite_query_value(_db, "SELECT ? = '9007199254740993'", [_big]), 0, "an integer is not a text");
    qt_is(sqlite_query_value(_db, "SELECT CAST(? AS TEXT)", [_big]), "9007199254740993", "exact inside SQL too");
    qt_is(sqlite_query_value(_db, "SELECT CAST(? AS TEXT)", [_min]), "-9223372036854775808", "the smallest one");
    qt_is(sqlite_query_value(_db, "SELECT length(?)", [_long]), string_length(_long), "length of a long text");
    sqlite_close(_db);
}

/// Names of columns that GameMaker uses itself
function qt_names()
{
    var _db = sqlite_open_memory();
    var _names = ["id", "x", "y", "layer", "depth", "speed", "name", "object_index", "direction", "health", "score", "lives", "room", "solid", "persistent", "alarm", "length", "hp", "type", "value", "count(*)", "my col", "power", "choose", "global", "self", "key", "owner", "Ñandú"];
    var _sql = "", _row = {}, _values = [];
    for (var _i = 0; _i < array_length(_names); _i++) _sql += (_i > 0 ? "," : "") + sqlite_quote_name(_names[_i]);
    sqlite_exec(_db, "CREATE TABLE t(" + _sql + ")");
    for (var _i = 0; _i < array_length(_names); _i++) array_push(_values, _i + 10);
    qt_is(sqlite_exec(_db, "INSERT INTO t VALUES(" + string_repeat("?,", array_length(_names) - 1) + "?)", _values), 1, "insert");
    _row = sqlite_query_row(_db, "SELECT * FROM t");
    for (var _i = 0; _i < array_length(_names); _i++) qt_is(_row[$ _names[_i]], _i + 10, $"[$ \"{_names[_i]}\"]");
    qt_is([_row.id, _row.x, _row.y, _row.layer, _row.depth, _row.speed, _row.name, _row.health, _row.score, _row.room, _row.type, _row.value, _row.hp], [10, 11, 12, 13, 14, 15, 16, 19, 20, 22, 28, 29, 27], "with a dot");
    qt_is(sqlite_insert(_db, "t", _row), 2, "and back as a row");
    qt_is(sqlite_query_table(_db, "SELECT * FROM t WHERE rowid = 2").rows[0], _values, "the same");
    // `visible` is special in browsers: only the dot works there
    sqlite_exec(_db, "CREATE TABLE s(id INTEGER PRIMARY KEY, visible, speed)");
    qt_is(sqlite_insert(_db, "s", { id: 7, visible: 1, speed: 2.5 }), 7, "insert a struct");
    _row = sqlite_query_row(_db, "SELECT * FROM s");
    qt_is([_row.id, _row.visible, _row.speed], [7, 1, 2.5], "id, visible, speed");
    qt_is(sqlite_insert(_db, "s", { id: 8, visible: _row.visible, speed: 1 }), 8, "insert again");
    qt_is(sqlite_query_table(_db, "SELECT * FROM s").rows, [[7, 1, 2.5], [8, 1, 1]], "both rows");
    sqlite_close(_db);
}

function qt_queries()
{
    var _db = sqlite_open(":memory:");
    qt_is(sqlite_exec(_db, "CREATE TABLE items(id INTEGER PRIMARY KEY, name TEXT, price); INSERT INTO items(name, price) VALUES('rope', 5), ('lamp', 12.5), ('map', NULL);"), 3, "several statements");
    qt_is(sqlite_query(_db, "SELECT * FROM items ORDER BY id"), [{ id: 1, name: "rope", price: 5 }, { id: 2, name: "lamp", price: 12.5 }, { id: 3, name: "map", price: undefined }], "rows");
    qt_is(sqlite_query(_db, "SELECT name FROM items WHERE price > ? AND price < ?", [4, 10]), [{ name: "rope" }], "by position");
    qt_is(sqlite_query(_db, "SELECT name FROM items WHERE price > :low AND price < $high AND :low = @low", { low: 10, high: 20, more: "not used" }), [{ name: "lamp" }], "by name");
    qt_is(sqlite_query(_db, "SELECT name FROM items WHERE name = ?", "rope' OR 1=1 --"), [], "a text stays a text");
    qt_is(sqlite_query(_db, "SELECT ?2 AS a, ?1 AS b", [1, 2]), [{ a: 2, b: 1 }], "numbered");
    qt_is(sqlite_query_row(_db, "SELECT name FROM items WHERE id = 9"), undefined, "no row");
    qt_code(SqliteError.Ok, "no row is no error");
    qt_is(sqlite_query_row(_db, "SELECT name FROM items ORDER BY name"), { name: "lamp" }, "the first row");
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM items"), 3, "a value");
    qt_is(sqlite_query_value(_db, "SELECT name FROM items WHERE id = ?", [9], "nothing"), "nothing", "a default");
    qt_is(sqlite_query_value(_db, "SELECT price FROM items WHERE id = 3", undefined, "nothing"), undefined, "NULL is not a default");
    qt_is(sqlite_query_column(_db, "SELECT name FROM items ORDER BY id"), ["rope", "lamp", "map"], "a column");
    qt_is(sqlite_query_table(_db, "SELECT 1 AS a, 2 AS a"), { columns: ["a", "a"], rows: [[1, 2]] }, "a table");
    qt_is(sqlite_query_table(_db, "SELECT id, name FROM items WHERE 0"), { columns: ["id", "name"], rows: [] }, "a table without rows");
    qt_is(sqlite_query(_db, "DELETE FROM items WHERE id = 3 RETURNING name"), [{ name: "map" }], "RETURNING");
    qt_is(sqlite_query(_db, "UPDATE items SET price = 1 WHERE id = 99"), [], "SQL without rows");
    qt_is(sqlite_query_value(_db, "SELECT group_concat(name, '-' ORDER BY name) FROM items"), "lamp-rope", "an ordered aggregate");
    qt_is(sqlite_query(_db, "SELECT name, rank() OVER (ORDER BY price DESC) AS place FROM items ORDER BY place"), [{ name: "lamp", place: 1 }, { name: "rope", place: 2 }], "a window function");
    qt_is(sqlite_query_value(_db, "SELECT round(sqrt(2), 6) + pow(2, 3) + floor(1.5)"), 10.414214, "mathematics");
    sqlite_close(_db);
}

function qt_writing()
{
    var _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, name TEXT UNIQUE, n)");
    qt_is(sqlite_insert(_db, "t", { name: "a", n: 1 }), 1, "insert");
    qt_is(sqlite_insert(_db, "t", { name: "b", n: 2 }), 2, "insert");
    qt_is(sqlite_last_insert_id(_db), 2, "last id");
    qt_is(sqlite_insert(_db, "t", { name: "a", n: 3 }), SqliteError.Constraint, "not twice");
    qt_is(sqlite_insert(_db, "t", {}), 3, "an empty struct");
    qt_is(sqlite_insert(_db, "t", { nope: 1 }), SqliteError.Error, "no such column");
    qt_is(sqlite_insert_many(_db, "t", [{ name: "c", n: 3 }, { name: "d" }, { name: "e", n: [1, 2], other: 1 }]), 3, "many");
    qt_is(sqlite_query_column(_db, "SELECT n FROM t WHERE id > 3"), [3, undefined, json_stringify([1, 2])], "what is missing is NULL");
    qt_is(sqlite_insert_many(_db, "t", []), 0, "none");
    qt_is(sqlite_upsert(_db, "t", { name: "a", n: 10 }, "name"), 1, "upsert, there");
    qt_is(sqlite_upsert(_db, "t", { name: "z", n: 26 }, "name"), 1, "upsert, new");
    qt_is(sqlite_upsert(_db, "t", { name: "z" }, ["name"]), 0, "upsert with nothing to change");
    qt_is(sqlite_query_table(_db, "SELECT name, n FROM t WHERE name IN ('a', 'z')").rows, [["a", 10], ["z", 26]], "after upsert");
    qt_is(sqlite_update(_db, "t", { n: 5, name: "bb" }, "name = ?", ["b"]), 1, "update");
    qt_is(sqlite_update(_db, "t", { n: 0 }, "id < ?", 3), 2, "update, one value");
    qt_is(sqlite_update(_db, "t", { n: 0 }, " "), SqliteError.InvalidArgument, "update without where");
    qt_is(sqlite_update(_db, "t", { n: 1 }, "true"), sqlite_query_value(_db, "SELECT count(*) FROM t"), "update everything");
    qt_is(sqlite_exec(_db, "DELETE FROM t WHERE name = :name", { name: "bb" }), 1, "delete");
    qt_is(sqlite_changes(_db), 1, "changes");
    qt_is(sqlite_exec_many(_db, "INSERT INTO t(name) VALUES(?)", ["p", "q", "r"]), 3, "many, single values");
    qt_is(sqlite_exec_many(_db, "INSERT INTO t(name) VALUES(?)", [["s"], ["p"]]), SqliteError.Constraint, "many, one is wrong");
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM t WHERE name = 's'"), 0, "then none is there");
    qt_is(sqlite_exec_many(_db, "INSERT INTO t(name) VALUES(?)", 5), SqliteError.InvalidArgument, "no array");
    qt_is(sqlite_insert(_db, "t", { name: function() {} }), SqliteError.InvalidArgument, "a function is no value");
    sqlite_exec(_db, "CREATE TABLE \"my \"\"table\"(\"a b\")");
    qt_is(sqlite_insert(_db, "my \"table", sqlite_query_row(_db, "SELECT 4 AS \"a b\"")), 1, "strange names");
    sqlite_close(_db);
}

function qt_blobs()
{
    var _db = sqlite_open(qt_file("blobs.db")), _b = buffer_create(300000, buffer_fixed, 1), _small = buffer_create(16, buffer_grow, 1);
    for (var _i = 0; _i < 300000; _i += 4) buffer_poke(_b, _i, buffer_u32, (_i * 2654435) & $7fffffff);
    for (var _i = 0; _i < 8; _i++) buffer_write(_small, buffer_u8, _i * 37);
    sqlite_exec(_db, "CREATE TABLE f(id INTEGER PRIMARY KEY, data)");
    qt_is(sqlite_insert(_db, "f", { data: new SqliteBlob(_b) }), 1, "a large one");
    qt_is(sqlite_insert(_db, "f", { data: new SqliteBlob(_small, 2, 4) }), 2, "a part");
    qt_is(sqlite_exec(_db, "INSERT INTO f(data) VALUES(?), (?)", [new SqliteBlob(_small, 0, 0), new SqliteBlob(_small, 0, 8)]), 2, "two at once, one is empty");
    var _rows = sqlite_query(_db, "SELECT * FROM f ORDER BY id");
    qt_is(_rows[0].data, new SqliteBlob(_b, 0, 300000), "comes back");
    qt_is(buffer_md5(_rows[0].data.buffer, 0, 300000), buffer_md5(_b, 0, 300000), "all bytes");
    qt_is([_rows[1].data.size, buffer_peek(_rows[1].data.buffer, 0, buffer_u8), buffer_peek(_rows[1].data.buffer, 3, buffer_u8)], [4, 74, 185], "the part");
    qt_is([_rows[2].data.size, _rows[3].data.size], [0, 8], "sizes");
    qt_is(sqlite_query_column(_db, "SELECT typeof(data) || length(data) FROM f ORDER BY id"), ["blob300000", "blob4", "blob0", "blob8"], "types");
    var _keep = _rows[0].data.buffer;
    sqlite_blobs_free(_rows);
    qt_ok(!buffer_exists(_keep) && _rows[0].data.buffer == -1, "freed");
    qt_is(sqlite_get_info().results, 0, "nothing left behind");
    qt_is(sqlite_insert(_db, "f", { data: new SqliteBlob(_small, 10, 100) }), SqliteError.InvalidArgument, "outside of the buffer");
    qt_is(sqlite_insert(_db, "f", { data: new SqliteBlob(99999) }), SqliteError.InvalidArgument, "no buffer");
    // parts
    qt_is(sqlite_exec(_db, "INSERT INTO f(id, data) VALUES(10, zeroblob(1000))"), 1, "room");
    qt_is(sqlite_blob_size(_db, "f", "data", 10), 1000, "size");
    qt_is(sqlite_blob_write(_db, "f", "data", 10, 990, 8, _small, 0), 8, "write a part");
    var _part = buffer_create(32, buffer_fixed, 1);
    qt_is(sqlite_blob_read(_db, "f", "data", 10, 988, -1, _part, 4), 12, "read the end");
    qt_is([buffer_peek(_part, 5, buffer_u8), buffer_peek(_part, 7, buffer_u8), buffer_peek(_part, 13, buffer_u8), buffer_peek(_part, 14, buffer_u8)], [0, 37, 259 & 255, 0], "its bytes");
    qt_ok(sqlite_blob_write(_db, "f", "data", 10, 995, 8, _small, 0) < 0 && sqlite_blob_read(_db, "f", "data", 10, 0, -1, _part, 0) == SqliteError.BufferTooSmall && sqlite_blob_size(_db, "f", "data", 77) < 0, "what is impossible");
    buffer_delete(_part); buffer_delete(_b); buffer_delete(_small);
    sqlite_close(_db);
}

function qt_errors()
{
    var _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE TABLE t(a UNIQUE, b NOT NULL CHECK(b > 0))");
    qt_is(sqlite_query(_db, "SELECT *\nFROM t\nWHERE ñ = 1 AND zz = 2"), undefined, "no such column");
    var _e = sqlite_error_info();
    qt_is([_e.code, _e.name, _e.line, _e.column, _e.position, _e.message, _e.sql], [-1, "Error", 3, 7, 23, "no such column: ñ (line 3, column 7)", "SELECT *\nFROM t\nWHERE ñ = 1 AND zz = 2"], "with line and column");
    qt_is(sqlite_exec(_db, "SELECT 1;\nSELEC 2"), SqliteError.Error, "in a script");
    qt_is([sqlite_last_error_line(), sqlite_last_error_column(), sqlite_last_error_position()], [2, 1, 11], "its place");
    qt_is(sqlite_insert(_db, "t", { a: 1, b: 1 }), 1, "fine");
    qt_code(SqliteError.Ok, "and the error is gone");
    qt_is(sqlite_insert(_db, "t", { a: 1, b: 1 }), SqliteError.Constraint, "unique");
    qt_is([sqlite_last_error_extended(), sqlite_last_error()], [2067, "UNIQUE constraint failed: t.a"], "which one");
    qt_is(sqlite_insert(_db, "t", { a: 2 }), SqliteError.Constraint, "not null");
    qt_is(sqlite_last_error_extended(), 1299, "which one");
    qt_is(sqlite_insert(_db, "t", { a: 2, b: 0 }), SqliteError.Constraint, "check");
    qt_is(sqlite_query(_db, "SELECT ?, ?", [1]), undefined, "a value is missing");
    qt_code(SqliteError.MissingValue, "a value is missing");
    qt_is(sqlite_query(_db, "SELECT :a, :bc", { a: 1 }), undefined, "a name is missing");
    qt_is(sqlite_last_error(), "there is no value for :bc", "it says which");
    qt_is(sqlite_query(_db, "SELECT ?", { a: 1 }), undefined, "a struct for a ?");
    qt_is(sqlite_query(_db, "SELECT 1; SELECT 2"), undefined, "two statements");
    qt_code(SqliteError.InvalidArgument, "two statements");
    qt_is(sqlite_query(_db, ""), undefined, "nothing");
    qt_is(sqlite_query(_db, "SELECT \"text\""), undefined, "double quotes are for names");
    qt_is(sqlite_query(0, "SELECT 1"), undefined, "no database");
    qt_code(SqliteError.InvalidHandle, "no database");
    qt_is(sqlite_query(_db + 1000, "SELECT 1"), undefined, "a wrong one");
    qt_is(sqlite_exec(-1, "SELECT 1"), SqliteError.InvalidHandle, "a negative one");
    if (os_browser == browser_not_a_browser) // browsers show a dialog, which no try can catch
    {
        // A wrong argument stops the game. If the game catches that, the next calls must not get the buffer of the one that failed
        var _b = buffer_create(64, buffer_fixed, 1), _caught = false;
        buffer_fill(_b, 0, buffer_u8, 1, 64);
        try { sqlite_open_buffer(_b, "x", 64); } catch (_e) { _caught = true; }
        buffer_delete(_b);
        qt_ok(_caught, "a wrong argument");
    }
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM t"), 1, "still works");
    sqlite_close(_db);
}

function qt_transactions()
{
    var _db = sqlite_open(qt_file("tx.db"));
    sqlite_exec(_db, "CREATE TABLE t(a)");
    qt_is(sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 1 }); sqlite_insert(_db, "t", { a: 2 }); }), true, "kept");
    qt_is(sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 3 }); return false; }), false, "taken back");
    qt_is(sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 3 }); return sqlite_insert(_db, "nope", { a: 3 }) > 0; }), false, "an error inside");
    qt_is(sqlite_last_error(), "no such table: nope", "the error is still there");
    var _caught = "";
    try { sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 3 }); throw "stop"; }); } catch (_e) { _caught = _e; }
    qt_is([_caught, sqlite_transaction_depth(_db)], ["stop", 0], "an exception goes on");
    qt_is(sqlite_query_column(_db, "SELECT a FROM t"), [1, 2], "what is left");
    qt_is(sqlite_transaction(_db, function(_db)
    {
        sqlite_insert(_db, "t", { a: 3 });
        sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 4 }); return false; });
        sqlite_transaction(_db, function(_db) { sqlite_insert(_db, "t", { a: 5 }); });
        qt_is(sqlite_transaction_depth(_db), 1, "depth");
    }), true, "nested");
    qt_is(sqlite_query_column(_db, "SELECT a FROM t"), [1, 2, 3, 5], "only the inner one is gone");
    var _r1 = sqlite_begin(_db), _r2 = sqlite_begin(_db), _r3 = sqlite_transaction_depth(_db), _r4 = sqlite_exec(_db, "DELETE FROM t"), _r5 = sqlite_rollback(_db), _r6 = sqlite_commit(_db), _r7 = sqlite_commit(_db);
    qt_is([_r1, _r2, _r3, _r4, _r5, _r6, _r7], [0, 0, 2, 4, 0, 0, SqliteError.Misuse], "by hand");
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM t"), 4, "all there");
    sqlite_begin(_db);
    sqlite_exec(_db, "DELETE FROM t");
    sqlite_close(_db);
    _db = sqlite_open(global.qt.files[array_length(global.qt.files) - 1]);
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM t"), 4, "closing takes an open one back");
    sqlite_close(_db);
}

function qt_statements()
{
    var _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, name, data)");
    var _s = sqlite_prepare(_db, "INSERT INTO t(name, data) VALUES(:name, ?2)"), _b = buffer_create(8, buffer_fixed, 1);
    buffer_poke(_b, 0, buffer_u64, int64("1234567890123456789"));
    qt_is([sqlite_bind_count(_s), sqlite_bind_index(_s, "name"), sqlite_bind_index(_s, ":name"), sqlite_bind_index(_s, "no")], [2, 1, 1, 0], "parameters");
    var _values = [1, 2.5, "text", int64("-9223372036854775807"), undefined, new SqliteBlob(_b), new SqliteReal(3), [1], true], _want = [1, 2.5, "text", int64("-9223372036854775807"), undefined, undefined, 3, json_stringify([1]), 1];
    for (var _i = 0; _i < array_length(_values); _i++)
    {
        qt_is(sqlite_bind(_s, 2, _values[_i]), 0, "bind");
        qt_is(sqlite_bind(_s, "name", $"n{_i}"), 0, "bind by name");
        qt_is(sqlite_step(_s), 0, "insert");
    }
    qt_is(sqlite_bind(_s, "no", 1), SqliteError.InvalidArgument, "no such name");
    qt_is(sqlite_bind(_s, 3, 1), SqliteError.OutOfRange, "no such number");
    qt_is(sqlite_finalize(_s), 0, "finalize");
    _s = sqlite_prepare(_db, "SELECT name, data FROM t ORDER BY id");
    qt_is([sqlite_column_count(_s), sqlite_column_name(_s, 1), sqlite_column_name(_s, 5)], [2, "data", ""], "columns");
    var _n = 0;
    while (sqlite_step(_s) == 1)
    {
        qt_is(sqlite_column_text(_s, 0), $"n{_n}", "name");
        var _v = sqlite_get(_s, "data");
        if (_n == 5)
        {
            qt_is([sqlite_column_type(_s, 1), sqlite_column_size(_s, 1), _v.size, buffer_peek(_v.buffer, 0, buffer_u64)], [SqliteType.Blob, 8, 8, int64("1234567890123456789")], "a blob");
            sqlite_blobs_free(_v);
        }
        else qt_is(_v, _want[_n], $"value {_n}");
        if (_n == 3) qt_is([sqlite_column_int64(_s, 1), sqlite_get_row(_s).name], [int64("-9223372036854775807"), "n3"], "int64");
        _n++;
    }
    qt_is(_n, array_length(_values), "how many rows");
    qt_is(sqlite_column_text(_s, 0), "", "no row any more");
    qt_code(SqliteError.Misuse, "no row any more");
    var _r1 = sqlite_step(_s), _r2 = sqlite_reset(_s), _r3 = sqlite_step(_s), _r4 = sqlite_column_text(_s, 0);
    qt_is([_r1, _r2, _r3, _r4], [1, 0, 1, "n0"], "again");
    qt_is(sqlite_prepare(_db, "SELECT FROM"), 0, "wrong SQL");
    qt_is(sqlite_get_info().statements, 1, "one is open");
    sqlite_close(_db);
    qt_is([sqlite_step(_s), sqlite_get_info().statements], [SqliteError.InvalidHandle, 0], "closed with its database");
    buffer_delete(_b);
}

function qt_included()
{
    var _name = "gmsqlite/Items.db", _db = sqlite_open(_name, SqliteOpen.Included);
    if (!qt_ok(_db > 0, "open an included file")) return;
    qt_is(sqlite_query(_db, "SELECT count(*) AS n, sum(price) AS price FROM items"), [{ n: 238, price: 26090 }], "what is in it");
    qt_is(sqlite_check(_db), "ok", "check");
    qt_is(sqlite_exec(_db, "DELETE FROM items"), SqliteError.ReadOnly, "it can't be changed");
    qt_is(sqlite_query_value(_db, "SELECT name FROM items WHERE kind = 'food' ORDER BY price DESC, id LIMIT 1"), sqlite_query_value(_db, "SELECT name FROM items WHERE kind = 'food' AND price = (SELECT max(price) FROM items WHERE kind = 'food') ORDER BY id"), "the index agrees");
    sqlite_close(_db);
    if (sqlite_file_exists(_name)) sqlite_file_delete(_name);
    _db = sqlite_open(_name, SqliteOpen.ReadOnly);
    qt_is(sqlite_query_value(_db, "PRAGMA user_version"), 3, "read-only finds it too");
    sqlite_close(_db);
    qt_ok(!sqlite_file_exists(_name), "it isn't in the save area yet");
    _db = sqlite_open(_name);
    qt_is(sqlite_exec(_db, "DELETE FROM items WHERE kind <> 'food'"), 208, "a copy that can be changed");
    sqlite_close(_db);
    qt_ok(sqlite_file_exists(_name), "now it is in the save area");
    _db = sqlite_open(_name);
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM items"), 30, "the save area comes first");
    sqlite_close(_db);
    _db = sqlite_open(_name, SqliteOpen.Included);
    qt_ok(_db > 0, "the included one opens beside the changed one");
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM items"), 238, "the included one is as it was");
    sqlite_close(_db);
    sqlite_file_delete(_name);
    // through GameMaker, as on Android and HTML5
    var _b = buffer_load(_name);
    if (!qt_ok(_b >= 0, "buffer_load")) return;
    _db = sqlite_open_buffer(_b, 0, -1);
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM items"), 238, "from a buffer");
    sqlite_close(_db);
    _db = __sqlite_open_included("x.db", SqliteOpen.Included, _b, buffer_get_size(_b));
    qt_is([sqlite_query_value(_db, "SELECT count(*) FROM items"), sqlite_exec(_db, "DELETE FROM items")], [238, SqliteError.ReadOnly], "read-only from a buffer");
    sqlite_close(_db);
    buffer_delete(_b);
    qt_is(sqlite_open("gmsqlite_autotest_nothing.db", SqliteOpen.Existing), 0, "nothing there");
    qt_code(SqliteError.NotFound, "nothing there");
    qt_is(sqlite_open("gmsqlite_autotest_nothing.db", SqliteOpen.ReadOnly), 0, "nothing there, read-only");
    qt_code(SqliteError.NotFound, "nothing there, read-only");
}

function qt_files()
{
    var _name = qt_file("folder/ñ ☃.db"), _db = sqlite_open(_name);
    qt_ok(_db > 0 && string_pos("ñ ☃.db", sqlite_get_path(_db)) > 0, "a folder and strange letters");
    sqlite_exec(_db, "CREATE TABLE t(a); INSERT INTO t VALUES(1)");
    qt_is(sqlite_file_delete(_name), SqliteError.Busy, "it is open");
    var _second = sqlite_open(_name);
    qt_is(sqlite_query_value(_second, "SELECT a FROM t"), 1, "open twice");
    sqlite_set_option(_db, SqliteOption.BusyTimeout, 20);
    var _r1 = sqlite_begin(_second), _r2 = sqlite_exec(_second, "INSERT INTO t VALUES(2)"), _r3 = sqlite_begin(_db);
    qt_is([_r1, _r2, _r3], [0, 1, SqliteError.Busy], "the other one is writing");
    _r1 = sqlite_commit(_second);
    qt_is([_r1, sqlite_query_value(_db, "SELECT count(*) FROM t")], [0, 2], "afterwards both see it");
    sqlite_close(_second);
    sqlite_close(_db);
    if (os_browser == browser_not_a_browser)
    {
        qt_ok(file_exists(_name), "GameMaker sees the file");
        _db = sqlite_open(game_save_id + _name, SqliteOpen.Existing);
        qt_ok(_db > 0, "by its whole path");
        sqlite_close(_db);
        var _f = file_text_open_write("gmsqlite_autotest_text.db");
        file_text_write_string(_f, string_repeat("this is not a database ", 100));
        file_text_close(_f);
        qt_ok(sqlite_open("gmsqlite_autotest_text.db") == 0, "a text file");
        qt_code(SqliteError.NotADatabase, "a text file");
        file_delete("gmsqlite_autotest_text.db");
    }
    qt_is(sqlite_file_delete(_name), 0, "delete");
    qt_is(sqlite_file_exists(_name), false, "deleted");
    qt_is(sqlite_file_delete(_name), SqliteError.NotFound, "deleted");
    qt_is(sqlite_open(""), 0, "no name");
    // bytes
    _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE TABLE t(a); INSERT INTO t VALUES('in a buffer')");
    var _b = sqlite_to_buffer(_db), _c = sqlite_open_buffer(_b, 0, -1);
    qt_ok(buffer_get_size(_b) >= 4096, "size");
    _r1 = sqlite_query_value(_c, "SELECT a FROM t");
    _r2 = sqlite_exec(_c, "DELETE FROM t");
    qt_is([_r1, _r2, sqlite_query_value(_db, "SELECT count(*) FROM t")], ["in a buffer", 1, 1], "a copy through a buffer");
    buffer_fill(_b, 0, buffer_u8, 1, buffer_get_size(_b));
    qt_is(sqlite_open_buffer(_b, 0, -1), 0, "other bytes");
    buffer_delete(_b);
    qt_is(sqlite_to_buffer(0), -1, "no database");
    sqlite_shutdown();
}

function qt_backups()
{
    var _db = sqlite_open(qt_file("main.db")), _copy = qt_file("copy.db");
    sqlite_exec(_db, "CREATE TABLE t(a); INSERT INTO t VALUES('old')");
    qt_is(sqlite_backup(_db, _copy), 0, "backup");
    sqlite_exec(_db, "UPDATE t SET a = 'new'; CREATE TABLE more(b)");
    var _c = sqlite_open(_copy, SqliteOpen.ReadOnly);
    qt_is(sqlite_query_value(_c, "SELECT a FROM t"), "old", "the copy");
    qt_is(sqlite_backup(_db, _copy), SqliteError.Busy, "it is open");
    sqlite_close(_c);
    qt_is(sqlite_restore(_db, _copy), 0, "restore");
    qt_is([sqlite_query_value(_db, "SELECT a FROM t"), sqlite_query_value(_db, "SELECT count(*) FROM sqlite_schema")], ["old", 1], "as before");
    qt_is([sqlite_exec(_db, "INSERT INTO t VALUES('more')"), sqlite_check(_db)], [1, "ok"], "and it goes on");
    qt_is(sqlite_restore(_db, "gmsqlite_autotest_nothing.db"), SqliteError.NotFound, "no such file");
    sqlite_begin(_db);
    qt_is([sqlite_backup(_db, _copy), sqlite_restore(_db, _copy)], [SqliteError.Busy, SqliteError.Busy], "not in a transaction");
    sqlite_rollback(_db);
    var _m = sqlite_open_memory();
    var _r1 = sqlite_restore(_m, _copy), _r2 = sqlite_query_value(_m, "SELECT a FROM t"), _r3 = sqlite_backup(_m, _copy);
    qt_is([_r1, _r2, _r3], [0, "old", 0], "into memory and back");
    sqlite_shutdown();
}

function qt_options()
{
    var _db = sqlite_open(qt_file("options.db")), _web = os_browser != browser_not_a_browser;
    qt_ok(sqlite_get_option(_db, SqliteOption.Journal) == (_web ? SqliteJournal.Memory : SqliteJournal.Wal), "journal");
    qt_is([sqlite_get_option(_db, SqliteOption.Safety), sqlite_get_option(_db, SqliteOption.BusyTimeout), sqlite_get_option(_db, SqliteOption.TimeLimit), sqlite_get_option(_db, SqliteOption.ForeignKeys), sqlite_get_option(_db, SqliteOption.Integers), sqlite_get_option(_db, SqliteOption.CacheSize)], [1, 2000, 0, 1, 0, 2000], "defaults");
    sqlite_exec(_db, "CREATE TABLE p(id INTEGER PRIMARY KEY); CREATE TABLE c(p REFERENCES p(id) ON DELETE CASCADE)");
    qt_is(sqlite_insert(_db, "c", { p: 1 }), SqliteError.Constraint, "foreign key");
    sqlite_exec(_db, "INSERT INTO p VALUES(1); INSERT INTO c VALUES(1)");
    var _r1 = sqlite_exec(_db, "DELETE FROM p");
    qt_is([_r1, sqlite_query_value(_db, "SELECT count(*) FROM c")], [1, 0], "cascade");
    _r1 = sqlite_set_option(_db, SqliteOption.ForeignKeys, 0);
    qt_is([_r1, sqlite_insert(_db, "c", { p: 1 }) > 0], [0, true], "turned off");
    sqlite_set_option(_db, SqliteOption.Integers, SqliteIntegers.Int64);
    var _five = sqlite_query_value(_db, "SELECT 5");
    qt_ok(is_int64(_five) && _five == 5, "always int64");
    sqlite_set_option(_db, SqliteOption.Integers, SqliteIntegers.Number);
    for (var _i = 0; _i < 3; _i++)
    {
        qt_is(sqlite_set_option(_db, SqliteOption.Journal, _i), 0, $"journal {_i}");
        if (!_web) qt_ok(sqlite_get_option(_db, SqliteOption.Journal) == _i, $"journal is {_i}");
        qt_is(sqlite_set_option(_db, SqliteOption.Safety, _i), 0, $"safety {_i}");
        qt_is(sqlite_insert(_db, "p", {}) > 0, true, "works");
    }
    qt_is(sqlite_set_option(_db, SqliteOption.TimeLimit, 50), 0, "time limit");
    var _t = current_time;
    qt_is(sqlite_query(_db, "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) SELECT count(*) FROM n"), undefined, "for ever");
    qt_code(SqliteError.TimeLimit, "for ever");
    qt_ok(current_time - _t < 5000, "stopped in time");
    qt_is([sqlite_set_option(_db, 99, 0), sqlite_set_option(_db, SqliteOption.Safety, 7), sqlite_get_option(_db, 99)], [SqliteError.InvalidArgument, SqliteError.InvalidArgument, SqliteError.InvalidArgument], "wrong ones");
    sqlite_close(_db);
}

function qt_kv()
{
    var _db = sqlite_open(qt_file("kv.db"));
    qt_is([sqlite_kv_get(_db, "a", "none"), sqlite_kv_exists(_db, "a"), sqlite_kv_keys(_db), sqlite_kv_delete(_db, "a")], ["none", false, [], false], "nothing yet");
    qt_code(SqliteError.Ok, "which is no error");
    var _big = int64("9007199254740993"), _player = { hp: 10, id: 4, speed: 2.5, layer: "front", bag: [{ id: 1, depth: 2 }, "rope"], far: undefined };
    var _values = [5, -0.5, "text", "", _big, int64(5), undefined, [1, [2, "x"]], _player, {}];
    for (var _i = 0; _i < array_length(_values); _i++) qt_is(sqlite_kv_set(_db, $"k{_i}", _values[_i]), true, "set");
    for (var _i = 0; _i < array_length(_values); _i++) qt_is(sqlite_kv_get(_db, $"k{_i}", "missing"), _values[_i], $"get {_i}");
    sqlite_kv_set(_db, "yes", true);
    qt_ok(is_bool(sqlite_kv_get(_db, "yes")) && sqlite_kv_get(_db, "yes"), "a bool stays one");
    qt_ok(is_int64(sqlite_kv_get(_db, "k5")), "and an int64");
    var _back = sqlite_kv_get(_db, "k8");
    qt_is([_back.hp, _back.id, _back.speed, _back.layer, _back.bag[0].depth], [10, 4, 2.5, "front", 2], "fields with a dot");
    var _r1 = sqlite_kv_set(_db, "k0", 6);
    qt_is([_r1, sqlite_kv_get(_db, "k0"), sqlite_kv_exists(_db, "k0")], [true, 6, true], "again");
    _r1 = sqlite_kv_delete(_db, "k0");
    var _r2 = sqlite_kv_get(_db, "k0"), _r3 = sqlite_kv_delete(_db, "k0");
    qt_is([_r1, _r2, _r3], [true, undefined, false], "delete");
    qt_is(sqlite_kv_set_many(_db, { gold: 100, id: 3, name: "Ada" }), true, "many");
    qt_is([sqlite_kv_get(_db, "gold"), sqlite_kv_get(_db, "id"), sqlite_kv_get(_db, "name")], [100, 3, "Ada"], "many are there");
    qt_is(sqlite_kv_set_many(_db, { gold: 1, bad: function() {} }), false, "one can't be stored");
    qt_is(sqlite_kv_get(_db, "gold"), 100, "then none is");
    qt_is(sqlite_kv_keys(_db, "k"), ["k1", "k2", "k3", "k4", "k5", "k6", "k7", "k8", "k9"], "keys");
    qt_is(sqlite_kv_keys(_db, "%"), [], "no wildcards");
    qt_is(sqlite_kv_set(0, "a", 1), false, "no database");
    qt_code(SqliteError.InvalidHandle, "no database");
    sqlite_close(_db);
}

function qt_migrate()
{
    var _db = sqlite_open(qt_file("versions.db"));
    var _steps = ["CREATE TABLE hero(name, level); INSERT INTO hero VALUES('Ada', 3)"];
    qt_is(sqlite_migrate(_db, _steps), 1, "the first version");
    qt_is(sqlite_migrate(_db, _steps), 1, "nothing to do");
    array_push(_steps, "ALTER TABLE hero ADD COLUMN gold DEFAULT 10", function(_db) { return sqlite_exec(_db, "UPDATE hero SET gold = level * 100") == 1; });
    qt_is(sqlite_migrate(_db, _steps), 3, "two more");
    qt_is(sqlite_query(_db, "SELECT * FROM hero"), [{ name: "Ada", level: 3, gold: 300 }], "the old save has the new column");
    array_push(_steps, "DELETE FROM hero; SELECT nonsense");
    qt_is(sqlite_migrate(_db, _steps), SqliteError.Error, "a wrong step");
    qt_ok(string_pos("nonsense", sqlite_last_error()) > 0, "says why");
    qt_is([sqlite_query_value(_db, "PRAGMA user_version"), sqlite_query_value(_db, "SELECT count(*) FROM hero")], [3, 1], "and changes nothing");
    _steps[3] = function(_db) { return false; };
    qt_is(sqlite_migrate(_db, _steps), SqliteError.Aborted, "a step that returns false");
    array_resize(_steps, 2);
    qt_is(sqlite_migrate(_db, _steps), SqliteError.NewerVersion, "an older game");
    sqlite_close(_db);
}

function qt_json()
{
    var _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, doc)");
    sqlite_insert_many(_db, "t", [{ doc: { name: "Ada", bag: ["rope", "lamp"], at: { x: 1, depth: 5 } } }, { doc: { name: "Bob", bag: ["map"], at: { x: 7, depth: 6 } } }]);
    qt_is(sqlite_query_column(_db, "SELECT doc ->> '$.name' FROM t WHERE doc ->> '$.at.x' > 5"), ["Bob"], "a field");
    qt_is(sqlite_query(_db, "SELECT t.id, j.value FROM t, json_each(t.doc, '$.bag') AS j ORDER BY t.id, j.key"), [{ id: 1, value: "rope" }, { id: 1, value: "lamp" }, { id: 2, value: "map" }], "an array as rows");
    qt_is(sqlite_exec(_db, "UPDATE t SET doc = json_set(doc, '$.at.x', 2) WHERE id = 1"), 1, "change one field");
    var _doc = sqlite_json_parse(sqlite_query_value(_db, "SELECT doc FROM t WHERE id = 1"));
    qt_is([_doc.name, _doc.at.x, _doc.at.depth, _doc.bag], ["Ada", 2, 5, ["rope", "lamp"]], "as a struct again");
    qt_is(sqlite_query_value(_db, "SELECT json_group_array(json_object('id', id, 'n', json_array_length(doc, '$.bag')) ORDER BY id) FROM t"), "[{\"id\":1,\"n\":2},{\"id\":2,\"n\":1}]", "rows as JSON");
    qt_is(sqlite_json_parse("{no"), undefined, "no JSON");
    qt_code(SqliteError.Mismatch, "no JSON");
    sqlite_close(_db);
}

function qt_search()
{
    var _db = sqlite_open("gmsqlite/Items.db", SqliteOpen.Included);
    var _sql = "SELECT items.name FROM search JOIN items ON items.id = search.rowid WHERE search MATCH ? ORDER BY bm25(search, 10, 1), items.id";
    qt_is(sqlite_query_column(_db, _sql, [sqlite_fts_query("frost sw")]), ["Frost sword"], "two words, the last one unfinished");
    qt_is(sqlite_query_column(_db, "SELECT items.name FROM search JOIN items ON items.id = search.rowid WHERE search MATCH ? ORDER BY items.id", [sqlite_fts_query("jalapeno")]), ["Jalapeño bread", "Jalapeño cheese", "Jalapeño apple", "Jalapeño stew", "Jalapeño fish"], "without accents");
    qt_ok(array_length(sqlite_query_column(_db, _sql, [sqlite_fts_query("blacksmith")])) > 10, "in the description");
    qt_is(sqlite_query_value(_db, "SELECT highlight(search, 0, '[', ']') FROM search WHERE search MATCH 'name:lantern AND name:brass'"), "[Brass] [lantern]", "highlight");
    qt_is([sqlite_fts_query("a \"b\" NOT*"), sqlite_fts_query("one", false), sqlite_fts_query("  \" ")], ["\"a\" \"b\" \"NOT*\"*", "\"one\"", ""], "what players type");
    qt_is(sqlite_query(_db, _sql, ["\"open"]), undefined, "wrong search text");
    sqlite_close(_db);
    _db = sqlite_open_memory();
    sqlite_exec(_db, "CREATE VIRTUAL TABLE f USING fts5(text, tokenize = 'trigram'); INSERT INTO f VALUES('Flamethrower'), ('Snowblower')");
    qt_is(sqlite_query_column(_db, "SELECT text FROM f WHERE text LIKE '%rower%'"), ["Flamethrower"], "trigrams");
    sqlite_close(_db);
}

function qt_rtree()
{
    var _db = sqlite_open_memory(), _sets = [], _count = 0;
    sqlite_exec(_db, "CREATE VIRTUAL TABLE places USING rtree(id, x0, x1, y0, y1, +name)");
    for (var _i = 0; _i < 2000; _i++)
    {
        var _x = (_i * 7919) % 4001, _y = (_i * 104729) % 3001;
        array_push(_sets, [_i + 1, _x, _x + 10, _y, _y + 10, $"place {_i}"]);
        if (_x <= 1500 && _x + 10 >= 1000 && _y <= 900 && _y + 10 >= 500) _count++;
    }
    qt_is(sqlite_exec_many(_db, "INSERT INTO places VALUES(?, ?, ?, ?, ?, ?)", _sets), 2000, "insert");
    qt_is(sqlite_query_value(_db, "SELECT count(*) FROM places WHERE x0 <= 1500 AND x1 >= 1000 AND y0 <= 900 AND y1 >= 500"), _count, "what is in a rectangle");
    qt_is(sqlite_query_value(_db, "SELECT name FROM places WHERE id = 5"), "place 4", "a column that is no number");
    sqlite_close(_db);
}

function qt_dates()
{
    var _db = sqlite_open_memory();
    qt_is(sqlite_query_value(_db, "SELECT datetime(86400 * 365, 'unixepoch')"), "1971-01-01 00:00:00", "a date");
    var _now = sqlite_query_value(_db, "SELECT unixepoch()"), _here = sqlite_query_value(_db, "SELECT strftime('%H:%M', 'now', 'localtime')"), _utc = date_get_timezone();
    date_set_timezone(timezone_utc);
    var _want = (date_current_datetime() - 25569) * 86400;
    qt_ok(abs(_now - _want) < 5, $"now: {_now} {_want}");
    date_set_timezone(timezone_local);
    var _minutes = current_hour * 60 + current_minute, _got = real(string_copy(_here, 1, 2)) * 60 + real(string_copy(_here, 4, 2));
    qt_ok((_minutes - _got + 1440) % 1440 <= 1, $"the player's clock: {_here} {current_hour}:{current_minute}");
    date_set_timezone(_utc);
    sqlite_close(_db);
}

function qt_large()
{
    var _db = sqlite_open(qt_file("large.db")), _sets = [], _n = 5000;
    sqlite_exec(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, a, b, c)");
    for (var _i = 0; _i < _n; _i++) array_push(_sets, [_i + 1, _i * 0.5, $"row number {_i}", _i % 7 == 0 ? undefined : int64(_i) * int64("1000000000000001")]);
    qt_is(sqlite_exec_many(_db, "INSERT INTO t VALUES(?, ?, ?, ?)", _sets), _n, "insert");
    var _rows = sqlite_query(_db, "SELECT * FROM t ORDER BY id"), _good = array_length(_rows) == _n;
    for (var _i = 0; _i < _n && _good; _i++)
    {
        var _r = _rows[_i];
        _good = _r.id == _i + 1 && _r.a == _i * 0.5 && _r.b == _sets[_i][2] && (_i % 7 == 0 ? is_undefined(_r.c) : qt_text(_r.c) == qt_text(_i <= 9 ? real(_sets[_i][3]) : _sets[_i][3]));
    }
    qt_ok(_good, "all rows are the same");
    qt_is(sqlite_query_table(_db, "SELECT count(c), sum(a), min(c) FROM t").rows[0], [4285, 6248750, real("1000000000000001")], "sums");
    sqlite_close(_db);
}

// --- jobs ------------------------------------------------------------------------------------------------------------

/// Collects what callbacks get
function qt_catch(_rows, _info) { array_push(global.qt.got, { rows: _rows, info: _info }); }
function qt_catch_info(_info) { array_push(global.qt.got, { rows: undefined, info: _info }); }

function qt_jobs()
{
    var _db = sqlite_open(qt_file("jobs.db")), _b = buffer_create(4, buffer_fixed, 1);
    buffer_poke(_b, 0, buffer_u32, 305419896);
    global.qt.db = _db;
    var _ids = [];
    array_push(_ids, sqlite_exec_async(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, v); INSERT INTO t(v) VALUES('first')", undefined, qt_catch_info));
    array_push(_ids, sqlite_exec_async(_db, "INSERT INTO t(v) VALUES(?)", [new SqliteBlob(_b)], qt_catch_info));
    array_push(_ids, sqlite_exec_many_async(_db, "INSERT INTO t(v) VALUES(?)", [1, 2.5, int64("9007199254740993"), undefined], qt_catch_info));
    array_push(_ids, sqlite_query_async(_db, "SELECT * FROM t ORDER BY id", [], qt_catch));
    array_push(_ids, sqlite_query_async(_db, "SELECT v FROM t WHERE id = :id", { id: 1 }, qt_catch));
    array_push(_ids, sqlite_query_async(_db, "SELECT\n nope FROM t", undefined, qt_catch));
    array_push(_ids, sqlite_exec_async(_db, "INSERT INTO t(v) VALUES(7)", undefined)); // without a callback
    global.qt.ids = _ids;
    qt_is(sqlite_jobs(_db) > 0, true, "they wait");
    buffer_delete(_b);
    // these two can't start, and their callbacks come all the same
    qt_is(sqlite_query_async(0, "SELECT 1", [], qt_catch), 0, "no database");
    qt_is(sqlite_query_async(_db, "SELECT ?", [function() {}], qt_catch), 0, "no value");
    qt_is(array_length(global.qt.got), 0, "never at once");
    return function()
    {
        var _g = global.qt.got, _ids = global.qt.ids;
        if (array_length(_g) < 8 || sqlite_jobs(global.qt.db) > 0) return false;
        var _by = {}, _failed = [];
        for (var _i = 0; _i < array_length(_g); _i++) if (_g[_i].info.job == 0) array_push(_failed, _g[_i]); else _by[$ string(_g[_i].info.job)] = _g[_i];
        qt_is([array_length(_g), array_length(_failed)], [8, 2], "each one once");
        for (var _i = 0; _i < 2; _i++) qt_ok(is_undefined(_failed[_i].rows) && (_failed[_i].info.code == SqliteError.InvalidHandle || _failed[_i].info.code == SqliteError.InvalidArgument), "the two that couldn't start");
        qt_is([_by[$ string(_ids[0])].info.changes, _by[$ string(_ids[1])].info.last_id, _by[$ string(_ids[2])].info.changes], [1, 2, 4], "changes");
        var _rows = _by[$ string(_ids[3])].rows;
        if (!qt_ok(is_array(_rows) && array_length(_rows) == 6, "rows")) return true;
        qt_is([_rows[0].v, _rows[2].v, _rows[3].v, _rows[4].v, _rows[5].v], ["first", 1, 2.5, int64("9007199254740993"), undefined], "values");
        qt_is([_rows[1].v.size, buffer_peek(_rows[1].v.buffer, 0, buffer_u32)], [4, 305419896], "a blob");
        sqlite_blobs_free(_rows);
        qt_is(_by[$ string(_ids[4])].rows, [{ v: "first" }], "by name");
        var _bad = _by[$ string(_ids[5])];
        qt_is([_bad.rows, _bad.info.code, _bad.info.line, _bad.info.column, _bad.info.message], [undefined, SqliteError.Error, 2, 2, "no such column: nope (line 2, column 2)"], "an error");
        qt_is(sqlite_query_value(global.qt.db, "SELECT count(*) FROM t"), 7, "the one without a callback too");
        qt_is([sqlite_get_info().results, sqlite_cancel(_ids[0])], [0, SqliteError.InvalidHandle], "nothing left behind");
        sqlite_close(global.qt.db);
        return true;
    };
}

/// Jobs see what the game committed before them
function qt_jobs_order()
{
    var _db = sqlite_open_memory();
    global.qt.db = _db;
    sqlite_exec(_db, "CREATE TABLE t(a)");
    for (var _i = 0; _i < 10; _i++)
    {
        sqlite_exec(_db, "INSERT INTO t VALUES(1)");
        sqlite_query_async(_db, "SELECT count(*) AS n FROM t", [], qt_catch);
        sqlite_exec_async(_db, "INSERT INTO t VALUES(2)", [], qt_catch_info);
    }
    return function()
    {
        var _g = global.qt.got, _last = 0, _good = true;
        if (array_length(_g) < 20) return false;
        for (var _i = 0; _i < 20; _i += 2)
        {
            if (_g[_i].info.code != 0 || _g[_i + 1].info.code != 0) { _good = false; break; }
            var _n = _g[_i].rows[0].n;
            _good = _good && _n >= (_i div 2) * 2 + 1 && _n > _last;
            _last = _n;
        }
        qt_ok(_good, "each one sees at least what was there before it");
        qt_is(sqlite_query_value(global.qt.db, "SELECT count(*) FROM t"), 20, "all of them");
        sqlite_close(global.qt.db);
        return true;
    };
}

#macro QT_FOREVER "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) SELECT count(*) FROM n"

function qt_cancel()
{
    var _db = sqlite_open(qt_file("cancel.db"));
    global.qt.db = _db;
    sqlite_exec(_db, "CREATE TABLE t(a)");
    var _ids = [];
    array_push(_ids, sqlite_query_async(_db, QT_FOREVER, [], qt_catch));
    array_push(_ids, sqlite_query_async(_db, "SELECT 1 AS one", [], qt_catch));
    array_push(_ids, sqlite_exec_async(_db, "INSERT INTO t VALUES(1)", [], qt_catch_info));
    array_push(_ids, sqlite_query_async(_db, "SELECT 2 AS two", [], qt_catch));
    global.qt.ids = _ids;
    qt_is(sqlite_cancel(global.qt.ids[1]), 0, "one that waits");
    global.qt.frames = 0;
    global.qt.longest = 0;
    return function()
    {
        var _t = global.qt, _g = _t.got;
        _t.frames++;
        if (_t.frames < 20)
        {
            qt_ok(array_length(_g) <= 1, "it runs for ever");
            return false;
        }
        if (_t.frames == 20)
        {
            qt_is(sqlite_query_value(_t.db, "SELECT 5"), 5, "the game goes on meanwhile");
            qt_is(sqlite_cancel(_t.ids[0]), 0, "the one that runs");
        }
        if (array_length(_g) < 4) return false;
        qt_is([_g[0].info.job == _t.ids[1], _g[0].info.code, _g[1].info.job == _t.ids[0], _g[1].info.code, _g[2].info.code, _g[3].rows], [true, SqliteError.Cancelled, true, SqliteError.Cancelled, 0, [{ two: 2 }]], "the others go on");
        qt_is([sqlite_query_value(_t.db, "SELECT count(*) FROM t"), sqlite_cancel(_t.ids[0])], [1, SqliteError.InvalidHandle], "afterwards");
        sqlite_close(_t.db);
        return true;
    };
}

function qt_jobs_close()
{
    var _db = sqlite_open_memory();
    for (var _i = 0; _i < 3; _i++) sqlite_query_async(_db, QT_FOREVER, [], qt_catch);
    global.qt.frames = 0;
    global.qt.db = _db;
    return function()
    {
        var _t = global.qt;
        if (++_t.frames == 3) qt_is(sqlite_close(_t.db), 0, "close");
        if (_t.frames < 30) return false;
        qt_is(array_length(_t.got), 3, "every callback came");
        for (var _i = 0; _i < array_length(_t.got); _i++) qt_is(_t.got[_i].info.code, SqliteError.Cancelled, "cancelled");
        return true;
    };
}

/// A transaction that stays open for some frames: jobs neither see it nor get in its way
function qt_jobs_transaction()
{
    var _db = sqlite_open(qt_file("open.db"));
    global.qt.db = _db;
    global.qt.frames = 0;
    sqlite_exec(_db, "CREATE TABLE t(a); INSERT INTO t VALUES(1)");
    sqlite_begin(_db);
    sqlite_exec(_db, "INSERT INTO t VALUES(2)");
    sqlite_query_async(_db, "SELECT count(*) AS n FROM t", [], qt_catch);
    sqlite_exec_async(_db, "INSERT INTO t VALUES(3)", [], qt_catch_info);
    return function()
    {
        var _t = global.qt, _g = _t.got;
        if (++_t.frames < 15) return false;
        if (_t.frames == 15) { qt_ok(array_length(_g) <= 1, "writing waits"); qt_is(sqlite_rollback(_t.db), 0, "rollback"); }
        if (array_length(_g) < 2) return false;
        qt_is([_g[0].rows, _g[1].info.code, sqlite_query_column(_t.db, "SELECT a FROM t")], [[{ n: 1 }], 0, [1, 3]], "nothing of it was seen");
        sqlite_close(_t.db);
        return true;
    };
}

function qt_jobs_backup()
{
    var _db = sqlite_open(qt_file("source.db"));
    global.qt.db = _db;
    sqlite_exec(_db, "CREATE TABLE t(a); WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 20000) INSERT INTO t SELECT i FROM n");
    sqlite_backup_async(_db, qt_file("target.db"), qt_catch_info);
    qt_is(sqlite_backup_async(0, "x.db"), 0, "no database, no callback");
    return function()
    {
        if (array_length(global.qt.got) < 1) return false;
        qt_is(global.qt.got[0].info.code, 0, "code");
        var _copy = sqlite_open("gmsqlite_autotest_target.db", SqliteOpen.Existing);
        qt_is([sqlite_query_value(_copy, "SELECT sum(a) FROM t"), sqlite_check(_copy)], [200010000, "ok"], "the copy");
        sqlite_shutdown();
        return true;
    };
}

function qt_flush()
{
    var _db = sqlite_open(qt_file("flush.db"));
    global.qt.db = _db;
    sqlite_exec(_db, "CREATE TABLE t(a); INSERT INTO t VALUES(1)");
    qt_is(sqlite_flush(_db, function(_code) { array_push(global.qt.got, _code); }), 0, "flush");
    qt_is(sqlite_flush(_db, undefined), 0, "flush without a callback");
    sqlite_flush(sqlite_open_memory(), function(_code) { array_push(global.qt.got, _code); });
    sqlite_flush(0, function(_code) { array_push(global.qt.got, _code); });
    return function()
    {
        var _g = global.qt.got, _only = sqlite_get_storage().state == SqliteStorage.MemoryOnly;
        if (array_length(_g) < 3) return false;
        array_sort(_g, true);
        qt_ok(_g[0] == SqliteError.InvalidHandle && _g[1] == (_only ? SqliteError.Full : 0) && _g[2] == 0, $"codes {_g}");
        var _s = sqlite_get_storage();
        qt_ok(!_s.saving && _s.error == 0 && (os_browser == browser_not_a_browser || _s.bytes > 0), $"storage {_s}");
        sqlite_shutdown();
        return true;
    };
}

/// Nothing here may take much longer than it should
function qt_speed()
{
    var _db = sqlite_open_memory(), _t = get_timer();
    sqlite_exec(_db, "CREATE TABLE t(id INTEGER PRIMARY KEY, a)");
    sqlite_begin(_db);
    for (var _i = 0; _i < 1000; _i++) sqlite_exec(_db, "INSERT INTO t(a) VALUES(?)", [_i]);
    sqlite_commit(_db);
    var _insert = get_timer() - _t;
    _t = get_timer();
    for (var _i = 0; _i < 1000; _i++) sqlite_query_value(_db, "SELECT a FROM t WHERE id = ?", [_i + 1]);
    var _read = get_timer() - _t;
    qt_log($"1000 inserts {_insert / 1000} ms, 1000 reads {_read / 1000} ms");
    qt_ok(_insert < 3000000 && _read < 3000000, "fast enough");
    sqlite_close(_db);
}

function qt_shutdown()
{
    var _db = sqlite_open_memory(), _s = sqlite_prepare(_db, "SELECT 1");
    qt_is(sqlite_shutdown(), 0, "shutdown");
    var _i = sqlite_get_info();
    qt_is([_i.databases, _i.statements, _i.results, _i.jobs, sqlite_step(_s)], [0, 0, 0, 0, SqliteError.InvalidHandle], "nothing is left");
    _db = sqlite_open_memory();
    qt_is(sqlite_query_value(_db, "SELECT 1"), 1, "and it works again");
    sqlite_shutdown();
}

// --- a game that is killed while it writes: tools/*/ run it twice ------------------------------------------------------------

/// Writes for ever. Every commit moves gold between accounts (the sum stays 1000) and counts itself
function qt_kill_write()
{
    static _db = 0, _told = 0;
    if (_db == 0)
    {
        _db = sqlite_open("gmsqlite_autotest_kill.db");
        sqlite_exec(_db, "CREATE TABLE IF NOT EXISTS gold(id INTEGER PRIMARY KEY, n); CREATE TABLE IF NOT EXISTS state(id INTEGER PRIMARY KEY, n, text);"
            + "INSERT OR IGNORE INTO gold SELECT value, 100 FROM json_each('[1,2,3,4,5,6,7,8,9,10]'); INSERT OR IGNORE INTO state VALUES(1, 0, '')");
        show_debug_message("SQ: kill writes");
    }
    repeat (os_browser == browser_not_a_browser ? 20 : 2)
    {
        sqlite_begin(_db);
        var _n = irandom(50);
        sqlite_exec(_db, "UPDATE gold SET n = n - ? WHERE id = ?", [_n, 1 + irandom(9)]);
        sqlite_exec(_db, "UPDATE state SET n = n + 1, text = ?", [string_repeat("a", irandom(30000))]);
        sqlite_exec(_db, "UPDATE gold SET n = n + ? WHERE id = ?", [_n, 1 + irandom(9)]);
        var _count = sqlite_query_value(_db, "SELECT n FROM state");
        sqlite_commit(_db);
        // what the player was told
        if (os_browser == browser_not_a_browser)
        {
            var _f = file_text_open_append("gmsqlite_autotest_kill.txt");
            file_text_write_string(_f, string(_count) + "\n");
            file_text_close(_f);
        }
    }
    if (os_browser != browser_not_a_browser && current_time - _told > 200)
    {
        _told = current_time;
        sqlite_flush(_db, method({ count: sqlite_query_value(_db, "SELECT n FROM state") }, function(_code) { show_debug_message($"SQ: stored {count} {_code}"); }));
    }
}

/// The next start of the game
function qt_kill_check()
{
    var _told = 0, _db = sqlite_open("gmsqlite_autotest_kill.db", SqliteOpen.Existing);
    if (os_browser == browser_not_a_browser && file_exists("gmsqlite_autotest_kill.txt"))
    {
        var _f = file_text_open_read("gmsqlite_autotest_kill.txt");
        while (!file_text_eof(_f)) { var _line = file_text_readln(_f); if (string_digits(_line) != "") _told = max(_told, real(string_digits(_line))); }
        file_text_close(_f);
        file_delete("gmsqlite_autotest_kill.txt");
    }
    var _count = sqlite_query_value(_db, "SELECT n FROM state", undefined, -1), _sum = sqlite_query_value(_db, "SELECT sum(n) FROM gold"), _check = sqlite_check(_db);
    var _good = _db > 0 && _check == "ok" && _sum == 1000 && _count >= _told;
    show_debug_message($"SQ: kill check: told {_told}, has {_count}, gold {_sum}, file {_check} RESULT={_good ? "PASS" : "FAIL"}");
    return $"told {_told}, has {_count}, gold {_sum}, file {_check} RESULT={_good ? "PASS" : "FAIL"}";
}
