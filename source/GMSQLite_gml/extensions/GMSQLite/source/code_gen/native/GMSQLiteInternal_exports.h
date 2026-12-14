// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSQLite_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSQLite_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__sqlite_get_version();
GMEXPORT double __EXT_NATIVE__sqlite_is_ready();
GMEXPORT double __EXT_NATIVE__sqlite_on_ready(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_get_storage(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_shutdown();
GMEXPORT double __EXT_NATIVE____sqlite_set_folders(char* save_area, char* included, char* game);
GMEXPORT double __EXT_NATIVE__sqlite_last_error_code();
GMEXPORT char* __EXT_NATIVE__sqlite_last_error();
GMEXPORT double __EXT_NATIVE__sqlite_last_error_extended();
GMEXPORT double __EXT_NATIVE__sqlite_last_error_position();
GMEXPORT double __EXT_NATIVE__sqlite_last_error_line();
GMEXPORT double __EXT_NATIVE__sqlite_last_error_column();
GMEXPORT char* __EXT_NATIVE__sqlite_last_error_sql();
GMEXPORT double __EXT_NATIVE____sqlite_fail(double code, char* message);
GMEXPORT char* __EXT_NATIVE__sqlite_error_name(double code);
GMEXPORT double __EXT_NATIVE____sqlite_open(char* name, double mode);
GMEXPORT double __EXT_NATIVE____sqlite_open_included(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_open_memory();
GMEXPORT double __EXT_NATIVE__sqlite_open_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_close(double db);
GMEXPORT double __EXT_NATIVE__sqlite_is_open(double db);
GMEXPORT char* __EXT_NATIVE__sqlite_get_path(double db);
GMEXPORT double __EXT_NATIVE__sqlite_set_option(double db, double option, double value);
GMEXPORT double __EXT_NATIVE__sqlite_get_option(double db, double option);
GMEXPORT double __EXT_NATIVE__sqlite_file_exists(char* name);
GMEXPORT double __EXT_NATIVE__sqlite_file_delete(char* name);
GMEXPORT double __EXT_NATIVE__sqlite_flush(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_backup(double db, char* name);
GMEXPORT double __EXT_NATIVE__sqlite_restore(double db, char* name);
GMEXPORT char* __EXT_NATIVE__sqlite_check(double db);
GMEXPORT double __EXT_NATIVE____sqlite_serialize(double db);
GMEXPORT double __EXT_NATIVE__sqlite_begin(double db);
GMEXPORT double __EXT_NATIVE__sqlite_commit(double db);
GMEXPORT double __EXT_NATIVE__sqlite_rollback(double db);
GMEXPORT double __EXT_NATIVE____sqlite_undo(double db);
GMEXPORT double __EXT_NATIVE__sqlite_transaction_depth(double db);
GMEXPORT double __EXT_NATIVE__sqlite_changes(double db);
GMEXPORT double __EXT_NATIVE__sqlite_last_insert_id(double db);
GMEXPORT double __EXT_NATIVE____sqlite_script(double db, char* sql);
GMEXPORT double __EXT_NATIVE____sqlite_run(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____sqlite_stage_blob(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____sqlite_clear_stage();
GMEXPORT double __EXT_NATIVE____sqlite_result_size(double result);
GMEXPORT double __EXT_NATIVE____sqlite_result_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____sqlite_result_blob(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____sqlite_result_free(double result);
GMEXPORT double __EXT_NATIVE____sqlite_run_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_cancel(double job);
GMEXPORT double __EXT_NATIVE__sqlite_jobs(double db);
GMEXPORT double __EXT_NATIVE__sqlite_prepare(double db, char* sql);
GMEXPORT double __EXT_NATIVE__sqlite_finalize(double statement);
GMEXPORT double __EXT_NATIVE__sqlite_step(double statement);
GMEXPORT double __EXT_NATIVE__sqlite_reset(double statement);
GMEXPORT double __EXT_NATIVE__sqlite_bind_count(double statement);
GMEXPORT double __EXT_NATIVE__sqlite_bind_index(double statement, char* name);
GMEXPORT double __EXT_NATIVE__sqlite_bind_number(double statement, double index, double value);
GMEXPORT double __EXT_NATIVE__sqlite_bind_real(double statement, double index, double value);
GMEXPORT double __EXT_NATIVE__sqlite_bind_int64(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_bind_text(double statement, double index, char* value);
GMEXPORT double __EXT_NATIVE__sqlite_bind_null(double statement, double index);
GMEXPORT double __EXT_NATIVE__sqlite_bind_blob(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_column_count(double statement);
GMEXPORT char* __EXT_NATIVE__sqlite_column_name(double statement, double column);
GMEXPORT double __EXT_NATIVE__sqlite_column_type(double statement, double column);
GMEXPORT double __EXT_NATIVE__sqlite_column_number(double statement, double column);
GMEXPORT double __EXT_NATIVE__sqlite_column_int64(double statement, double column, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__sqlite_column_text(double statement, double column);
GMEXPORT double __EXT_NATIVE__sqlite_column_size(double statement, double column);
GMEXPORT double __EXT_NATIVE__sqlite_column_blob(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_blob_size(double db, char* table, char* column, double rowid);
GMEXPORT double __EXT_NATIVE__sqlite_blob_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sqlite_blob_write(char* __arg_buffer, double __arg_buffer_length);

