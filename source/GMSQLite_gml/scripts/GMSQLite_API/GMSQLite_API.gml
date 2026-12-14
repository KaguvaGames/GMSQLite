// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SqliteError
{
    Ok = 0,
    Error = -1,
    Internal = -2,
    Permission = -3,
    Aborted = -4,
    Busy = -5,
    Locked = -6,
    OutOfMemory = -7,
    ReadOnly = -8,
    Interrupted = -9,
    InputOutput = -10,
    Corrupt = -11,
    NotFound = -12,
    Full = -13,
    CannotOpen = -14,
    Protocol = -15,
    SchemaChanged = -17,
    TooBig = -18,
    Constraint = -19,
    Mismatch = -20,
    Misuse = -21,
    OutOfRange = -25,
    NotADatabase = -26,
    InvalidHandle = -100,
    InvalidArgument = -101,
    MissingValue = -102,
    NotReady = -103,
    Cancelled = -104,
    TimeLimit = -105,
    BufferTooSmall = -106,
    NewerVersion = -107,
    StorageConflict = -108
}

enum SqliteOpen
{
    Create = 0,
    Existing = 1,
    ReadOnly = 2,
    Included = 3
}

enum SqliteOption
{
    Journal = 0,
    Safety = 1,
    BusyTimeout = 2,
    TimeLimit = 3,
    ForeignKeys = 4,
    Integers = 5,
    CacheSize = 6
}

enum SqliteJournal
{
    Wal = 0,
    Delete = 1,
    Memory = 2
}

enum SqliteSafety
{
    Fast = 0,
    Normal = 1,
    Full = 2
}

enum SqliteIntegers
{
    Number = 0,
    Int64 = 1
}

enum SqliteType
{
    Null = 0,
    Integer = 1,
    Real = 2,
    Text = 3,
    Blob = 4
}

enum SqliteStorage
{
    Files = 0,
    Loading = 1,
    Browser = 2,
    MemoryOnly = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SqliteInfo}
 */
function SqliteInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 817904581;

    self.databases = undefined;
    self.statements = undefined;
    self.results = undefined;
    self.jobs = undefined;
    self.gmjobs = undefined;

}

/**
 * @returns {Struct.SqliteStorageInfo}
 */
function SqliteStorageInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3710084790;

    self.state = undefined;
    self.saving = undefined;
    self.error = undefined;
    self.bytes = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SqliteInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SqliteInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SqliteInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: databases, type: Float64
        if (!is_numeric(self.databases)) show_error($"{_where} :: self.databases expected number", true);
        buffer_write(_buffer, buffer_f64, self.databases);

        // field: statements, type: Float64
        if (!is_numeric(self.statements)) show_error($"{_where} :: self.statements expected number", true);
        buffer_write(_buffer, buffer_f64, self.statements);

        // field: results, type: Float64
        if (!is_numeric(self.results)) show_error($"{_where} :: self.results expected number", true);
        buffer_write(_buffer, buffer_f64, self.results);

        // field: jobs, type: Float64
        if (!is_numeric(self.jobs)) show_error($"{_where} :: self.jobs expected number", true);
        buffer_write(_buffer, buffer_f64, self.jobs);

        // field: gmjobs, type: Bool
        if (!is_bool(self.gmjobs)) show_error($"{_where} :: self.gmjobs expected bool", true);
        buffer_write(_buffer, buffer_bool, self.gmjobs);

    }
}

/**
 * @func __SqliteInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SqliteInfo}
 * @ignore
 */
function __SqliteInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SqliteInfo();
    with (_inst)
    {
        // field: databases, type: Float64
        self.databases = buffer_read(_buffer, buffer_f64);

        // field: statements, type: Float64
        self.statements = buffer_read(_buffer, buffer_f64);

        // field: results, type: Float64
        self.results = buffer_read(_buffer, buffer_f64);

        // field: jobs, type: Float64
        self.jobs = buffer_read(_buffer, buffer_f64);

        // field: gmjobs, type: Bool
        self.gmjobs = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __SqliteStorageInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SqliteStorageInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SqliteStorageInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: saving, type: Bool
        if (!is_bool(self.saving)) show_error($"{_where} :: self.saving expected bool", true);
        buffer_write(_buffer, buffer_bool, self.saving);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

    }
}

