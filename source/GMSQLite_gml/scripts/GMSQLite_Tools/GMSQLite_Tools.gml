// GMSQLite: the functions most games need. Those of GMSQLite_API (statements row by row, blobs in parts, options) are the layer below.
//
// Functions that can fail return undefined, 0, false or a negative SqliteError, as each one says, and never stop the game:
// sqlite_last_error() tells why in words, sqlite_error_info() everything.
//
// Values: numbers, strings, int64 and undefined (NULL) come back as they went in. true and false become 1 and 0. Structs and arrays
// are stored as JSON text. Bytes travel as SqliteBlob.

/// @func SqliteBlob(buffer, [offset], [size])
/// @desc Bytes of a buffer, as a value for SQL. Queries return blobs in the same form, with a buffer of their own that the game deletes: see sqlite_blobs_free
/// @param {Id.Buffer} buffer
/// @param {Real} [offset]
/// @param {Real} [size] -1 = to the end
function SqliteBlob(_buffer, _offset = 0, _size = -1) constructor
{
    buffer = _buffer;
    offset = _offset;
    size = _size;
}

/// @func SqliteReal(value)
/// @desc A number that is stored as REAL also when it is whole: 5 as 5.0
/// @param {Real} value
function SqliteReal(_value) constructor { value = _value; }

// ---------------------------------------------------------------------------------------------------------------------
// Opening
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_open(name, [mode])
/// @desc Opens a database. A plain name is a file in the save area; with SqliteOpen.Create a new one starts as a copy of the included file of that name, if there is one.
/// In a browser wait for sqlite_is_ready() or use sqlite_on_ready() first.
/// @param {String} name such as "save.db" or "data/items.db", ":memory:", or a whole path
/// @param {Real} [mode] SqliteOpen
/// @returns {Real} the database, 0 if it fails
function sqlite_open(_name, _mode = SqliteOpen.Create)
{
    if (os_browser != browser_not_a_browser)
    {
        // Both "folders" of a browser are prefixes
        if (string_pos(game_save_id, _name) == 1) _name = string_delete(_name, 1, string_length(game_save_id));
        else if (string_pos(working_directory, _name) == 1) _name = string_delete(_name, 1, string_length(working_directory));
    }
    var _db = __sqlite_open(_name, _mode);
    if (_db > 0 || sqlite_last_error_code() != SqliteError.NotFound || sqlite_last_error_extended() != 1) return _db;
    // Included files that only GameMaker can read: inside the APK, on the web server
    // On Android GameMaker gives the file in the save area when both have the name
    var _wrong = os_type == os_android && _mode == SqliteOpen.Included && sqlite_file_exists(_name);
    if (!_wrong && file_exists(_name))
    {
        var _buffer = buffer_load(_name);
        if (_buffer >= 0)
        {
            _db = __sqlite_open_included(_name, _mode, _buffer, buffer_get_size(_buffer));
            buffer_delete(_buffer);
            return _db;
        }
    }
    return __sqlite_open(_name, _mode | 16);
}

/// @func sqlite_to_buffer(db)
/// @desc The whole database in a new buffer: the bytes of a database file, for cloud saves or encryption. sqlite_open_buffer is the way back
/// @param {Real} db
/// @returns {Id.Buffer} -1 if it fails
function sqlite_to_buffer(_db)
{
    var _result = __sqlite_serialize(_db);
    if (_result <= 0) return -1;
    var _size = __sqlite_result_size(_result), _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
    if (_size > 0) __sqlite_result_read(_result, 0, _buffer, 0);
    __sqlite_result_free(_result);
    if (os_browser != browser_not_a_browser) buffer_set_used_size(_buffer, _size);
    return _buffer;
}

// ---------------------------------------------------------------------------------------------------------------------
// Reading. The values of `params` replace the ? or :name in the SQL: never join a player's text into the SQL itself
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_query(db, sql, [params])
/// @desc All rows as structs: sqlite_query(db, "SELECT name, price FROM items WHERE price < ?", [100]) gives [{ name: "rope", price: 5 }, ...]
/// @param {Real} db
/// @param {String} sql one statement
/// @param {Any} [params] an array for ?, a struct for :name, or a single value
/// @returns {Array<Struct>} undefined if it fails
function sqlite_query(_db, _sql, _params = undefined) { return __sqlite_execute(_db, _sql, _params) ? __sqlite_take_rows() : undefined; }

/// @func sqlite_query_row(db, sql, [params])
/// @desc Only the first row
/// @param {Real} db
/// @param {String} sql
/// @param {Any} [params]
/// @returns {Struct} undefined if there is none, or if it fails
function sqlite_query_row(_db, _sql, _params = undefined)
{
    if (!__sqlite_execute(_db, _sql, _params)) return undefined;
    var _rows = __sqlite_take_rows(1);
    return array_length(_rows) > 0 ? _rows[0] : undefined;
}

/// @func sqlite_query_value(db, sql, [params], [default])
/// @desc Only the first value of the first row: sqlite_query_value(db, "SELECT count(*) FROM items")
/// @param {Real} db
/// @param {String} sql
/// @param {Any} [params]
/// @param {Any} [default] if there is no row, or if it fails
/// @returns {Any}
function sqlite_query_value(_db, _sql, _params = undefined, _default = undefined)
{
    if (!__sqlite_execute(_db, _sql, _params)) return _default;
    var _table = __sqlite_take_table(1);
    return array_length(_table.rows) > 0 ? _table.rows[0][0] : _default;
}

