/**
 * @function_partial sqlite_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sqlite_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sqlite_on_ready
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_get_info
 * @returns {Struct.SqliteInfo}
 * @function_end
 */

/**
 * @function_partial sqlite_get_storage
 * @returns {Struct.SqliteStorageInfo}
 * @function_end
 */

/**
 * @function_partial sqlite_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_set_folders
 * @param {String} save_area
 * @param {String} included
 * @param {String} game
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_extended
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_position
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_line
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_error_sql
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __sqlite_fail
 * @param {Real} code
 * @param {String} message
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_error_name
 * @param {Real} code
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __sqlite_open
 * @param {String} name
 * @param {Real} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_open_included
 * @param {String} name
 * @param {Real} mode
 * @param {Buffer} buffer
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_open_memory
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_open_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_close
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_is_open
 * @param {Real} db
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sqlite_get_path
 * @param {Real} db
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sqlite_set_option
 * @param {Real} db
 * @param {Real} option
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_get_option
 * @param {Real} db
 * @param {Real} option
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_file_exists
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sqlite_file_delete
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_flush
 * @param {Real} db
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_backup
 * @param {Real} db
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_restore
 * @param {Real} db
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_check
 * @param {Real} db
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __sqlite_serialize
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_begin
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_commit
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_rollback
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_undo
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_transaction_depth
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_changes
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_last_insert_id
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_script
 * @param {Real} db
 * @param {String} sql
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_run
 * @param {Real} db
 * @param {String} sql
 * @param {Buffer} params
 * @param {Buffer} out
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_stage_blob
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_clear_stage
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_result_size
 * @param {Real} result
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_result_read
 * @param {Real} result
 * @param {Real} from
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_result_blob
 * @param {Real} result
 * @param {Real} index
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_result_free
 * @param {Real} result
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __sqlite_run_async
 * @param {Real} db
 * @param {String} sql
 * @param {Buffer} params
 * @param {Real} kind
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_jobs
 * @param {Real} db
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_prepare
 * @param {Real} db
 * @param {String} sql
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_finalize
 * @param {Real} statement
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_step
 * @param {Real} statement
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_reset
 * @param {Real} statement
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_count
 * @param {Real} statement
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_index
 * @param {Real} statement
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_number
 * @param {Real} statement
 * @param {Real} index
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_real
 * @param {Real} statement
 * @param {Real} index
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_int64
 * @param {Real} statement
 * @param {Real} index
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_text
 * @param {Real} statement
 * @param {Real} index
 * @param {String} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_null
 * @param {Real} statement
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_bind_blob
 * @param {Real} statement
 * @param {Real} index
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_count
 * @param {Real} statement
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_name
 * @param {Real} statement
 * @param {Real} column
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sqlite_column_type
 * @param {Real} statement
 * @param {Real} column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_number
 * @param {Real} statement
 * @param {Real} column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_int64
 * @param {Real} statement
 * @param {Real} column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_text
 * @param {Real} statement
 * @param {Real} column
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sqlite_column_size
 * @param {Real} statement
 * @param {Real} column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_column_blob
 * @param {Real} statement
 * @param {Real} column
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_blob_size
 * @param {Real} db
 * @param {String} table
 * @param {String} column
 * @param {Real} rowid
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_blob_read
 * @param {Real} db
 * @param {String} table
 * @param {String} column
 * @param {Real} rowid
 * @param {Real} from
 * @param {Real} size
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sqlite_blob_write
 * @param {Real} db
 * @param {String} table
 * @param {String} column
 * @param {Real} rowid
 * @param {Real} from
 * @param {Real} size
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial SqliteInfo
 * @member {Real} databases
 * @member {Real} statements
 * @member {Real} results
 * @member {Real} jobs
 * @member {Bool} gmjobs
 * @struct_end
 */

/**
 * @struct_partial SqliteStorageInfo
 * @member {Real} state
 * @member {Bool} saving
 * @member {Real} error
 * @member {Real} bytes
 * @struct_end
 */

/**
 * @enum_partial SqliteError
 * @member Ok
 * @member Error
 * @member Internal
 * @member Permission
 * @member Aborted
 * @member Busy
 * @member Locked
 * @member OutOfMemory
 * @member ReadOnly
 * @member Interrupted
 * @member InputOutput
 * @member Corrupt
 * @member NotFound
 * @member Full
 * @member CannotOpen
 * @member Protocol
 * @member SchemaChanged
 * @member TooBig
 * @member Constraint
 * @member Mismatch
 * @member Misuse
 * @member OutOfRange
 * @member NotADatabase
 * @member InvalidHandle
 * @member InvalidArgument
 * @member MissingValue
 * @member NotReady
 * @member Cancelled
 * @member TimeLimit
 * @member BufferTooSmall
 * @member NewerVersion
 * @member StorageConflict
 * @enum_end
 */

/**
 * @enum_partial SqliteOpen
 * @member Create
 * @member Existing
 * @member ReadOnly
 * @member Included
 * @enum_end
 */

/**
 * @enum_partial SqliteOption
 * @member Journal
 * @member Safety
 * @member BusyTimeout
 * @member TimeLimit
 * @member ForeignKeys
 * @member Integers
 * @member CacheSize
 * @enum_end
 */

/**
 * @enum_partial SqliteJournal
 * @member Wal
 * @member Delete
 * @member Memory
 * @enum_end
 */

/**
 * @enum_partial SqliteSafety
 * @member Fast
 * @member Normal
 * @member Full
 * @enum_end
 */

/**
 * @enum_partial SqliteIntegers
 * @member Number
 * @member Int64
 * @enum_end
 */

/**
 * @enum_partial SqliteType
 * @member Null
 * @member Integer
 * @member Real
 * @member Text
 * @member Blob
 * @enum_end
 */

/**
 * @enum_partial SqliteStorage
 * @member Files
 * @member Loading
 * @member Browser
 * @member MemoryOnly
 * @enum_end
 */

