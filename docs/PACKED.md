# The bytes between GML and C++

Only of interest if you want to change GMSQLite, or write your own reader for `__sqlite_run`. Everything is little-endian and without gaps. Strings are UTF-8 with a 0 at the end.

## One value (a cell)

| u8 type | then | in GML |
|---|---|---|
| 0 | nothing | `undefined`, NULL |
| 1 | f64 | a number. Into SQL: whole numbers up to 2^53 become INTEGER, others REAL |
| 2 | i64 | `int64` |
| 3 | f64 | into SQL: always REAL (`SqliteReal`) |
| 4 | string | a string |
| 5 | into SQL: u32, its number from `__sqlite_stage_blob`. Out of it: u32 size, u32 index for `__sqlite_result_blob` | `SqliteBlob` |

SQL gives whole numbers larger than 2^53 as type 2, smaller ones as type 1 (or always type 2, with `SqliteIntegers.Int64`).

## Values for SQL

    u32 sets
    for each set:
        u8 kind     0 no values, 1 by position, 2 by name
        u32 count
        count times: [a string, the name, only for kind 2] and a cell

The statement runs once per set. Several sets that write run in one transaction. A name that the SQL doesn't have is ignored, a parameter without a value is an error.

## Rows

    u32 columns
    columns times: a string, the name
    u32 rows
    rows x columns cells

## `out` of `__sqlite_run`

    i32 code, f64 changed rows, f64 last insert id, f64 result, u32 size of the rows

The rows follow when they fit into the buffer and have no blobs. Otherwise `result` is a number for `__sqlite_result_read` and `__sqlite_result_blob`, until `__sqlite_result_free`.
SQL without columns has the size 0.
