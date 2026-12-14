// The demo: a shop with a search and a bag, a leaderboard and a map. Each page shows one way to use a database.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // tools/windows/sq_apk.ps1 -Autotest turns it on: Android has no environment variables
#macro DEMO_SAVE "gmsqlite_demo.db"

function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
}

function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_rectangle(_x, _y, _x + _w - 1, _y + _h - 1, false);
    draw_set_color(c_white);
}

function demo_over(_x, _y, _w, _h) { return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w - 1, _y + _h - 1); }

function demo_columns(_at, _names) { for (var _i = 0; _i < array_length(_at); _i++) demo_text(_at[_i], 98, _names[_i], #9fb3c8); }

/// A button; true when it is pressed. Call it in Step, demo_button_draw in Draw
function demo_button(_x, _y, _w, _h) { return mouse_check_button_pressed(mb_left) && demo_over(_x, _y, _w, _h); }
function demo_button_draw(_x, _y, _w, _h, _text)
{
    demo_box(_x, _y, _w, _h, demo_over(_x, _y, _w, _h) ? #3d85a6 : #2f6f8f);
    demo_text(_x + 12, _y + _h / 2 - 9, _text);
}

// ---------------------------------------------------------------------------------------------------------------------
// The save file. Each step of sqlite_migrate is what one release of the game added
// ---------------------------------------------------------------------------------------------------------------------

/// @returns {Real} the database, 0 if it can't be opened
function demo_open_save()
{
    var _db = sqlite_open(DEMO_SAVE);
    if (_db == 0) return 0;
    var _version = sqlite_migrate(_db, [
        // 1.0
        "CREATE TABLE bag(item INTEGER PRIMARY KEY, count INTEGER NOT NULL CHECK(count > 0)); CREATE TABLE scores(id INTEGER PRIMARY KEY, player TEXT NOT NULL, score INTEGER NOT NULL);",
        // 1.1: levels, and fast places
        "ALTER TABLE scores ADD COLUMN level INTEGER NOT NULL DEFAULT 1; CREATE INDEX scores_best ON scores(score DESC)",
        // 1.2: the first players
        function(_db)
        {
            var _names = ["Ada", "Bruno", "Chen", "Dora", "Emil", "Farah", "Goro", "Hana", "Ivan", "Jun"], _rows = [];
            for (var _i = 0; _i < 500; _i++) array_push(_rows, { player: _names[_i % 10], score: 100 + (_i * 7919) % 9001, level: 1 + _i % 30 });
            return sqlite_insert_many(_db, "scores", _rows) == 500;
        }]);
    if (_version < 0)
    {
        show_debug_message("SQ: " + sqlite_last_error());
        sqlite_close(_db);
        return 0;
    }
    return _db;
}

// ---------------------------------------------------------------------------------------------------------------------
// Items: full-text search in an included file, and a bag in the save file
// ---------------------------------------------------------------------------------------------------------------------

function DemoShop() constructor
{
    title = "Type to search, click an item to buy it, click it in the bag to sell it";
    save = demo_open_save();
    items = sqlite_open("gmsqlite/Items.db", SqliteOpen.Included); // read-only, and no copy of it in the save area
    gold = sqlite_kv_get(save, "gold", 1000);
    typed = "";
    found = [];
    bag = [];
    milliseconds = 0;
    message = "";
    keyboard_string = "";

    /// What the player typed is only ever a value, never a part of the SQL
    static search = function()
    {
        var _t = get_timer(), _words = sqlite_fts_query(typed);
        if (_words == "") found = sqlite_query(items, "SELECT id, name, kind, price, about FROM items ORDER BY kind, name LIMIT 14");
        else found = sqlite_query(items, "SELECT items.id, items.name, kind, price, items.about FROM search JOIN items ON items.id = search.rowid WHERE search MATCH ? ORDER BY bm25(search, 10, 1) LIMIT 14", [_words]);
        milliseconds = (get_timer() - _t) / 1000;
        found = found ?? [];
    };

    static load_bag = function()
    {
        bag = sqlite_query(save, "SELECT item, count FROM bag ORDER BY item LIMIT 14") ?? [];
        for (var _i = 0; _i < array_length(bag); _i++)
        {
            var _item = sqlite_query_row(items, "SELECT name, price FROM items WHERE id = ?", [bag[_i].item]);
            bag[_i].name = _item == undefined ? "?" : _item.name;
            bag[_i].price = _item == undefined ? 0 : _item.price;
        }
    };

    /// Gold and item change together, or not at all: a game that dies in between loses neither
    static buy = function(_item)
    {
        var _done = sqlite_transaction(save, method({ item: _item, gold: gold }, function(_db)
        {
            if (gold < item.price) return false;
            sqlite_kv_set(_db, "gold", gold - item.price);
            return sqlite_exec(_db, "INSERT INTO bag VALUES(?, 1) ON CONFLICT(item) DO UPDATE SET count = count + 1", [item.id]) == 1;
        }));
        message = _done ? $"bought: {_item.name}" : $"not enough gold for: {_item.name}";
        gold = sqlite_kv_get(save, "gold", 1000);
        load_bag();
        return _done;
    };

    static sell = function(_entry)
    {
        sqlite_transaction(save, method({ entry: _entry, gold: gold }, function(_db)
        {
            sqlite_kv_set(_db, "gold", gold + entry.price);
            if (entry.count > 1) return sqlite_exec(_db, "UPDATE bag SET count = count - 1 WHERE item = ?", [entry.item]) == 1;
            return sqlite_exec(_db, "DELETE FROM bag WHERE item = ?", [entry.item]) == 1;
        }));
        message = $"sold: {_entry.name}";
        gold = sqlite_kv_get(save, "gold", 1000);
        load_bag();
    };

    static step = function()
    {
        if (string_length(keyboard_string) > 30) keyboard_string = string_copy(keyboard_string, 1, 30);
        if (keyboard_string != typed) { typed = keyboard_string; search(); }
        for (var _i = 0; _i < array_length(found); _i++) if (demo_button(24, 150 + _i * 38, 760, 36)) { buy(found[_i]); break; }
        for (var _i = 0; _i < array_length(bag); _i++) if (demo_button(820, 150 + _i * 38, 436, 36)) { sell(bag[_i]); break; }
        if (os_type == os_android || os_type == os_ios) if (demo_button(24, 92, 760, 40)) keyboard_virtual_show(kbv_type_default, kbv_returnkey_default, kbv_autocapitalize_none, false);
    };

    static draw = function()
    {
        demo_box(24, 92, 760, 40, #101820);
        demo_text(36, 103, "Search: " + typed + (current_time % 1000 < 500 ? "|" : ""), c_white, 1.2);
        demo_text(600, 103, $"{array_length(found)} found, {string_format(milliseconds, 1, 2)} ms", #9fb3c8);
        for (var _i = 0; _i < array_length(found); _i++)
        {
            var _f = found[_i], _y = 150 + _i * 38;
            demo_box(24, _y, 760, 36, demo_over(24, _y, 760, 36) ? #2f4858 : #22303c);
            demo_text(36, _y + 9, _f.name);
            demo_text(230, _y + 9, _f.about, #9fb3c8);
            demo_text(720, _y + 9, $"{_f.price} g", #f2cc8f);
        }
        demo_text(820, 103, $"Bag     {gold} gold", #f2cc8f, 1.2);
        for (var _i = 0; _i < array_length(bag); _i++)
        {
            var _b = bag[_i], _y = 150 + _i * 38;
            demo_box(820, _y, 436, 36, demo_over(820, _y, 436, 36) ? #2f4858 : #22303c);
            demo_text(832, _y + 9, $"{_b.count} x {_b.name}");
            demo_text(1190, _y + 9, $"{_b.price} g", #f2cc8f);
        }
        demo_text(24, 692, message, #81b29a);
    };

    static clean = function()
    {
        sqlite_close(items);
        sqlite_close(save);
    };

    search();
    load_bag();
}

// ---------------------------------------------------------------------------------------------------------------------
// A leaderboard: places with a window function, queries that don't hold up the game
// ---------------------------------------------------------------------------------------------------------------------

function DemoScores() constructor
{
    title = "Add scores; the places are counted by the database, off the main thread";
    save = demo_open_save();
    rows = [];
    players = [];
    total = 0;
    own = undefined;
    waiting = 0;
    milliseconds = 0;
    message = "";

    static refresh = function()
    {
        waiting += 2;
        sqlite_query_async(save, "SELECT id, player, score, level, rank() OVER (ORDER BY score DESC) AS place FROM scores ORDER BY place, id LIMIT 15", [], function(_rows, _info)
        {
            waiting--;
            if (_rows != undefined) { rows = _rows; milliseconds = _info.milliseconds; } else message = _info.message;
        });
        sqlite_query_async(save, "SELECT player, count(*) AS games, max(score) AS best, round(avg(score), 1) AS average FROM scores GROUP BY player ORDER BY best DESC LIMIT 15", [], function(_rows, _info)
        {
            waiting--;
            if (_rows != undefined) players = _rows; else message = _info.message;
        });
        total = sqlite_query_value(save, "SELECT count(*) FROM scores");
    };

    static add = function(_score)
    {
        var _id = sqlite_insert(save, "scores", { player: "You", score: _score, level: 1 + irandom(29) });
        own = _id;
        var _place = sqlite_query_value(save, "SELECT 1 + count(*) FROM scores WHERE score > ?", [_score]);
        message = $"You: {_score} points, place {_place} of {total + 1}";
        refresh();
    };

    static step = function()
    {
        if (demo_button(24, 640, 200, 40)) add(irandom_range(100, 9999));
        if (demo_button(240, 640, 260, 40))
        {
            var _sets = [];
            repeat (10000) array_push(_sets, [choose("Ada", "Bruno", "Chen", "Dora", "Emil"), irandom_range(100, 9000), 1 + irandom(29)]);
            message = "adding 10,000...";
            sqlite_exec_many_async(save, "INSERT INTO scores(player, score, level) VALUES(?, ?, ?)", _sets, function(_info) { message = _info.code == 0 ? $"10,000 scores added in {string_format(_info.milliseconds, 1, 0)} ms" : _info.message; if (save != 0) refresh(); });
        }
        if (demo_button(516, 640, 200, 40)) { sqlite_exec(save, "DELETE FROM scores WHERE id > 500"); message = "only the first 500 are left"; refresh(); }
    };

    static draw = function()
    {
        demo_columns([36, 110, 280, 380], ["Place", "Player", "Points", "Level"]);
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i], _y = 122 + _i * 33, _c = _r.id == own ? #f2cc8f : c_white;
            demo_box(24, _y, 560, 31, #22303c);
            demo_text(36, _y + 7, _r.place, _c);
            demo_text(110, _y + 7, _r.player, _c);
            demo_text(280, _y + 7, _r.score, _c);
            demo_text(380, _y + 7, _r.level, _c);
        }
        demo_columns([652, 800, 900, 1010], ["Player", "Best", "Average", "Games"]);
        for (var _i = 0; _i < array_length(players); _i++)
        {
            var _p = players[_i], _y = 122 + _i * 33;
            demo_box(640, _y, 616, 31, #22303c);
            demo_text(652, _y + 7, _p.player);
            demo_text(800, _y + 7, _p.best);
            demo_text(900, _y + 7, string_format(_p.average, 1, 1));
            demo_text(1010, _y + 7, _p.games);
        }
        demo_button_draw(24, 640, 200, 40, "Play a round");
        demo_button_draw(240, 640, 260, 40, "Add 10,000 scores");
        demo_button_draw(516, 640, 200, 40, "Start again");
        demo_text(740, 651, $"{total} scores, {string_format(milliseconds, 1, 2)} ms{waiting > 0 ? ", counting..." : ""}", #9fb3c8);
        demo_text(24, 692, message, #81b29a);
    };

    static clean = function()
    {
        sqlite_close(save);
        save = 0;
    };

    refresh();
}

// ---------------------------------------------------------------------------------------------------------------------
// A map: an R-Tree finds what is in the view among 50,000 things
// ---------------------------------------------------------------------------------------------------------------------

function DemoMap() constructor
{
    title = "Drag the map, or use the arrow keys. Only what is in view is read, in every frame";
    db = sqlite_open_memory();
    view_x = 9000;
    view_y = 9000;
    grab = undefined;
    things = [];
    milliseconds = 0;
    sqlite_exec(db, "CREATE VIRTUAL TABLE things USING rtree(id, x0, x1, y0, y1, +color INTEGER)");
    // made by SQL itself: one statement
    sqlite_exec(db, "WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM n WHERE i < 49999), p(i, x, y, s) AS (SELECT i, (i * 7919) % 20011, (i * 104729) % 19997, 20 + i % 60 FROM n) INSERT INTO things SELECT i, x, x + s, y, y + s, i % 5 FROM p");

    static step = function()
    {
        view_x += (keyboard_check(vk_right) - keyboard_check(vk_left)) * 12;
        view_y += (keyboard_check(vk_down) - keyboard_check(vk_up)) * 12;
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (mouse_check_button_pressed(mb_left) && _my > 88) grab = { x: _mx + view_x, y: _my + view_y };
        if (!mouse_check_button(mb_left)) grab = undefined;
        if (grab != undefined) { view_x = grab.x - _mx; view_y = grab.y - _my; }
        view_x = clamp(view_x, 0, 18700);
        view_y = clamp(view_y, 0, 18700);
        var _t = get_timer(), _table = sqlite_query_table(db, "SELECT x0, y0, x1, y1, color FROM things WHERE x0 <= ? AND x1 >= ? AND y0 <= ? AND y1 >= ?", [view_x + DEMO_W, view_x, view_y + DEMO_H, view_y]);
        milliseconds = lerp(milliseconds, (get_timer() - _t) / 1000, 0.1);
        things = _table == undefined ? [] : _table.rows;
    };

    static draw = function()
    {
        static _colors = [ #e07a5f, #81b29a, #f2cc8f, #3d85a6, #9a7fb8];
        for (var _i = 0; _i < array_length(things); _i++)
        {
            var _r = things[_i];
            draw_set_color(_colors[_r[4]]);
            draw_rectangle(_r[0] - view_x, _r[1] - view_y, _r[2] - view_x, _r[3] - view_y, false);
        }
        draw_set_color(c_white);
        demo_box(0, 684, 520, 36, #101820);
        demo_text(24, 692, $"{array_length(things)} of 50,000 in view, read in {string_format(milliseconds, 1, 2)} ms", #81b29a);
    };

    static clean = function() { sqlite_close(db); };
}
