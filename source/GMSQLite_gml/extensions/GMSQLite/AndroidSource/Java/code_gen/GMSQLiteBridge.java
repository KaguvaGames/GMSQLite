package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMSQLiteBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMSQLite");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMSQLite_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMSQLite_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__sqlite_get_version();
    public static native double __EXT_JNI__sqlite_is_ready();
    public static native double __EXT_JNI__sqlite_on_ready(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sqlite_get_storage(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sqlite_shutdown();
    public static native double __EXT_JNI____sqlite_set_folders(String save_area, String included, String game);
    public static native double __EXT_JNI__sqlite_last_error_code();
    public static native String __EXT_JNI__sqlite_last_error();
    public static native double __EXT_JNI__sqlite_last_error_extended();
    public static native double __EXT_JNI__sqlite_last_error_position();
    public static native double __EXT_JNI__sqlite_last_error_line();
    public static native double __EXT_JNI__sqlite_last_error_column();
    public static native String __EXT_JNI__sqlite_last_error_sql();
    public static native double __EXT_JNI____sqlite_fail(double code, String message);
    public static native String __EXT_JNI__sqlite_error_name(double code);
    public static native double __EXT_JNI____sqlite_open(String name, double mode);
    public static native double __EXT_JNI____sqlite_open_included(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_open_memory();
    public static native double __EXT_JNI__sqlite_open_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_close(double db);
    public static native double __EXT_JNI__sqlite_is_open(double db);
    public static native String __EXT_JNI__sqlite_get_path(double db);
    public static native double __EXT_JNI__sqlite_set_option(double db, double option, double value);
    public static native double __EXT_JNI__sqlite_get_option(double db, double option);
    public static native double __EXT_JNI__sqlite_file_exists(String name);
    public static native double __EXT_JNI__sqlite_file_delete(String name);
    public static native double __EXT_JNI__sqlite_flush(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_backup(double db, String name);
    public static native double __EXT_JNI__sqlite_restore(double db, String name);
    public static native String __EXT_JNI__sqlite_check(double db);
    public static native double __EXT_JNI____sqlite_serialize(double db);
    public static native double __EXT_JNI__sqlite_begin(double db);
    public static native double __EXT_JNI__sqlite_commit(double db);
    public static native double __EXT_JNI__sqlite_rollback(double db);
    public static native double __EXT_JNI____sqlite_undo(double db);
    public static native double __EXT_JNI__sqlite_transaction_depth(double db);
    public static native double __EXT_JNI__sqlite_changes(double db);
    public static native double __EXT_JNI__sqlite_last_insert_id(double db);
    public static native double __EXT_JNI____sqlite_script(double db, String sql);
    public static native double __EXT_JNI____sqlite_run(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____sqlite_stage_blob(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____sqlite_clear_stage();
    public static native double __EXT_JNI____sqlite_result_size(double result);
    public static native double __EXT_JNI____sqlite_result_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____sqlite_result_blob(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____sqlite_result_free(double result);
    public static native double __EXT_JNI____sqlite_run_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_cancel(double job);
    public static native double __EXT_JNI__sqlite_jobs(double db);
    public static native double __EXT_JNI__sqlite_prepare(double db, String sql);
    public static native double __EXT_JNI__sqlite_finalize(double statement);
    public static native double __EXT_JNI__sqlite_step(double statement);
    public static native double __EXT_JNI__sqlite_reset(double statement);
    public static native double __EXT_JNI__sqlite_bind_count(double statement);
    public static native double __EXT_JNI__sqlite_bind_index(double statement, String name);
    public static native double __EXT_JNI__sqlite_bind_number(double statement, double index, double value);
    public static native double __EXT_JNI__sqlite_bind_real(double statement, double index, double value);
    public static native double __EXT_JNI__sqlite_bind_int64(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_bind_text(double statement, double index, String value);
    public static native double __EXT_JNI__sqlite_bind_null(double statement, double index);
    public static native double __EXT_JNI__sqlite_bind_blob(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_column_count(double statement);
    public static native String __EXT_JNI__sqlite_column_name(double statement, double column);
    public static native double __EXT_JNI__sqlite_column_type(double statement, double column);
    public static native double __EXT_JNI__sqlite_column_number(double statement, double column);
    public static native double __EXT_JNI__sqlite_column_int64(double statement, double column, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__sqlite_column_text(double statement, double column);
    public static native double __EXT_JNI__sqlite_column_size(double statement, double column);
    public static native double __EXT_JNI__sqlite_column_blob(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_blob_size(double db, String table, String column, double rowid);
    public static native double __EXT_JNI__sqlite_blob_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sqlite_blob_write(ByteBuffer __arg_buffer, double __arg_buffer_length);
}