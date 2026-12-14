# Is a save safe?

What a game tells the player ("saved!") should be true. With a transaction around everything that belongs together, this is what happens:

| While the game writes | What the next start finds |
|---|---|
| the game crashes or is killed | everything that was committed, nothing of the transaction that was not finished |
| the power is cut, or the machine freezes | a whole, undamaged file. The commits of the last moments may be missing |
| the disk is full | an error (`SqliteError.Full`), and the state before this transaction |

That holds for the default settings, `SqliteJournal.Wal` with `SqliteSafety.Normal`. The second row is SQLite's own promise and needs a disk that tells the truth about what it stored; GMSQLite
can't test a power cut. The first row is tested: see below.

- **For a moment that must survive a power cut too** (a purchase, the end of a level) call `sqlite_flush(db)` after it: it returns when the disk has everything. Or set
  `SqliteOption.Safety` to `Full`, then every commit waits for the disk.
- **`SqliteSafety.Fast`** never waits for the disk. A killed game still loses nothing, a power cut can damage the file. For data that can be made again.

Compared with a JSON file: `buffer_save` writes the whole file again, and a game killed in the middle leaves half of it.

**How it was tested** (2026-12-12): a process was killed at random moments while it committed, and the next start had to find every commit that the game had been told of, a whole last transaction and an undamaged file.

- The C++ alone on Linux and macOS, in all combinations of `Wal` / `Delete` and `Normal` / `Fast`.
- The GameMaker game on Windows, 10 times.
- Edge, all its processes, more than 30 times: everything that was reported as stored was there. Once the next start got no answer from the browser's storage and went on without it, with the save unharmed. Since then GMSQLite
  asks again for some seconds; that was tested with a storage that fails on purpose, and did not happen in the 18 kills after the change.

Nothing was lost. Killing the game on a phone, and cutting the power, were not tested.

## The files beside the database

While a database is open with `Wal`, `save.db-wal` and `save.db-shm` lie beside it. They belong to it: after a crash the last commits are in `-wal`, and the next `sqlite_open` puts them in their place.

- `sqlite_close`, and the normal end of the game, leave only `save.db`.
- **Never copy `save.db` alone while it is open.** Use `sqlite_backup(db, "copy.db")`, or `sqlite_to_buffer(db)` for a cloud save.
- **Steam Cloud and similar** copy files after the game has ended. After a crash they need `save.db-wal` too, so give them `save.db*`. If that isn't possible, set
  `SqliteOption.Journal` to `SqliteJournal.Delete` after opening: then there is only one file, plus `save.db-journal` while something is written. Each write takes longer.

## HTML5

Databases live in memory and are stored in IndexedDB after each change, in pieces of 16 KB, all pieces of one save in one transaction of the browser: it has all of them or none. Between a
commit and "stored" a few milliseconds pass, usually 20 to 50. A page that is closed in that moment loses the last commits, never more. `sqlite_flush(db, callback)` calls back when the browser has it. See [HTML5.md](HTML5.md).

## Old saves

`sqlite_migrate(db, steps)` runs every step in a transaction, together with the new version number. A game killed in the middle of it continues with the same step at the next start.
`sqlite_check(db)` reads the whole file and gives "ok", or says what is damaged. `sqlite_backup` writes beside the old copy first and puts it in place only when it is complete.

## Encryption

There is none. The file can be opened with any SQLite program, so players can read and change their saves, as with JSON. SQLite's own encryption (SEE) has to be paid for, and GMSQLite doesn't come with a
replacement. What you can do:

- Encrypt the bytes of `sqlite_to_buffer(db)` with a library such as GMSodium, save them with `buffer_save`, and open them with `sqlite_open_buffer`. The database is then in memory while the game runs, and is only
  as safe as your last save.
- To find changes instead of hiding data, keep a checksum with a secret of the important values. Whoever takes the game apart finds the secret too.
- Never keep passwords or keys in a database.