/// @func sqlite_query_column(db, sql, [params])
/// @desc The first value of every row in one array
/// @param {Real} db
/// @param {String} sql
/// @param {Any} [params]
/// @returns {Array<Any>} undefined if it fails
function sqlite_query_column(_db, _sql, _params = undefined)
{
    if (!__sqlite_execute(_db, _sql, _params)) return undefined;
    var _rows = __sqlite_take_table().rows, _n = array_length(_rows);
    for (var _i = 0; _i < _n; _i++) _rows[_i] = _rows[_i][0];
    return _rows;
}

/// @func sqlite_query_table(db, sql, [params])
/// @desc { columns: ["name", "price"], rows: [["rope", 5], ...] }: faster than structs, and for columns that have the same name
/// @param {Real} db
/// @param {String} sql
/// @param {Any} [params]
/// @returns {Struct} undefined if it fails
function sqlite_query_table(_db, _sql, _params = undefined) { return __sqlite_execute(_db, _sql, _params) ? __sqlite_take_table() : undefined; }

// ---------------------------------------------------------------------------------------------------------------------
// Writing
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_exec(db, sql, [params])
/// @desc Runs SQL that gives no rows. Without params it may be several statements, separated by ;
/// @param {Real} db
/// @param {String} sql
/// @param {Any} [params] an array for ?, a struct for :name, or a single value
/// @returns {Real} how many rows changed, or a negative SqliteError
function sqlite_exec(_db, _sql, _params = undefined)
{
    if (_params == undefined) return __sqlite_script(_db, _sql);
    return __sqlite_execute(_db, _sql, _params) ? __sqlite_take_changes() : sqlite_last_error_code();
}

/// @func sqlite_exec_many(db, sql, sets)
/// @desc The same statement once for each set of values, all in one transaction: every set or none
/// @param {Real} db
/// @param {String} sql
/// @param {Array<Any>} sets arrays for ?, structs for :name, or single values
/// @returns {Real} how many rows changed, or a negative SqliteError
function sqlite_exec_many(_db, _sql, _sets) { return __sqlite_execute(_db, _sql, _sets, true) ? __sqlite_take_changes() : sqlite_last_error_code(); }

/// @func sqlite_insert(db, table, row)
/// @desc Adds a struct as a row: its fields are the columns
/// @param {Real} db
/// @param {String} table
/// @param {Struct} row
/// @returns {Real} the id (rowid) of the new row, or a negative SqliteError
function sqlite_insert(_db, _table, _row)
{
    var _names = __sqlite_names(_row);
    return __sqlite_execute(_db, __sqlite_insert_sql(_table, _names), __sqlite_values(_row, _names)) ? __sqlite_take_last_id() : sqlite_last_error_code();
}

/// @func sqlite_insert_many(db, table, rows)
/// @desc Adds many structs at once, all or none: much faster than one by one. The fields of the first one are the columns; what others don't have becomes NULL
/// @param {Real} db
/// @param {String} table
/// @param {Array<Struct>} rows
/// @returns {Real} how many were added, or a negative SqliteError
function sqlite_insert_many(_db, _table, _rows)
{
    var _n = array_length(_rows);
    if (_n == 0) return 0;
    var _names = __sqlite_names(_rows[0]), _sets = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _sets[_i] = __sqlite_values(_rows[_i], _names);
    return sqlite_exec_many(_db, __sqlite_insert_sql(_table, _names), _sets);
}

/// @func sqlite_upsert(db, table, row, key)
/// @desc Adds a row, or changes the one that has the same key. The table needs a PRIMARY KEY or UNIQUE on exactly that key
/// @param {Real} db
/// @param {String} table
/// @param {Struct} row
/// @param {String,Array<String>} key one column, or several
/// @returns {Real} how many rows changed, or a negative SqliteError
function sqlite_upsert(_db, _table, _row, _key)
{
    if (!is_array(_key)) _key = [_key];
    var _names = __sqlite_names(_row), _keys = "", _sets = "";
    for (var _i = 0; _i < array_length(_key); _i++) _keys += (_i > 0 ? "," : "") + sqlite_quote_name(_key[_i]);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (array_contains(_key, _names[_i])) continue;
        var _name = sqlite_quote_name(_names[_i]);
        _sets += (_sets == "" ? "" : ",") + _name + "=excluded." + _name;
    }
    var _sql = __sqlite_insert_sql(_table, _names) + " ON CONFLICT(" + _keys + ") DO " + (_sets == "" ? "NOTHING" : "UPDATE SET " + _sets);
    return __sqlite_execute(_db, _sql, __sqlite_values(_row, _names)) ? __sqlite_take_changes() : sqlite_last_error_code();
}