/**
 * @func __SqliteStorageInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SqliteStorageInfo}
 * @ignore
 */
function __SqliteStorageInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SqliteStorageInfo();
    with (_inst)
    {
        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: saving, type: Bool
        self.saving = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function sqlite_get_version (no wrapper is required)


// Skipping function sqlite_is_ready (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function sqlite_on_ready(_callback)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSQLite_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sqlite_on_ready(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @returns {Struct.SqliteInfo}
 */
function sqlite_get_info()
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sqlite_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __SqliteInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.SqliteStorageInfo}
 */
function sqlite_get_storage()
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sqlite_get_storage(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __SqliteStorageInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function sqlite_shutdown (no wrapper is required)


// Skipping function __sqlite_set_folders (no wrapper is required)


// Skipping function sqlite_last_error_code (no wrapper is required)


// Skipping function sqlite_last_error (no wrapper is required)


// Skipping function sqlite_last_error_extended (no wrapper is required)


// Skipping function sqlite_last_error_position (no wrapper is required)


// Skipping function sqlite_last_error_line (no wrapper is required)


// Skipping function sqlite_last_error_column (no wrapper is required)


// Skipping function sqlite_last_error_sql (no wrapper is required)


// Skipping function __sqlite_fail (no wrapper is required)


// Skipping function sqlite_error_name (no wrapper is required)


// Skipping function __sqlite_open (no wrapper is required)


/**
 * @param {String} _name
 * @param {Real} _mode
 * @param {Id.Buffer} _buffer
 * @param {Real} _size
 * @returns {Real}
 */
function __sqlite_open_included(_name, _mode, _buffer, _size)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    __sqlite_put_text(__args_buffer__, _name);

    // param: _mode, type: Int32
    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____sqlite_open_included(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_open_memory (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sqlite_open_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __sqlite_open_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_close (no wrapper is required)


// Skipping function sqlite_is_open (no wrapper is required)


// Skipping function sqlite_get_path (no wrapper is required)


// Skipping function sqlite_set_option (no wrapper is required)


// Skipping function sqlite_get_option (no wrapper is required)


// Skipping function sqlite_file_exists (no wrapper is required)


// Skipping function sqlite_file_delete (no wrapper is required)


/**
 * @param {Real} _db
 * @param {Function} _callback
 * @returns {Real}
 */
function sqlite_flush(_db, _callback)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSQLite_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Float64
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _db);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __sqlite_flush(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_backup (no wrapper is required)


// Skipping function sqlite_restore (no wrapper is required)


// Skipping function sqlite_check (no wrapper is required)


// Skipping function __sqlite_serialize (no wrapper is required)


// Skipping function sqlite_begin (no wrapper is required)


// Skipping function sqlite_commit (no wrapper is required)


// Skipping function sqlite_rollback (no wrapper is required)


// Skipping function __sqlite_undo (no wrapper is required)


// Skipping function sqlite_transaction_depth (no wrapper is required)


// Skipping function sqlite_changes (no wrapper is required)


// Skipping function sqlite_last_insert_id (no wrapper is required)


// Skipping function __sqlite_script (no wrapper is required)


/**
 * @param {Real} _db
 * @param {String} _sql
 * @param {Id.Buffer} _params
 * @param {Id.Buffer} _out
 * @returns {Real}
 */
function __sqlite_run(_db, _sql, _params, _out)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Float64
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _db);

    // param: _sql, type: String
    if (!is_string(_sql)) show_error($"{_GMFUNCTION_} :: _sql expected string", true);
    __sqlite_put_text(__args_buffer__, _sql);

    // param: _params, type: Buffer
    if (!buffer_exists(_params)) show_error($"{_GMFUNCTION_} :: _params expected Id.Buffer", true);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);

    __GMSQLite_queue_buffer(buffer_get_address(_params), buffer_get_size(_params));
    __GMSQLite_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));
    var __return_value__ = ____sqlite_run(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __sqlite_stage_blob(_buffer, _offset, _size)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____sqlite_stage_blob(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __sqlite_clear_stage (no wrapper is required)


// Skipping function __sqlite_result_size (no wrapper is required)


/**
 * @param {Real} _result
 * @param {Real} _from
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function __sqlite_result_read(_result, _from, _buffer, _offset)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _result, type: Float64
    if (!is_numeric(_result)) show_error($"{_GMFUNCTION_} :: _result expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _result);

    // param: _from, type: Float64
    if (!is_numeric(_from)) show_error($"{_GMFUNCTION_} :: _from expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _from);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____sqlite_result_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _result
 * @param {Real} _index
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function __sqlite_result_blob(_result, _index, _buffer, _offset)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _result, type: Float64
    if (!is_numeric(_result)) show_error($"{_GMFUNCTION_} :: _result expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _result);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____sqlite_result_blob(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __sqlite_result_free (no wrapper is required)


/**
 * @param {Real} _db
 * @param {String} _sql
 * @param {Id.Buffer} _params
 * @param {Real} _kind
 * @param {Function} _callback
 * @returns {Real}
 */
function __sqlite_run_async(_db, _sql, _params, _kind, _callback)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSQLite_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Float64
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _db);

    // param: _sql, type: String
    if (!is_string(_sql)) show_error($"{_GMFUNCTION_} :: _sql expected string", true);
    __sqlite_put_text(__args_buffer__, _sql);

    // param: _params, type: Buffer
    if (!buffer_exists(_params)) show_error($"{_GMFUNCTION_} :: _params expected Id.Buffer", true);

    // param: _kind, type: Int32
    if (!is_numeric(_kind)) show_error($"{_GMFUNCTION_} :: _kind expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _kind);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMSQLite_queue_buffer(buffer_get_address(_params), buffer_get_size(_params));
    var __return_value__ = ____sqlite_run_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_cancel (no wrapper is required)


// Skipping function sqlite_jobs (no wrapper is required)


// Skipping function sqlite_prepare (no wrapper is required)


// Skipping function sqlite_finalize (no wrapper is required)


// Skipping function sqlite_step (no wrapper is required)


// Skipping function sqlite_reset (no wrapper is required)


// Skipping function sqlite_bind_count (no wrapper is required)


// Skipping function sqlite_bind_index (no wrapper is required)


// Skipping function sqlite_bind_number (no wrapper is required)


// Skipping function sqlite_bind_real (no wrapper is required)


/**
 * @param {Real} _statement
 * @param {Real} _index
 * @param {Real} _value
 * @returns {Real}
 */
function sqlite_bind_int64(_statement, _index, _value)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _statement, type: Float64
    if (!is_numeric(_statement)) show_error($"{_GMFUNCTION_} :: _statement expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _statement);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _value, type: UInt64
    if (!is_numeric(_value)) show_error($"{_GMFUNCTION_} :: _value expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _value);

    var __return_value__ = __sqlite_bind_int64(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_bind_text (no wrapper is required)


// Skipping function sqlite_bind_null (no wrapper is required)


/**
 * @param {Real} _statement
 * @param {Real} _index
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sqlite_bind_blob(_statement, _index, _buffer, _offset, _size)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _statement, type: Float64
    if (!is_numeric(_statement)) show_error($"{_GMFUNCTION_} :: _statement expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _statement);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __sqlite_bind_blob(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_column_count (no wrapper is required)


// Skipping function sqlite_column_name (no wrapper is required)


// Skipping function sqlite_column_type (no wrapper is required)


// Skipping function sqlite_column_number (no wrapper is required)


/**
 * @param {Real} _statement
 * @param {Real} _column
 * @returns {Real}
 */
function sqlite_column_int64(_statement, _column)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sqlite_column_int64(_statement, _column, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

// Skipping function sqlite_column_text (no wrapper is required)


// Skipping function sqlite_column_size (no wrapper is required)


/**
 * @param {Real} _statement
 * @param {Real} _column
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function sqlite_column_blob(_statement, _column, _buffer, _offset)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _statement, type: Float64
    if (!is_numeric(_statement)) show_error($"{_GMFUNCTION_} :: _statement expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _statement);

    // param: _column, type: Int32
    if (!is_numeric(_column)) show_error($"{_GMFUNCTION_} :: _column expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _column);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __sqlite_column_blob(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sqlite_blob_size (no wrapper is required)


/**
 * @param {Real} _db
 * @param {String} _table
 * @param {String} _column
 * @param {Real} _rowid
 * @param {Real} _from
 * @param {Real} _size
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function sqlite_blob_read(_db, _table, _column, _rowid, _from, _size, _buffer, _offset)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Float64
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _db);

    // param: _table, type: String
    if (!is_string(_table)) show_error($"{_GMFUNCTION_} :: _table expected string", true);
    __sqlite_put_text(__args_buffer__, _table);

    // param: _column, type: String
    if (!is_string(_column)) show_error($"{_GMFUNCTION_} :: _column expected string", true);
    __sqlite_put_text(__args_buffer__, _column);

    // param: _rowid, type: Float64
    if (!is_numeric(_rowid)) show_error($"{_GMFUNCTION_} :: _rowid expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rowid);

    // param: _from, type: Float64
    if (!is_numeric(_from)) show_error($"{_GMFUNCTION_} :: _from expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _from);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __sqlite_blob_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _db
 * @param {String} _table
 * @param {String} _column
 * @param {Real} _rowid
 * @param {Real} _from
 * @param {Real} _size
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function sqlite_blob_write(_db, _table, _column, _rowid, _from, _size, _buffer, _offset)
{
    var __available__ = __GMSQLite_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _db, type: Float64
    if (!is_numeric(_db)) show_error($"{_GMFUNCTION_} :: _db expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _db);

    // param: _table, type: String
    if (!is_string(_table)) show_error($"{_GMFUNCTION_} :: _table expected string", true);
    __sqlite_put_text(__args_buffer__, _table);

    // param: _column, type: String
    if (!is_string(_column)) show_error($"{_GMFUNCTION_} :: _column expected string", true);
    __sqlite_put_text(__args_buffer__, _column);

    // param: _rowid, type: Float64
    if (!is_numeric(_rowid)) show_error($"{_GMFUNCTION_} :: _rowid expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rowid);

    // param: _from, type: Float64
    if (!is_numeric(_from)) show_error($"{_GMFUNCTION_} :: _from expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _from);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSQLite_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __sqlite_blob_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMSQLite_get_decoders()
{
    static __decoders__ = [
        __SqliteInfo_decode,
        __SqliteStorageInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMSQLite_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMSQLite_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMSQLite_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMSQLite_is_available()
{
    static __available__ = extension_exists("GMSQLite");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SqliteError, SqliteOpen, SqliteOption, SqliteJournal, SqliteSafety, SqliteIntegers, SqliteType, SqliteStorage, SqliteInfo, SqliteStorageInfo, sqlite_on_ready, sqlite_get_info, sqlite_get_storage, __sqlite_open_included, sqlite_open_buffer, sqlite_flush, __sqlite_run, __sqlite_stage_blob, __sqlite_result_read, __sqlite_result_blob, __sqlite_run_async, sqlite_bind_int64, sqlite_bind_blob, sqlite_column_int64, sqlite_column_blob, sqlite_blob_read, sqlite_blob_write
