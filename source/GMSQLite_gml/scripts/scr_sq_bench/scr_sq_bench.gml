// The benchmark: what games do with ds_map, structs and JSON files, and the same with a database. 10,000 items; milliseconds that
// the game stands still, the median of several runs.

function SqliteBench() constructor
{
    rows = [];
    lines = [];
    done = false;
    task = 0;
    count = 10000;
    turn = 0;
    list = [];
    for (var _i = 0; _i < count; _i++) array_push(list, { id: _i + 1, name: $"item {(_i * 7919) % count}", kind: _i % 20, price: (_i * 37) % 1000 + 0.5, about: $"The thing number {_i} of the old {_i % 7 == 0 ? "dragon" : "farmer"}" });
    if (sqlite_file_exists("gmsqlite_autotest_bench.db")) sqlite_file_delete("gmsqlite_autotest_bench.db");
    db = sqlite_open("gmsqlite_autotest_bench.db");
    var _t = get_timer();
    sqlite_exec(db, "CREATE TABLE items(id INTEGER PRIMARY KEY, name TEXT, kind INTEGER, price REAL, about TEXT); CREATE INDEX items_kind ON items(kind, price); CREATE INDEX items_name ON items(name); CREATE VIRTUAL TABLE search USING fts5(about, content = 'items', content_rowid = 'id')");
    sqlite_insert_many(db, "items", list);
    sqlite_exec(db, "INSERT INTO search(search) VALUES('rebuild')");
    filled = get_timer() - _t;
    map = ds_map_create();
    for (var _i = 0; _i < count; _i++) map[? list[_i].id] = list[_i];

    static save_json = function()
    {
        var _text = json_stringify(list), _b = buffer_create(string_byte_length(_text) + 1, buffer_fixed, 1);
        buffer_write(_b, buffer_text, _text);
        buffer_save(_b, "gmsqlite_autotest_bench.json");
        buffer_delete(_b);
    };

    tasks = [
        { title: "save after one item changed (JSON: the whole file)", gml: function() { list[turn].price = turn; save_json(); },
            mine: function() { sqlite_exec(db, "UPDATE items SET price = ? WHERE id = ?", [turn, turn + 1]); } },
        { title: "save after 100 items changed", gml: function() { for (var _i = 0; _i < 100; _i++) list[_i].price = turn; save_json(); },
            mine: function() { var _sets = []; for (var _i = 0; _i < 100; _i++) array_push(_sets, [turn, _i + 1]); sqlite_exec_many(db, "UPDATE items SET price = ? WHERE id = ?", _sets); } },
        { title: "open the save and read one item", gml: function()
        {
            var _b = buffer_load("gmsqlite_autotest_bench.json"), _all = json_parse(buffer_read(_b, buffer_text));
            buffer_delete(_b);
            return _all[5000].name;
        }, mine: function()
        {
            var _other = sqlite_open("gmsqlite_autotest_bench.db", SqliteOpen.Existing), _name = sqlite_query_value(_other, "SELECT name FROM items WHERE id = 5001");
            sqlite_close(_other);
            return _name;
        } },
        { title: "all 10,000 items as structs", gml: function()
        {
            var _b = buffer_load("gmsqlite_autotest_bench.json"), _all = json_parse(buffer_read(_b, buffer_text));
            buffer_delete(_b);
            return _all;
        }, mine: function() { return sqlite_query(db, "SELECT * FROM items"); } },
        { title: "write all 10,000 items", gml: function() { save_json(); }, mine: function()
        {
            sqlite_transaction(db, function(_db)
            {
                sqlite_exec(_db, "DROP TABLE IF EXISTS copy; CREATE TABLE copy(id INTEGER PRIMARY KEY, name TEXT, kind INTEGER, price REAL, about TEXT)");
                sqlite_insert_many(_db, "copy", list);
            });
        } },
        { title: "1,000 items by id", gml: function() { var _s = 0; for (var _i = 1; _i <= 1000; _i++) _s += map[? _i * 10].price; return _s; },
            mine: function() { var _s = 0; for (var _i = 1; _i <= 1000; _i++) _s += sqlite_query_value(db, "SELECT price FROM items WHERE id = ?", [_i * 10]); return _s; } },
        { title: "the 20 cheapest of one kind", gml: function()
        {
            var _found = [];
            for (var _i = 0; _i < count; _i++) if (list[_i].kind == 7) array_push(_found, list[_i]);
            array_sort(_found, function(_a, _b) { return _a.price - _b.price; });
            array_resize(_found, 20);
            return _found;
        }, mine: function() { return sqlite_query(db, "SELECT * FROM items WHERE kind = ? ORDER BY price LIMIT 20", [7]); } },
        { title: "average price of each kind", gml: function()
        {
            var _sum = array_create(20, 0), _n = array_create(20, 0);
            for (var _i = 0; _i < count; _i++) { var _e = list[_i]; _sum[_e.kind] += _e.price; _n[_e.kind]++; }
            for (var _i = 0; _i < 20; _i++) _sum[_i] /= _n[_i];
            return _sum;
        }, mine: function() { return sqlite_query_column(db, "SELECT avg(price) FROM items GROUP BY kind"); } },
        { title: "search for two words, 20 results", gml: function()
        {
            var _found = [];
            for (var _i = 0; _i < count && array_length(_found) < 20; _i++)
            {
                var _text = string_lower(list[_i].about);
                if (string_pos("dragon", _text) > 0 && string_pos("99", _text) > 0) array_push(_found, list[_i]);
            }
            return _found;
        }, mine: function() { return sqlite_query(db, "SELECT items.* FROM search JOIN items ON items.id = search.rowid WHERE search MATCH ? LIMIT 20", ["dragon 99*"]); } },
    ];
    for (var _i = 0; _i < array_length(tasks); _i++) { tasks[_i].gml = method(self, tasks[_i].gml); tasks[_i].mine = method(self, tasks[_i].mine); }
    save_json();

    static bench_line = function(_text) { array_push(lines, _text); show_debug_message("SQ: BENCH " + _text); };

    /// One task per frame
    static step = function()
    {
        if (done) return;
        if (task < array_length(tasks))
        {
            var _t = tasks[task], _gml = bench_median_of(_t.gml, self), _mine = bench_median_of(_t.mine, self);
            array_push(rows, { title: _t.title, gml: _gml, mine: _mine });
            bench_line($"{_t.title}: GML {bench_number(_gml)} ms, GMSQLite {bench_number(_mine)} ms");
            task++;
            return;
        }
        var _b = sqlite_to_buffer(db), _j = buffer_load("gmsqlite_autotest_bench.json");
        bench_line($"filling the database with indexes and search: {bench_number(filled)} ms. Database {buffer_get_size(_b) div 1024} KB, JSON {buffer_get_size(_j) div 1024} KB");
        buffer_delete(_b);
        buffer_delete(_j);
        ds_map_destroy(map);
        sqlite_close(db);
        sqlite_file_delete("gmsqlite_autotest_bench.db");
        file_delete("gmsqlite_autotest_bench.json");
        done = true;
    };

    static draw = function()
    {
        demo_text(24, 92, "10,000 items: milliseconds that the game stands still", #9fb3c8);
        demo_text(640, 92, "GML, JSON", #9fb3c8);
        demo_text(780, 92, "GMSQLite", #9fb3c8);
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i], _y = 124 + _i * 34;
            demo_text(24, _y, _r.title);
            demo_text(640, _y, bench_number(_r.gml), #f2cc8f);
            var _short = os_browser != browser_not_a_browser && _r.mine < 200; // a browser's clock goes in steps of about 0.1 ms
            demo_text(780, _y, _short ? "below 0.2" : bench_number(_r.mine), #81b29a);
            if (_short && _r.gml > 200) { demo_text(920, _y, $"over {floor(_r.gml / 200)} times faster", #81b29a); continue; }
            demo_text(920, _y, _r.gml >= _r.mine ? $"{string_format(_r.gml / max(1, _r.mine), 1, 1)} times faster" : $"{string_format(_r.mine / max(1, _r.gml), 1, 1)} times slower", _r.gml >= _r.mine ? #81b29a : #e07a5f);
        }
        for (var _i = array_length(rows); _i < array_length(lines); _i++) demo_text(24, 140 + _i * 34, lines[_i], #c9d6e2);
        if (!done) demo_text(24, 680, "working...", #9fb3c8);
    };

    if (sqlite_get_storage().state == SqliteStorage.MemoryOnly)
    {
        bench_line("this browser stores nothing: there is no JSON file to compare with");
        sqlite_close(db);
        done = true;
    }
}

function bench_median_of(_f, _bench)
{
    var _times = [], _until = get_timer() + 400000;
    _f();
    repeat (25)
    {
        _bench.turn = (_bench.turn + 1) % 1000; // another value each time, or nothing would change
        var _a = get_timer();
        _f();
        array_push(_times, get_timer() - _a);
        if (get_timer() > _until && array_length(_times) >= 3) break;
    }
    array_sort(_times, true);
    return _times[array_length(_times) div 2];
}
function bench_number(_us) { return string_replace_all(string_format(_us / 1000, 1, _us < 1000 ? 3 : (_us < 100000 ? 2 : 0)), " ", ""); }