/// @func sqlite_update(db, table, changes, where, [params])
/// @desc sqlite_update(db, "items", { price: 20 }, "id = ?", [3])
/// @param {Real} db
/// @param {String} table
/// @param {Struct} changes the fields are the columns that change
/// @param {String} where a condition with ? for its values. "true" = all rows
/// @param {Array,Any} [params] the values for each ? in where: an array, or a single one
/// @returns {Real} how many rows changed, or a negative SqliteError
function sqlite_update(_db, _table, _changes, _where, _params = undefined)
{
    var _names = __sqlite_names(_changes), _values = __sqlite_values(_changes, _names), _sql = "UPDATE " + sqlite_quote_name(_table) + " SET ";
    if (string_trim(_where) == "") return __sqlite_fail(SqliteError.InvalidArgument, "sqlite_update: where is empty. Use \"true\" to change all rows");
    for (var _i = 0; _i < array_length(_names); _i++) _sql += (_i > 0 ? "," : "") + sqlite_quote_name(_names[_i]) + "=?";
    if (is_array(_params)) { for (var _i = 0; _i < array_length(_params); _i++) array_push(_values, _params[_i]); }
    else if (_params != undefined) array_push(_values, _params);
    return __sqlite_execute(_db, _sql + " WHERE " + _where, _values) ? __sqlite_take_changes() : sqlite_last_error_code();
}

/// @func sqlite_transaction(db, function)
/// @desc Runs the function; everything it changes is stored together, or nothing. Return false in it to take everything back. An exception does that too, and goes on.
/// Many changes in one transaction are also much faster. They can be nested
/// @param {Real} db
/// @param {Function} function gets db
/// @returns {Bool} false if it was taken back
function sqlite_transaction(_db, _function)
{
    if (sqlite_begin(_db) < 0) return false;
    var _answer;
    try { _answer = _function(_db); }
    catch (_e)
    {
        __sqlite_undo(_db);
        throw _e;
    }
    if (!is_undefined(_answer) && is_numeric(_answer) && !_answer)
    {
        __sqlite_undo(_db);
        return false;
    }
    if (sqlite_commit(_db) >= 0) return true;
    __sqlite_undo(_db);
    return false;
}

/// @func sqlite_quote_name(name)
/// @desc A name of a table or column, safe inside SQL: "my table". Values need no such thing, they go into params
/// @param {String} name
/// @returns {String}
function sqlite_quote_name(_name) { return "\"" + string_replace_all(_name, "\"", "\"\"") + "\""; }

// ---------------------------------------------------------------------------------------------------------------------
// Off the main thread. The callbacks come in a later step, exactly once, also when it failed or was cancelled.
// They get info: { job, code, message, changes, last_id, milliseconds, extended, position, line, column }
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_query_async(db, sql, params, callback)
/// @param {Real} db
/// @param {String} sql
/// @param {Any} params as in sqlite_query; undefined or [] = none
/// @param {Function} callback (rows, info): rows as in sqlite_query, undefined if it failed
/// @returns {Real} the job, for sqlite_cancel. 0 if it can't start (the callback comes all the same)
function sqlite_query_async(_db, _sql, _params, _callback) { return __sqlite_start(_db, _sql, _params, false, 0, _callback, true); }

/// @func sqlite_exec_async(db, sql, params, callback)
/// @param {Real} db
/// @param {String} sql without params it may be several statements
/// @param {Any} params
/// @param {Function} [callback] (info)
/// @returns {Real} the job
function sqlite_exec_async(_db, _sql, _params, _callback = undefined) { return __sqlite_start(_db, _sql, _params, false, _params == undefined ? 1 : 0, _callback, false); }

/// @func sqlite_exec_many_async(db, sql, sets, callback)
/// @param {Real} db
/// @param {String} sql
/// @param {Array<Any>} sets as in sqlite_exec_many
/// @param {Function} [callback] (info)
/// @returns {Real} the job
function sqlite_exec_many_async(_db, _sql, _sets, _callback = undefined) { return __sqlite_start(_db, _sql, _sets, true, 0, _callback, false); }

/// @func sqlite_backup_async(db, name, callback)
/// @desc Like sqlite_backup, without waiting for the disk
/// @param {Real} db
/// @param {String} name of the other file
/// @param {Function} [callback] (info)
/// @returns {Real} the job
function sqlite_backup_async(_db, _name, _callback = undefined) { return __sqlite_start(_db, _name, undefined, false, 2, _callback, false); }

// ---------------------------------------------------------------------------------------------------------------------
// Statements, row by row: sqlite_prepare, sqlite_step, sqlite_finalize
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_bind(statement, key, value)
/// @desc Gives a value to a statement. Values stay until others replace them; what never got one is NULL
/// @param {Real} statement
/// @param {Real,String} key the number of the ? (the first is 1), or the name after :
/// @param {Any} value
/// @returns {Real} 0, or a negative SqliteError
function sqlite_bind(_statement, _key, _value)
{
    if (is_string(_key))
    {
        var _index = sqlite_bind_index(_statement, _key);
        if (_index < 0) return _index;
        if (_index == 0) return __sqlite_fail(SqliteError.InvalidArgument, "the SQL has no :" + _key);
        _key = _index;
    }
    if (is_string(_value)) return sqlite_bind_text(_statement, _key, _value);
    if (is_int64(_value)) return sqlite_bind_int64(_statement, _key, _value);
    if (is_undefined(_value)) return sqlite_bind_null(_statement, _key);
    if (is_numeric(_value)) return sqlite_bind_number(_statement, _key, _value);
    if (is_instanceof(_value, SqliteReal)) return sqlite_bind_real(_statement, _key, _value.value);
    if (is_instanceof(_value, SqliteBlob)) return sqlite_bind_blob(_statement, _key, _value.buffer, _value.offset, _value.size);
    if (is_struct(_value) || is_array(_value)) return sqlite_bind_text(_statement, _key, json_stringify(_value));
    return __sqlite_fail(SqliteError.InvalidArgument, "SQL has no place for a value of the type " + typeof(_value));
}

