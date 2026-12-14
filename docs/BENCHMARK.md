# GMSQLite and JSON saves

The demo's page F5. 10,000 items with five fields each, in milliseconds that the game stands still, the median of several runs, measured 2026-12-12 with runtime 2024.14.4.268 (VM). "GML" is an array of structs that is saved with
`json_stringify` and `buffer_save`, and a `ds_map` for finding by id. The database has the same items, two indexes and a full-text search. GMSQLite's default settings.

| | Mac mini M1: GML | GMSQLite | headless Edge on a busy laptop: GML | GMSQLite |
|---|---|---|---|---|
| save after one item changed | 16.1 | **0.030** | 250 | **below 0.2** |
| save after 100 items changed | 16.1 | **0.39** | 222 | **1.0** |
| open the save and read one item | 19.6 | **0.080** | 172 | **0.40** |
| read all 10,000 items as structs | **20.5** | 23.9 | 158 | **40.6** |
| write all 10,000 items | **17.7** | 49.7 | 187 | **60.0** |
| 1,000 items by id, one by one | **0.29** | 9.9 | **0.30** | 33.8 |
| the 20 cheapest of one kind | 2.1 | **0.059** | 2.0 | **about 0.2** |
| average price of each kind | 3.2 | **0.40** | 4.6 | **2.5** |
| search for two words | 7.2 | **0.081** | 3.2 | **0.60** |
| size | 1,055 KB | 2,100 KB with the indexes and the search | | |

What that means:

- **A database wins when little of much changes or is needed**: autosaves, large worlds, searching, sorting, counting.
- **Reading everything into structs, and writing everything again, is not faster** than JSON on desktop. If a save is small and is always read and written as a whole, JSON is fine.
- **What every frame needs belongs in GameMaker's own variables.** One query takes 0.01 ms, a `ds_map` 0.0003 ms.
- A browser's clock goes in steps of about 0.1 ms.
- In browsers the time is until the game goes on. Storing follows in the background: [HTML5.md](HTML5.md).
- `buffer_save` doesn't wait for the disk, and neither does a commit of the database by default: [SAVES.md](SAVES.md).
