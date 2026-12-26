# GMSQLite

SQLite databases for GameMaker: saves, inventories, leaderboards, searchable lists, anything that is more than a few lines of JSON. The same engine on Windows, macOS, Linux, Android, iOS and in browsers.
Every function starts with `sqlite_`. Built on [SQLite](https://sqlite.org) 3.55.0 (public domain).

```gml
db = sqlite_open("save.db");                       // in the save area; made when it isn't there
if (db == 0) { show_debug_message(sqlite_last_error()); exit; }

sqlite_migrate(db, [
    "CREATE TABLE items(id INTEGER PRIMARY KEY, name TEXT, price INTEGER)",   // version 1 of your game
    "ALTER TABLE items ADD COLUMN weight REAL DEFAULT 1"                       // version 2
]);

sqlite_insert(db, "items", { name: "Iron sword", price: 120 });
var _cheap = sqlite_query(db, "SELECT name, price FROM items WHERE price < ? ORDER BY price", [200]);
for (var _i = 0; _i < array_length(_cheap); _i++) show_debug_message($"{_cheap[_i].name}: {_cheap[_i].price}");

sqlite_kv_set(db, "player", { hp: 10, room: "cave", bag: ["rope", "lamp"] });   // simple saves, no SQL
hp = sqlite_kv_get(db, "player").hp;

sqlite_close(db);
```

## When to use it

**A good choice for:**

- Big saves where little changes: after one item of 10,000 changed, saving took 0.03 ms against 16 ms for a JSON file.
- Lists the player searches, sorts and filters, such as items, cards, quests or a dictionary.
- Saves that must survive a crash: a change is stored completely or not at all.

**Better with something else:**

- Small saves that you always read and write whole: json_stringify and buffer_save are simpler and just as fast.
- Values you need every frame: a ds_map lookup takes 0.0003 ms and a query about 0.01 ms, so keep them in GameMaker's variables.
- Scores or accounts shared by all players: the database is a file on one device, so use GMSupabase or another online service.

## Status

Version 1.0.0, tested 2026-12-12 with runtime 2024.14.4.268 (VM). Every autotest ends with the same `HASH`, `0f26bc74...`: all platforms read exactly the same.

| Platform | Built | Autotest |
|---|---|---|
| Windows x64 | yes | 1,094 passed, 0 failed, also with GMJobs' threads |
| macOS (arm64 + x86_64) | yes | 1,094 passed, 0 failed, on an M1 (arm64) |
| Linux x64 (glibc 2.34 and newer) | yes | 1,094 passed, 0 failed, on Ubuntu 24.04 |
| HTML5 | yes | 1,086 passed, 0 failed (8 checks are only for the other platforms), in headless Edge, also in a frame of another site and in one without storage. No other browser tried |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes | 1,094 passed, 0 failed, on an arm64 emulator (Android 15). The other two ABIs never ran |
| iOS | yes | 1,094 passed, 0 failed, in the iOS simulator |
| Real iPhone 13 | | 1,094 passed, 0 failed |
| Real Pixel 9 (Android 17) | | 1,094 passed, 0 failed, 2026-12-22 |

The C++ alone: 19,166 checks on Linux, plain and with the address, undefined-behaviour and thread sanitizers, with and without GMJobs, 0 failed. What happens to a killed game was tested on Windows, in Edge, and with the C++
on Linux and macOS: [docs/SAVES.md](docs/SAVES.md).

Not tried: killing the game on a phone, Android armeabi-v7a and x86_64 on a real device, YYC builds, Opera GX, a power cut, and browsers other than Edge.

## The main ideas

- **Databases, statements and jobs are numbers** above 0. 0 means it failed.
- **Errors never stop the game.** Functions give `undefined`, 0, `false` or a negative `SqliteError`. `sqlite_last_error()` is a sentence with line and column ("no such column: prise (line 1, column 8)"),
  `sqlite_error_info()` everything. The next call that works clears it.
- **Values never go into the SQL text.** Write `?` or `:name` and give the values beside it. What a player types can then never be read as SQL.
- **Nothing by halves.** A statement, a list of rows or a transaction is stored completely or not at all, also when the game is killed. See [docs/SAVES.md](docs/SAVES.md).

## Functions

| | |
|---|---|
| Open | `sqlite_open` `sqlite_open_memory` `sqlite_open_buffer` `sqlite_to_buffer` `sqlite_close` `sqlite_is_open` `sqlite_get_path` `sqlite_file_exists` `sqlite_file_delete` |
| Read | `sqlite_query` `sqlite_query_row` `sqlite_query_value` `sqlite_query_column` `sqlite_query_table` `sqlite_blobs_free` |
| Write | `sqlite_exec` `sqlite_exec_many` `sqlite_insert` `sqlite_insert_many` `sqlite_upsert` `sqlite_update` `sqlite_changes` `sqlite_last_insert_id` `sqlite_quote_name` |
| Transactions | `sqlite_transaction` `sqlite_begin` `sqlite_commit` `sqlite_rollback` `sqlite_transaction_depth` |
| Off the main thread | `sqlite_query_async` `sqlite_exec_async` `sqlite_exec_many_async` `sqlite_backup_async` `sqlite_cancel` `sqlite_jobs` |
| Key-value table | `sqlite_kv_set` `sqlite_kv_get` `sqlite_kv_exists` `sqlite_kv_delete` `sqlite_kv_keys` `sqlite_kv_set_many` |
| Saves | `sqlite_migrate` `sqlite_backup` `sqlite_restore` `sqlite_check` `sqlite_flush` |
| Row by row | `sqlite_prepare` `sqlite_bind` `sqlite_step` `sqlite_get` `sqlite_get_row` `sqlite_reset` `sqlite_finalize`, and `sqlite_bind_...` `sqlite_column_...` for one type each |
| Parts of blobs | `sqlite_blob_size` `sqlite_blob_read` `sqlite_blob_write` |
| Search, JSON | `sqlite_fts_query` `sqlite_json_parse` |
| General | `sqlite_last_error` `sqlite_error_info` `sqlite_error_name` `sqlite_set_option` `sqlite_get_option` `sqlite_is_ready` `sqlite_on_ready` `sqlite_get_storage` `sqlite_get_info` `sqlite_get_version` `sqlite_shutdown` |

Arguments are described above each function in `GMSQLite_Tools` and `GMSQLite_API`, and the editor shows them.

## Opening

`sqlite_open(name, mode)` takes a plain name on every platform, with folders if you like:

| `SqliteOpen` | |
|---|---|
| `Create` (default) | the save area. A new database starts as a copy of the included file of that name, if there is one |
| `Existing` | the save area, and only if it is there |
| `ReadOnly` | the save area first, then the included files |
| `Included` | the included file, read-only. No copy is made in the save area |

`":memory:"` is a database that is gone when you close it. In a browser wait for `sqlite_is_ready()` first: [docs/HTML5.md](docs/HTML5.md).

## Values

| GameMaker | SQLite | back in GameMaker |
|---|---|---|
| a whole number up to 2^53, `true`, `false` | INTEGER | a number |
| another number, infinity | REAL, the same 64 bits | a number |
| `int64` | INTEGER, exact | a number up to 2^53, above that an `int64`. With `SqliteOption.Integers` always an `int64` |
| a string | TEXT | a string |
| `undefined`, NaN | NULL | `undefined` |
| `new SqliteBlob(buffer, offset, size)` | BLOB | a `SqliteBlob` with a buffer of its own |
| a struct or an array | TEXT, as JSON | a string, for `sqlite_json_parse` |
| `new SqliteReal(5)` | REAL 5.0 | a number |

Blobs from a query are buffers that you own: `buffer_delete` them, or call `sqlite_blobs_free(rows)`. A text ends at a character 0.

In the JSON text GameMaker writes 1 as `1.0` (not on HTML5), so `->>` gives a REAL for it.

`SELECT 7 / 2` is 3: SQL divides whole numbers as whole numbers. Write `7 / 2.0`.

## Transactions

```gml
var _sold = sqlite_transaction(db, function(_db) {
    if (sqlite_update(_db, "player", { gold: 20 }, "gold >= ?", [100]) != 1) return false;   // takes everything back
    return sqlite_insert(_db, "bag", { item: 7 }) > 0;
});
```

Outside of one, every statement is its own transaction. Hundreds of inserts are much faster inside one, or with `sqlite_insert_many`.

## Long queries

```gml
job = sqlite_query_async(db, "SELECT player, sum(score) AS total FROM scores GROUP BY player ORDER BY total DESC", [], function(_rows, _info) {
    if (_rows == undefined) show_debug_message(_info.message); else top = _rows;
});
```

The callback comes in a later step, exactly once, also after an error or `sqlite_cancel(job)` (`SqliteError.Cancelled`) and when the database is closed.

- The jobs of one database run one after the other, in the order in which you start them. Each sees what the ones before it changed, and everything the game committed before it started.
- While the game has a transaction open, jobs that write wait.
- In a database in memory, writing waits until a job that reads is finished.
- With the extension GMJobs in the project the jobs run on its threads, otherwise on one of GMSQLite's own. In browsers see [docs/HTML5.md](docs/HTML5.md).

## Search

```gml
sqlite_exec(db, "CREATE VIRTUAL TABLE search USING fts5(name, about, content = 'items', content_rowid = 'id')");
sqlite_exec(db, "INSERT INTO search(search) VALUES('rebuild')");
rows = sqlite_query(db, "SELECT items.* FROM search JOIN items ON items.id = search.rowid WHERE search MATCH ? ORDER BY rank LIMIT 20", [sqlite_fts_query(typed)]);
```

`sqlite_fts_query` turns what a player typed into a safe search, where the last word may be unfinished. It gives "" when there is no word: then don't search, FTS5 refuses an empty search. A table with `content = ` has to be told
about changes, with triggers as in [SQLite's description of FTS5](https://sqlite.org/fts5.html), or with `'rebuild'`.

Also there: JSON (`->>`, `json_each`, `json_set`), R-Tree for what is inside a rectangle on a map, window functions such as `rank()`, dates, and mathematics such as `sqrt` and `pow`.

## What isn't there

- **Encryption.** Plain SQLite has none, its own add-on has to be paid for. [docs/SAVES.md](docs/SAVES.md) says what you can do instead.
- Loading SQLite extensions, and functions of your own in SQL.
- A server: a database is a file of this game on this device. For scores of all players you need a web service.

## Using it in your game

Copy the extensions `GMSQLite` and `ExtensionCore` and the scripts `GMSQLite_API`, `GMSQLite_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`.

## Building and testing

`tools/` has a script for each platform; `tests/run.sh` tests the C++ alone, with sanitizers, and as a process that is killed while it writes. The demo tests itself with `GMSQLITE_AUTOTEST=1`, `-autotest`, or
`?autotest=1` in a browser. `HASH` in its log covers everything the tests read, and is the same on all platforms. [docs/BENCHMARK.md](docs/BENCHMARK.md) has the comparison with JSON files and `ds_map`.

Run extgen only through `tools/mac/extgen.sh`: it also repairs what extgen's code does wrong with emoji on HTML5 and with caught errors, and adds the libraries to `GMSQLite.yy`.

## Support

GMSQLite is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMSQLite: free to use, also in games you sell. Your game's credits must say "Uses GMSQLite by Kaguva Games". See [LICENSE](LICENSE).
SQLite is in the public domain. Its source is in `third_party/sqlite`, unchanged; `gmsqlite_sqlite3.c` compiles it with other names, so it doesn't meet another SQLite in your game.