/// @func sqlite_get(statement, column)
/// @desc A value of the current row, in its own type
/// @param {Real} statement
/// @param {Real,String} column its number (the first is 0), or its name
/// @returns {Any}
function sqlite_get(_statement, _column)
{
    if (is_string(_column))
    {
        var _n = sqlite_column_count(_statement), _i = 0;
        while (_i < _n && sqlite_column_name(_statement, _i) != _column) _i++;
        if (_i >= _n) { __sqlite_fail(SqliteError.InvalidArgument, "there is no column " + _column); return undefined; }
        _column = _i;
    }
    switch (sqlite_column_type(_statement, _column))
    {
        case SqliteType.Integer:
            var _v = sqlite_column_number(_statement, _column);
            if (abs(_v) < 9007199254740992) return _v;
            var _whole = sqlite_column_int64(_statement, _column), _text = string(_whole);
            return _text == "9007199254740992" || _text == "-9007199254740992" ? _v : _whole; // 2^53 itself is exact, 2^53 + 1 isn't
        case SqliteType.Real: return sqlite_column_number(_statement, _column);
        case SqliteType.Text: return sqlite_column_text(_statement, _column);
        case SqliteType.Blob:
            var _size = sqlite_column_size(_statement, _column), _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
            if (_size > 0) sqlite_column_blob(_statement, _column, _buffer, 0);
            if (os_browser != browser_not_a_browser) buffer_set_used_size(_buffer, _size);
            return new SqliteBlob(_buffer, 0, _size);
    }
    return undefined;
}

/// @func sqlite_get_row(statement)
/// @desc The current row as a struct
/// @param {Real} statement
/// @returns {Struct}
function sqlite_get_row(_statement)
{
    var _row = {}, _n = sqlite_column_count(_statement);
    for (var _i = 0; _i < _n; _i++) __sqlite_set(_row, sqlite_column_name(_statement, _i), sqlite_get(_statement, _i));
    return _row;
}

/// @func sqlite_blobs_free(value)
/// @desc Deletes the buffers of all blobs in what a query returned: rows, a row, or one SqliteBlob
/// @param {Any} value
function sqlite_blobs_free(_value)
{
    if (is_array(_value)) { for (var _i = 0, _n = array_length(_value); _i < _n; _i++) sqlite_blobs_free(_value[_i]); return; }
    if (!is_struct(_value)) return;
    if (is_instanceof(_value, SqliteBlob))
    {
        if (_value.buffer >= 0 && buffer_exists(_value.buffer)) buffer_delete(_value.buffer);
        _value.buffer = -1;
        return;
    }
    struct_foreach(_value, function(_name, _v) { if (is_struct(_v) || is_array(_v)) sqlite_blobs_free(_v); });
}

// ---------------------------------------------------------------------------------------------------------------------
// A key-value table, for simple saves. Any value, also structs and arrays: sqlite_kv_set(db, "player", { hp: 10, bag: ["rope"] })
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_kv_set(db, key, value)
/// @desc Stores a value under a name, in the table gmsqlite_kv, which is made when it is missing
/// @param {Real} db
/// @param {String} key
/// @param {Any} value comes back in the same type
/// @returns {Bool}
function sqlite_kv_set(_db, _key, _value)
{
    static _sql = "INSERT INTO gmsqlite_kv(key, value, kind) VALUES(?, ?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, kind = excluded.kind";
    var _set = [_key, _value, __sqlite_kv_kind(_value)];
    if (__sqlite_execute(_db, _sql, _set)) { __sqlite_take_changes(); return true; }
    if (!__sqlite_kv_missing() || !__sqlite_kv_create(_db) || !__sqlite_execute(_db, _sql, _set)) return false;
    __sqlite_take_changes();
    return true;
}

/// @func sqlite_kv_set_many(db, values)
/// @desc Stores all fields of a struct, each under its name, in one transaction: all or none
/// @param {Real} db
/// @param {Struct} values
/// @returns {Bool}
function sqlite_kv_set_many(_db, _values)
{
    return sqlite_transaction(_db, method({ values: _values }, function(_db)
    {
        var _names = __sqlite_names(values), _all = __sqlite_values(values, _names);
        for (var _i = 0; _i < array_length(_names); _i++) if (!sqlite_kv_set(_db, _names[_i], _all[_i])) return false;
        return true;
    }));
}

/// @func sqlite_kv_get(db, key, [default])
/// @param {Real} db
/// @param {String} key
/// @param {Any} [default] if there is no such key
/// @returns {Any}
function sqlite_kv_get(_db, _key, _default = undefined)
{
    if (!__sqlite_execute(_db, "SELECT value, kind FROM gmsqlite_kv WHERE key = ?", [_key]))
    {
        if (__sqlite_kv_missing()) __sqlite_fail(SqliteError.Ok, "");
        return _default;
    }
    var _rows = __sqlite_take_table(1).rows;
    if (array_length(_rows) == 0) return _default;
    var _value = _rows[0][0];
    switch (_rows[0][1])
    {
        case 1: return sqlite_json_parse(_value);
        case 2: return _value != 0;
        case 3: return int64(_value);
    }
    return _value;
}

