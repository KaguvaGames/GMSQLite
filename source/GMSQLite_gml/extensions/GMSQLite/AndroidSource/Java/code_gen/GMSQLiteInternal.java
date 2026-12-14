package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMSQLiteBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMSQLiteInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMSQLite_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMSQLite_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMSQLite_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMSQLite_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sqlite_get_version()
    {
        return __EXT_JNI__sqlite_get_version();
    }
    public double __EXT_NATIVE__sqlite_is_ready()
    {
        return __EXT_JNI__sqlite_is_ready();
    }
    public double __EXT_NATIVE__sqlite_on_ready(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_on_ready(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sqlite_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_get_storage(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sqlite_get_storage(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_shutdown()
    {
        return __EXT_JNI__sqlite_shutdown();
    }
    public double __EXT_NATIVE____sqlite_set_folders(String save_area, String included, String game)
    {
        return __EXT_JNI____sqlite_set_folders(save_area, included, game);
    }
    public double __EXT_NATIVE__sqlite_last_error_code()
    {
        return __EXT_JNI__sqlite_last_error_code();
    }
    public String __EXT_NATIVE__sqlite_last_error()
    {
        return __EXT_JNI__sqlite_last_error();
    }
    public double __EXT_NATIVE__sqlite_last_error_extended()
    {
        return __EXT_JNI__sqlite_last_error_extended();
    }
    public double __EXT_NATIVE__sqlite_last_error_position()
    {
        return __EXT_JNI__sqlite_last_error_position();
    }
    public double __EXT_NATIVE__sqlite_last_error_line()
    {
        return __EXT_JNI__sqlite_last_error_line();
    }
    public double __EXT_NATIVE__sqlite_last_error_column()
    {
        return __EXT_JNI__sqlite_last_error_column();
    }
    public String __EXT_NATIVE__sqlite_last_error_sql()
    {
        return __EXT_JNI__sqlite_last_error_sql();
    }
    public double __EXT_NATIVE____sqlite_fail(double code, String message)
    {
        return __EXT_JNI____sqlite_fail(code, message);
    }
    public String __EXT_NATIVE__sqlite_error_name(double code)
    {
        return __EXT_JNI__sqlite_error_name(code);
    }
    public double __EXT_NATIVE____sqlite_open(String name, double mode)
    {
        return __EXT_JNI____sqlite_open(name, mode);
    }
    public double __EXT_NATIVE____sqlite_open_included(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_open_included(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_open_memory()
    {
        return __EXT_JNI__sqlite_open_memory();
    }
    public double __EXT_NATIVE__sqlite_open_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_open_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_close(double db)
    {
        return __EXT_JNI__sqlite_close(db);
    }
    public double __EXT_NATIVE__sqlite_is_open(double db)
    {
        return __EXT_JNI__sqlite_is_open(db);
    }
    public String __EXT_NATIVE__sqlite_get_path(double db)
    {
        return __EXT_JNI__sqlite_get_path(db);
    }
    public double __EXT_NATIVE__sqlite_set_option(double db, double option, double value)
    {
        return __EXT_JNI__sqlite_set_option(db, option, value);
    }
    public double __EXT_NATIVE__sqlite_get_option(double db, double option)
    {
        return __EXT_JNI__sqlite_get_option(db, option);
    }
    public double __EXT_NATIVE__sqlite_file_exists(String name)
    {
        return __EXT_JNI__sqlite_file_exists(name);
    }
    public double __EXT_NATIVE__sqlite_file_delete(String name)
    {
        return __EXT_JNI__sqlite_file_delete(name);
    }
    public double __EXT_NATIVE__sqlite_flush(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_flush(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_backup(double db, String name)
    {
        return __EXT_JNI__sqlite_backup(db, name);
    }
    public double __EXT_NATIVE__sqlite_restore(double db, String name)
    {
        return __EXT_JNI__sqlite_restore(db, name);
    }
    public String __EXT_NATIVE__sqlite_check(double db)
    {
        return __EXT_JNI__sqlite_check(db);
    }
    public double __EXT_NATIVE____sqlite_serialize(double db)
    {
        return __EXT_JNI____sqlite_serialize(db);
    }
    public double __EXT_NATIVE__sqlite_begin(double db)
    {
        return __EXT_JNI__sqlite_begin(db);
    }
    public double __EXT_NATIVE__sqlite_commit(double db)
    {
        return __EXT_JNI__sqlite_commit(db);
    }
    public double __EXT_NATIVE__sqlite_rollback(double db)
    {
        return __EXT_JNI__sqlite_rollback(db);
    }
    public double __EXT_NATIVE____sqlite_undo(double db)
    {
        return __EXT_JNI____sqlite_undo(db);
    }
    public double __EXT_NATIVE__sqlite_transaction_depth(double db)
    {
        return __EXT_JNI__sqlite_transaction_depth(db);
    }
    public double __EXT_NATIVE__sqlite_changes(double db)
    {
        return __EXT_JNI__sqlite_changes(db);
    }
    public double __EXT_NATIVE__sqlite_last_insert_id(double db)
    {
        return __EXT_JNI__sqlite_last_insert_id(db);
    }
    public double __EXT_NATIVE____sqlite_script(double db, String sql)
    {
        return __EXT_JNI____sqlite_script(db, sql);
    }
    public double __EXT_NATIVE____sqlite_run(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_run(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____sqlite_stage_blob(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_stage_blob(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____sqlite_clear_stage()
    {
        return __EXT_JNI____sqlite_clear_stage();
    }
    public double __EXT_NATIVE____sqlite_result_size(double result)
    {
        return __EXT_JNI____sqlite_result_size(result);
    }
    public double __EXT_NATIVE____sqlite_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_result_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____sqlite_result_blob(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_result_blob(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____sqlite_result_free(double result)
    {
        return __EXT_JNI____sqlite_result_free(result);
    }
    public double __EXT_NATIVE____sqlite_run_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____sqlite_run_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_cancel(double job)
    {
        return __EXT_JNI__sqlite_cancel(job);
    }
    public double __EXT_NATIVE__sqlite_jobs(double db)
    {
        return __EXT_JNI__sqlite_jobs(db);
    }
    public double __EXT_NATIVE__sqlite_prepare(double db, String sql)
    {
        return __EXT_JNI__sqlite_prepare(db, sql);
    }
    public double __EXT_NATIVE__sqlite_finalize(double statement)
    {
        return __EXT_JNI__sqlite_finalize(statement);
    }
    public double __EXT_NATIVE__sqlite_step(double statement)
    {
        return __EXT_JNI__sqlite_step(statement);
    }
    public double __EXT_NATIVE__sqlite_reset(double statement)
    {
        return __EXT_JNI__sqlite_reset(statement);
    }
    public double __EXT_NATIVE__sqlite_bind_count(double statement)
    {
        return __EXT_JNI__sqlite_bind_count(statement);
    }
    public double __EXT_NATIVE__sqlite_bind_index(double statement, String name)
    {
        return __EXT_JNI__sqlite_bind_index(statement, name);
    }
    public double __EXT_NATIVE__sqlite_bind_number(double statement, double index, double value)
    {
        return __EXT_JNI__sqlite_bind_number(statement, index, value);
    }
    public double __EXT_NATIVE__sqlite_bind_real(double statement, double index, double value)
    {
        return __EXT_JNI__sqlite_bind_real(statement, index, value);
    }
    public double __EXT_NATIVE__sqlite_bind_int64(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_bind_int64(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_bind_text(double statement, double index, String value)
    {
        return __EXT_JNI__sqlite_bind_text(statement, index, value);
    }
    public double __EXT_NATIVE__sqlite_bind_null(double statement, double index)
    {
        return __EXT_JNI__sqlite_bind_null(statement, index);
    }
    public double __EXT_NATIVE__sqlite_bind_blob(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_bind_blob(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_column_count(double statement)
    {
        return __EXT_JNI__sqlite_column_count(statement);
    }
    public String __EXT_NATIVE__sqlite_column_name(double statement, double column)
    {
        return __EXT_JNI__sqlite_column_name(statement, column);
    }
    public double __EXT_NATIVE__sqlite_column_type(double statement, double column)
    {
        return __EXT_JNI__sqlite_column_type(statement, column);
    }
    public double __EXT_NATIVE__sqlite_column_number(double statement, double column)
    {
        return __EXT_JNI__sqlite_column_number(statement, column);
    }
    public double __EXT_NATIVE__sqlite_column_int64(double statement, double column, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sqlite_column_int64(statement, column, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__sqlite_column_text(double statement, double column)
    {
        return __EXT_JNI__sqlite_column_text(statement, column);
    }
    public double __EXT_NATIVE__sqlite_column_size(double statement, double column)
    {
        return __EXT_JNI__sqlite_column_size(statement, column);
    }
    public double __EXT_NATIVE__sqlite_column_blob(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_column_blob(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_blob_size(double db, String table, String column, double rowid)
    {
        return __EXT_JNI__sqlite_blob_size(db, table, column, rowid);
    }
    public double __EXT_NATIVE__sqlite_blob_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_blob_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sqlite_blob_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sqlite_blob_write(__arg_buffer, __arg_buffer_length);
    }
}