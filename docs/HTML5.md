# GMSQLite in browsers

The same C++ and the same SQLite as on the other platforms, as WebAssembly inside GMSQLite.js. Nothing has to be put on the server, and no special headers are needed.

## Before the first call

A browser takes a moment to read what it stored. `sqlite_open` before that fails with `SqliteError.NotReady`:

```gml
sqlite_on_ready(function() { global.db = sqlite_open("save.db"); });   // Create event
if (!sqlite_is_ready()) exit;                                           // or at the start of Step
```

Both do the right thing on the other platforms too.

## Where the data is

In IndexedDB, in a database called `gmsqlite_` and the name of the project, for this origin (portals usually give every game its own). While the game runs it works on a copy in memory; each commit writes the pieces of 16 KB that changed.

**Why IndexedDB and not OPFS**, the newer storage for files. Measured with 8 MB in headless Edge on a laptop:

| | open and load 8 MB | a small commit until it is stored | works in a frame of another site |
|---|---|---|---|
| IndexedDB, pieces of 16 KB | 825 ms | 21 ms | yes |
| IndexedDB, pieces of 4 KB | 512 ms | 11 ms, but the first save takes 2.6 times as long | yes |
| OPFS, which only works well in a worker | 1,442 ms | 16 ms | yes |

OPFS reads and writes large files much faster, but needs a worker that every commit has to talk to and more than a second to start. Games save little and often. IndexedDB also works in older browsers.

- **The browser may refuse** (some private windows, blocked cookies, a frame with `sandbox` and no `allow-same-origin`). Then databases work, but are gone with the page: `sqlite_get_storage().state` is
  `SqliteStorage.MemoryOnly`. Tell the player.
- **A browser that has just crashed** can answer with an error at first, or late. GMSQLite asks up to 7 times and waits up to 30 seconds before it goes on without storage, so show something while `sqlite_is_ready()` is false.
- **Safari deletes** what a site stored after seven days without a visit. Full storage gives `SqliteError.Full` in `sqlite_get_storage().error`, and the next commit tries again.
- **Two tabs** with the same game: the one that saves second gets `SqliteError.StorageConflict` and stores nothing more, so it can't mix both saves.
- The whole database is in memory. Tens of MB are fine, hundreds are not.

## Jobs

`sqlite_query_async` runs in a Web Worker, on a copy of the database that is updated with what changed. The first one for a database copies everything. Jobs that write run between frames on
the game's own connection, so a long UPDATE does hold up the game.

If the page may not start workers, all jobs run between frames.

## Names of fields

GameMaker's web runner keeps fields with the names of some built-in variables in another place. GMSQLite works around that, so `_row.id`, `_row.x` and `_row.visible` are right. One thing can't be repaired: a field called
`visible` can't be read by its name as a string, so use `_row.visible`, not `_row[$ "visible"]`. For JSON from a database use `sqlite_json_parse`, which gives fields called `layer`, `depth` and `speed` back that `json_parse` hides.

## What was tested

Headless Edge, 2026-12-12: the autotest on a page, in a frame of another site, and in a frame with `sandbox` that gets no storage; and a browser that was killed while the game wrote (`tools/web/saves_test.mjs`).
Safari, Firefox, phones and a real portal were not tried.

## Size

564 KB, 408 KB gzipped.