/// @func sqlite_kv_exists(db, key)
/// @param {Real} db
/// @param {String} key
/// @returns {Bool}
function sqlite_kv_exists(_db, _key)
{
    var _there = sqlite_query_value(_db, "SELECT 1 FROM gmsqlite_kv WHERE key = ?", [_key], 0) == 1;
    if (!_there && __sqlite_kv_missing()) __sqlite_fail(SqliteError.Ok, "");
    return _there;
}

/// @func sqlite_kv_delete(db, key)
/// @param {Real} db
/// @param {String} key
/// @returns {Bool} false if there was none
function sqlite_kv_delete(_db, _key)
{
    var _n = sqlite_exec(_db, "DELETE FROM gmsqlite_kv WHERE key = ?", [_key]);
    if (_n < 0 && __sqlite_kv_missing()) __sqlite_fail(SqliteError.Ok, "");
    return _n > 0;
}

/// @func sqlite_kv_keys(db, [prefix])
/// @param {Real} db
/// @param {String} [prefix] only keys that begin like this
/// @returns {Array<String>} sorted
function sqlite_kv_keys(_db, _prefix = "")
{
    var _keys = sqlite_query_column(_db, "SELECT key FROM gmsqlite_kv WHERE substr(key, 1, length(?1)) = ?1 ORDER BY key", [_prefix]);
    if (_keys != undefined) return _keys;
    if (__sqlite_kv_missing()) __sqlite_fail(SqliteError.Ok, "");
    return [];
}

// ---------------------------------------------------------------------------------------------------------------------
// Versions, search, JSON, errors
// ---------------------------------------------------------------------------------------------------------------------

/// @func sqlite_migrate(db, steps)
/// @desc Brings the tables of an old save to the newest version. Step 1 makes the first tables, each later one changes them; only those the file hasn't seen run, each in a
/// transaction. Never change a step that players have: add another one. The number is in the file (PRAGMA user_version)
/// @param {Real} db
/// @param {Array<Any>} steps SQL (one or more statements), or functions that get db and may return false
/// @returns {Real} the version now, or a negative SqliteError: NewerVersion if the file comes from a newer game
function sqlite_migrate(_db, _steps)
{
    var _version = sqlite_query_value(_db, "PRAGMA user_version"), _last = array_length(_steps);
    if (_version == undefined) return sqlite_last_error_code();
    if (_version > _last) return __sqlite_fail(SqliteError.NewerVersion, $"the database has version {_version}, this game knows {_last}");
    for (; _version < _last; _version++)
    {
        var _done = sqlite_transaction(_db, method({ step: _steps[_version], version: _version + 1 }, function(_db)
        {
            if (is_string(step)) { if (__sqlite_script(_db, step) < 0) return false; }
            else
            {
                __sqlite_fail(SqliteError.Ok, "");
                var _f = step, _answer = _f(_db);
                if (!is_undefined(_answer) && is_numeric(_answer) && !_answer)
                {
                    if (sqlite_last_error_code() == SqliteError.Ok) __sqlite_fail(SqliteError.Aborted, $"step {version} returned false");
                    return false;
                }
            }
            return __sqlite_script(_db, $"PRAGMA user_version = {version}") >= 0;
        }));
        if (!_done) return sqlite_last_error_code();
    }
    return _version;
}

/// @func sqlite_fts_query(text, [prefix])
/// @desc What a player typed, as a safe search for FTS5: iron sw becomes "iron" "sw"*, which finds "Iron sword". For ... WHERE items MATCH ?
/// @param {String} text
/// @param {Bool} [prefix] the last word may be unfinished
/// @returns {String} "" if there is no word: FTS5 refuses that, so don't search then
function sqlite_fts_query(_text, _prefix = true)
{
    _text = string_replace_all(string_replace_all(string_replace_all(string_replace_all(_text, "\"", " "), "\t", " "), "\n", " "), "\r", " ");
    var _words = string_split(_text, " ", true), _query = "";
    for (var _i = 0; _i < array_length(_words); _i++) _query += (_i > 0 ? " " : "") + "\"" + _words[_i] + "\"";
    return _query != "" && _prefix ? _query + "*" : _query;
}

/// @func sqlite_json_parse(text)
/// @desc json_parse for structs and arrays that were stored as values. In browsers it also repairs fields named layer, depth, speed or visible, which json_parse hides there
/// @param {String} text
/// @returns {Any} undefined if it isn't JSON
function sqlite_json_parse(_text)
{
    if (!is_string(_text)) return undefined;
    var _value;
    try { _value = json_parse(_text); }
    catch (_e)
    {
        __sqlite_fail(SqliteError.Mismatch, "this text is not JSON");
        return undefined;
    }
    if (os_browser != browser_not_a_browser) __sqlite_repair(_value);
    return _value;
}

/// @func sqlite_error_info()
/// @desc Everything about the last error
/// @returns {Struct} { code, name, message, extended, position, line, column, sql }
function sqlite_error_info()
{
    var _code = sqlite_last_error_code();
    return { code: _code, name: sqlite_error_name(_code), message: sqlite_last_error(), extended: sqlite_last_error_extended(),
        position: sqlite_last_error_position(), line: sqlite_last_error_line(), column: sqlite_last_error_column(), sql: sqlite_last_error_sql() };
}

// =====================================================================================================================
// Inside. docs/PACKED.md describes the bytes
// =====================================================================================================================

#macro __SQLITE_OUT 65536

/// @ignore
function __sqlite_state()
{
    static _state = undefined;
    if (_state == undefined)
    {
        _state = { params: buffer_create(1024, buffer_grow, 1), out: buffer_create(__SQLITE_OUT, buffer_fixed, 1), data: -1, size: 0, result: 0, changes: 0, last_id: 0 };
        // In browsers, strings are only read up to the used size, which the extension can't move
        if (os_browser != browser_not_a_browser) buffer_set_used_size(_state.out, __SQLITE_OUT);
    }
    return _state;
}

/// @ignore A string in a packed call: its length in bytes, then the string. Put into GMSQLite_API.gml by tools/patch_callbacks_web.py
function __sqlite_put_text(_buffer, _text)
{
    if (os_browser == browser_not_a_browser)
    {
        buffer_write(_buffer, buffer_u32, string_byte_length(_text));
        buffer_write(_buffer, buffer_string, _text);
        return;
    }
    // HTML5 writes 6 bytes for an emoji, and string_byte_length counts 4
    var _start = buffer_tell(_buffer);
    buffer_write(_buffer, buffer_u32, 0);
    buffer_write(_buffer, buffer_string, _text);
    buffer_poke(_buffer, _start, buffer_u32, buffer_tell(_buffer) - _start - 5);
}

/// @ignore One value
function __sqlite_write(_buffer, _value)
{
    if (is_string(_value)) { buffer_write(_buffer, buffer_u8, 4); buffer_write(_buffer, buffer_string, _value); return true; }
    if (is_int64(_value)) { buffer_write(_buffer, buffer_u8, 2); buffer_write(_buffer, buffer_u64, _value); return true; }
    if (is_undefined(_value)) { buffer_write(_buffer, buffer_u8, 0); return true; }
    if (is_numeric(_value)) { buffer_write(_buffer, buffer_u8, 1); buffer_write(_buffer, buffer_f64, _value); return true; }
    if (is_array(_value)) { buffer_write(_buffer, buffer_u8, 4); buffer_write(_buffer, buffer_string, json_stringify(_value)); return true; }
    if (is_struct(_value) && !is_method(_value))
    {
        if (is_instanceof(_value, SqliteBlob))
        {
            if (!buffer_exists(_value.buffer)) { __sqlite_fail(SqliteError.InvalidArgument, "the buffer of a SqliteBlob does not exist"); return false; }
            var _index = __sqlite_stage_blob(_value.buffer, _value.offset, _value.size);
            if (_index < 0) return false;
            buffer_write(_buffer, buffer_u8, 5);
            buffer_write(_buffer, buffer_u32, _index);
        }
        else if (is_instanceof(_value, SqliteReal)) { buffer_write(_buffer, buffer_u8, 3); buffer_write(_buffer, buffer_f64, _value.value); }
        else { buffer_write(_buffer, buffer_u8, 4); buffer_write(_buffer, buffer_string, json_stringify(_value)); }
        return true;
    }
    __sqlite_fail(SqliteError.InvalidArgument, "SQL has no place for a value of the type " + typeof(_value));
    return false;
}

/// @ignore The values of one run
function __sqlite_write_set(_buffer, _set)
{
    if (is_undefined(_set)) { buffer_write(_buffer, buffer_u8, 0); buffer_write(_buffer, buffer_u32, 0); return true; }
    if (is_array(_set))
    {
        var _n = array_length(_set);
        buffer_write(_buffer, buffer_u8, 1);
        buffer_write(_buffer, buffer_u32, _n);
        for (var _i = 0; _i < _n; _i++) if (!__sqlite_write(_buffer, _set[_i])) return false;
        return true;
    }
    if (is_struct(_set) && !is_method(_set) && !is_instanceof(_set, SqliteBlob) && !is_instanceof(_set, SqliteReal))
    {
        var _names = __sqlite_names(_set), _values = __sqlite_values(_set, _names), _count = array_length(_names);
        buffer_write(_buffer, buffer_u8, 2);
        buffer_write(_buffer, buffer_u32, _count);
        for (var _i = 0; _i < _count; _i++)
        {
            buffer_write(_buffer, buffer_string, _names[_i]);
            if (!__sqlite_write(_buffer, _values[_i])) return false;
        }
        return true;
    }
    buffer_write(_buffer, buffer_u8, 1);
    buffer_write(_buffer, buffer_u32, 1);
    return __sqlite_write(_buffer, _set);
}

/// @ignore
function __sqlite_pack(_params, _many)
{
    var _state = __sqlite_state(), _b = _state.params, _good = true;
    if (buffer_get_size(_b) > 65536) // many values once must not cost memory for ever, nor time: on HTML5 each call copies the whole buffer
    {
        buffer_delete(_b);
        _b = buffer_create(1024, buffer_grow, 1);
        _state.params = _b;
    }
    buffer_seek(_b, buffer_seek_start, 0);
    __sqlite_clear_stage();
    if (_many)
    {
        if (!is_array(_params)) { __sqlite_fail(SqliteError.InvalidArgument, "the sets of values must be an array"); return false; }
        var _n = array_length(_params);
        buffer_write(_b, buffer_u32, _n);
        for (var _i = 0; _i < _n && _good; _i++) _good = __sqlite_write_set(_b, is_undefined(_params[_i]) ? [undefined] : _params[_i]);
    }
    else
    {
        buffer_write(_b, buffer_u32, 1);
        _good = __sqlite_write_set(_b, _params);
    }
    if (!_good) __sqlite_clear_stage();
    return _good;
}

/// @ignore Runs SQL. After true, one of the __sqlite_take functions has to follow
function __sqlite_execute(_db, _sql, _params, _many = false)
{
    if (!__sqlite_pack(_params, _many)) return false;
    var _state = __sqlite_state(), _out = _state.out;
    var _code = __sqlite_run(_db, _sql, _state.params, _out);
    if (_code != 0) return false;
    buffer_seek(_out, buffer_seek_start, 4);
    _state.changes = buffer_read(_out, buffer_f64);
    _state.last_id = buffer_read(_out, buffer_f64);
    _state.result = buffer_read(_out, buffer_f64);
    _state.size = buffer_read(_out, buffer_u32);
    _state.data = _out;
    if (_state.size > __SQLITE_OUT - 32) __sqlite_fetch(_state);
    return true;
}

/// @ignore The rows of a result that waits in C++
function __sqlite_fetch(_state)
{
    _state.data = buffer_create(max(1, _state.size), buffer_fixed, 1);
    __sqlite_result_read(_state.result, 0, _state.data, 0);
    if (os_browser != browser_not_a_browser) buffer_set_used_size(_state.data, _state.size);
    buffer_seek(_state.data, buffer_seek_start, 0);
}

/// @ignore
function __sqlite_take_end(_state)
{
    if (_state.data != _state.out) buffer_delete(_state.data);
    if (_state.result > 0) __sqlite_result_free(_state.result);
    _state.data = -1;
    _state.result = 0;
}

/// @ignore
function __sqlite_take_changes() { var _state = __sqlite_state(); __sqlite_take_end(_state); return _state.changes; }

/// @ignore
function __sqlite_take_last_id() { var _state = __sqlite_state(); __sqlite_take_end(_state); return _state.last_id; }

/// @ignore Reads one value
function __sqlite_read(_buffer, _result)
{
    switch (buffer_read(_buffer, buffer_u8))
    {
        case 1: case 3: return buffer_read(_buffer, buffer_f64);
        case 4: return buffer_read(_buffer, buffer_string);
        case 2: return buffer_read(_buffer, buffer_u64);
        case 5:
            var _size = real(buffer_read(_buffer, buffer_u32)), _index = buffer_read(_buffer, buffer_u32), _bytes = buffer_create(max(1, _size), buffer_fixed, 1);
            if (_size > 0) __sqlite_result_blob(_result, _index, _bytes, 0);
            if (os_browser != browser_not_a_browser) buffer_set_used_size(_bytes, _size);
            return new SqliteBlob(_bytes, 0, _size);
    }
    return undefined;
}

/// @ignore Rows as structs
function __sqlite_take_rows(_limit = infinity)
{
    var _state = __sqlite_state(), _b = _state.data, _result = _state.result, _rows = [];
    if (_state.size > 0)
    {
        var _columns = buffer_read(_b, buffer_u32), _names = array_create(_columns);
        for (var _i = 0; _i < _columns; _i++) _names[_i] = buffer_read(_b, buffer_string);
        var _n = min(_limit, buffer_read(_b, buffer_u32)), _web = os_browser != browser_not_a_browser;
        _rows = array_create(_n);
        for (var _r = 0; _r < _n; _r++)
        {
            var _row = {};
            if (_web) for (var _i = 0; _i < _columns; _i++) { var _v = __sqlite_read(_b, _result); __sqlite_set(_row, _names[_i], _v); }
            else for (var _i = 0; _i < _columns; _i++)
            {
                // The most common types without a call of another function
                switch (buffer_read(_b, buffer_u8))
                {
                    case 1: case 3: _row[$ _names[_i]] = buffer_read(_b, buffer_f64); break;
                    case 4: _row[$ _names[_i]] = buffer_read(_b, buffer_string); break;
                    case 0: _row[$ _names[_i]] = undefined; break;
                    default: buffer_seek(_b, buffer_seek_relative, -1); _row[$ _names[_i]] = __sqlite_read(_b, _result);
                }
            }
            _rows[_r] = _row;
        }
    }
    __sqlite_take_end(_state);
    return _rows;
}

/// @ignore Rows as arrays
function __sqlite_take_table(_limit = infinity)
{
    var _state = __sqlite_state(), _b = _state.data, _result = _state.result, _table = { columns: [], rows: [] };
    if (_state.size > 0)
    {
        var _columns = buffer_read(_b, buffer_u32), _names = array_create(_columns);
        for (var _i = 0; _i < _columns; _i++) _names[_i] = buffer_read(_b, buffer_string);
        var _n = min(_limit, buffer_read(_b, buffer_u32)), _rows = array_create(_n);
        for (var _r = 0; _r < _n; _r++)
        {
            var _row = array_create(_columns);
            for (var _i = 0; _i < _columns; _i++) _row[_i] = __sqlite_read(_b, _result);
            _rows[_r] = _row;
        }
        _table.columns = _names;
        _table.rows = _rows;
    }
    __sqlite_take_end(_state);
    return _table;
}

/// @ignore Jobs: kind as in __sqlite_run_async
function __sqlite_start(_db, _sql, _params, _many, _kind, _callback, _rows)
{
    var _context = { callback: _callback, rows: _rows };
    if (!__sqlite_pack(_params, _many))
    {
        // It fails before C++ knows about it: the callback comes in the next step, as always
        _context.info = __sqlite_job_info(0, sqlite_last_error_code(), 0, 0, 0, sqlite_last_error(), 0, 0, 0, 0);
        call_later(1, time_source_units_frames, method(_context, function() { if (callback != undefined) { var _f = callback; if (rows) _f(undefined, info); else _f(info); } }));
        return 0;
    }
    return __sqlite_run_async(_db, _sql, __sqlite_state().params, _kind, method(_context, function(_job, _code, _result, _changes, _last_id, _milliseconds, _message, _extended, _position, _line, _column)
    {
        var _info = __sqlite_job_info(_job, _code, _changes, _last_id, _milliseconds, _message, _extended, _position, _line, _column), _f = callback;
        if (_result > 0 && (!rows || _f == undefined)) __sqlite_result_free(_result);
        if (_f == undefined) return;
        if (!rows) { _f(_info); return; }
        if (_code != 0) { _f(undefined, _info); return; }
        var _all = [];
        if (_result > 0)
        {
            var _state = __sqlite_state();
            _state.result = _result;
            _state.size = __sqlite_result_size(_result);
            if (_state.size > 0)
            {
                __sqlite_fetch(_state);
                _all = __sqlite_take_rows();
            }
            else _state.result = 0; // the database module was shut down meanwhile
        }
        _f(_all, _info);
    }));
}

/// @ignore
function __sqlite_job_info(_job, _code, _changes, _last_id, _milliseconds, _message, _extended, _position, _line, _column)
{
    return { job: _job, code: _code, message: _message, changes: _changes, last_id: _last_id, milliseconds: _milliseconds, extended: _extended, position: _position, line: _line, column: _column };
}

/// @ignore "INSERT INTO t(a,b) VALUES(?,?)"
function __sqlite_insert_sql(_table, _names)
{
    var _n = array_length(_names), _columns = "", _marks = "";
    if (_n == 0) return "INSERT INTO " + sqlite_quote_name(_table) + " DEFAULT VALUES";
    for (var _i = 0; _i < _n; _i++)
    {
        _columns += (_i > 0 ? "," : "") + sqlite_quote_name(_names[_i]);
        _marks += _i > 0 ? ",?" : "?";
    }
    return "INSERT INTO " + sqlite_quote_name(_table) + "(" + _columns + ") VALUES(" + _marks + ")";
}

/// @ignore Sorted, so that equal structs give equal SQL, which is prepared only once
function __sqlite_names(_struct)
{
    var _names = variable_struct_get_names(_struct);
    array_sort(_names, true);
    return _names;
}

/// @ignore
function __sqlite_values(_struct, _names)
{
    var _n = array_length(_names), _values = array_create(_n), _web = os_browser != browser_not_a_browser;
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = variable_struct_get(_struct, _names[_i]);
        _values[_i] = _web && is_undefined(_v) ? __sqlite_field(_struct, _names[_i]) : _v;
    }
    return _values;
}

// --- Browsers hide some fields. GameMaker's HTML5 runner keeps names of built-in variables elsewhere: `id` can't be written with
// [$ ] or struct_set (only with a dot), `visible` can't be read with them after a dot wrote it, and those of json_parse neither

/// @ignore
function __sqlite_set(_struct, _name, _value)
{
    if (os_browser == browser_not_a_browser) _struct[$ _name] = _value;
    else if (_name == "id") _struct.id = _value;
    else if (_name == "visible") _struct.visible = _value;
    else _struct[$ _name] = _value;
}

/// @ignore struct_foreach finds every field
function __sqlite_field(_struct, _name)
{
    var _search = { wanted: _name, found: undefined };
    struct_foreach(_struct, method(_search, function(_n, _v) { if (_n == wanted) found = _v; }));
    return _search.found;
}

/// @ignore Stores hidden fields of json_parse again
function __sqlite_repair(_value)
{
    if (is_array(_value))
    {
        for (var _i = 0, _n = array_length(_value); _i < _n; _i++) __sqlite_repair(_value[_i]);
        return;
    }
    if (!is_struct(_value)) return;
    var _names = variable_struct_get_names(_value);
    for (var _i = 0, _n = array_length(_names); _i < _n; _i++)
    {
        var _name = _names[_i], _v = variable_struct_get(_value, _name);
        if (is_undefined(_v))
        {
            _v = __sqlite_field(_value, _name);
            variable_struct_remove(_value, _name);
            __sqlite_set(_value, _name, _v);
        }
        __sqlite_repair(_v);
    }
}

/// @ignore How a value comes back: 0 as SQL gives it, 1 JSON, 2 bool, 3 int64
function __sqlite_kv_kind(_value)
{
    if (is_bool(_value)) return 2;
    if (is_int64(_value)) return 3;
    if (is_array(_value)) return 1;
    return is_struct(_value) && !is_instanceof(_value, SqliteBlob) && !is_instanceof(_value, SqliteReal) ? 1 : 0;
}

/// @ignore
function __sqlite_kv_missing() { return sqlite_last_error_code() == SqliteError.Error && string_pos("no such table: gmsqlite_kv", sqlite_last_error()) > 0; }

/// @ignore
function __sqlite_kv_create(_db) { return __sqlite_script(_db, "CREATE TABLE IF NOT EXISTS gmsqlite_kv(key TEXT PRIMARY KEY, value, kind INTEGER) WITHOUT ROWID") >= 0; }

// At the start of the game: where plain names lead to, and in a browser the moment when reading the stored databases begins
__sqlite_set_folders(game_save_id, working_directory, game_project_name);
