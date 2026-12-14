// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMSQLiteInternal_native.h"
#include "GMSQLiteInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSQLite_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSQLite_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__sqlite_get_version()
{
    static std::string __result;
    __result = sqlite_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sqlite_is_ready()
{
    auto&& __result = sqlite_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_on_ready(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sqlite_on_ready(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sqlite_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct SqliteInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sqlite_get_storage(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sqlite_get_storage();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct SqliteStorageInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sqlite_shutdown()
{
    auto&& __result = sqlite_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_set_folders(char* save_area, char* included, char* game)
{
    auto&& __result = __sqlite_set_folders(save_area, included, game);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_last_error_code()
{
    auto&& __result = sqlite_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_last_error()
{
    static std::string __result;
    __result = sqlite_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sqlite_last_error_extended()
{
    auto&& __result = sqlite_last_error_extended();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_last_error_position()
{
    auto&& __result = sqlite_last_error_position();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_last_error_line()
{
    auto&& __result = sqlite_last_error_line();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_last_error_column()
{
    auto&& __result = sqlite_last_error_column();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_last_error_sql()
{
    static std::string __result;
    __result = sqlite_last_error_sql();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____sqlite_fail(double code, char* message)
{
    auto&& __result = __sqlite_fail(static_cast<std::int32_t>(code), message);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_error_name(double code)
{
    static std::string __result;
    __result = sqlite_error_name(static_cast<std::int32_t>(code));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____sqlite_open(char* name, double mode)
{
    auto&& __result = __sqlite_open(name, static_cast<std::int32_t>(mode));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_open_included(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: mode, type: Int32
    std::int32_t mode = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __sqlite_open_included(name, mode, buffer, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_open_memory()
{
    auto&& __result = sqlite_open_memory();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_open_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = sqlite_open_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_close(double db)
{
    auto&& __result = sqlite_close(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_is_open(double db)
{
    auto&& __result = sqlite_is_open(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_get_path(double db)
{
    static std::string __result;
    __result = sqlite_get_path(static_cast<double>(db));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sqlite_set_option(double db, double option, double value)
{
    auto&& __result = sqlite_set_option(static_cast<double>(db), static_cast<std::int32_t>(option), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_get_option(double db, double option)
{
    auto&& __result = sqlite_get_option(static_cast<double>(db), static_cast<std::int32_t>(option));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_file_exists(char* name)
{
    auto&& __result = sqlite_file_exists(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_file_delete(char* name)
{
    auto&& __result = sqlite_file_delete(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_flush(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Float64
    double db = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = sqlite_flush(db, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_backup(double db, char* name)
{
    auto&& __result = sqlite_backup(static_cast<double>(db), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_restore(double db, char* name)
{
    auto&& __result = sqlite_restore(static_cast<double>(db), name);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_check(double db)
{
    static std::string __result;
    __result = sqlite_check(static_cast<double>(db));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____sqlite_serialize(double db)
{
    auto&& __result = __sqlite_serialize(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_begin(double db)
{
    auto&& __result = sqlite_begin(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_commit(double db)
{
    auto&& __result = sqlite_commit(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_rollback(double db)
{
    auto&& __result = sqlite_rollback(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_undo(double db)
{
    auto&& __result = __sqlite_undo(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_transaction_depth(double db)
{
    auto&& __result = sqlite_transaction_depth(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_changes(double db)
{
    auto&& __result = sqlite_changes(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_last_insert_id(double db)
{
    auto&& __result = sqlite_last_insert_id(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_script(double db, char* sql)
{
    auto&& __result = __sqlite_script(static_cast<double>(db), sql);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_run(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Float64
    double db = gm::wire::codec::readValue<double>(__br);

    // field: sql, type: String
    std::string_view sql = gm::wire::codec::readValue<std::string_view>(__br);

    // field: params, type: Buffer
    gm::wire::GMBuffer params = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __sqlite_run(db, sql, params, out);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_stage_blob(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __sqlite_stage_blob(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_clear_stage()
{
    auto&& __result = __sqlite_clear_stage();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_result_size(double result)
{
    auto&& __result = __sqlite_result_size(static_cast<double>(result));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_result_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: result, type: Float64
    double result = gm::wire::codec::readValue<double>(__br);

    // field: from, type: Float64
    double from = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __sqlite_result_read(result, from, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_result_blob(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: result, type: Float64
    double result = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __sqlite_result_blob(result, index, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_result_free(double result)
{
    auto&& __result = __sqlite_result_free(static_cast<double>(result));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____sqlite_run_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Float64
    double db = gm::wire::codec::readValue<double>(__br);

    // field: sql, type: String
    std::string_view sql = gm::wire::codec::readValue<std::string_view>(__br);

    // field: params, type: Buffer
    gm::wire::GMBuffer params = __buffer_queue.front();
    __buffer_queue.pop();

    // field: kind, type: Int32
    std::int32_t kind = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __sqlite_run_async(db, sql, params, kind, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_cancel(double job)
{
    auto&& __result = sqlite_cancel(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_jobs(double db)
{
    auto&& __result = sqlite_jobs(static_cast<double>(db));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_prepare(double db, char* sql)
{
    auto&& __result = sqlite_prepare(static_cast<double>(db), sql);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_finalize(double statement)
{
    auto&& __result = sqlite_finalize(static_cast<double>(statement));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_step(double statement)
{
    auto&& __result = sqlite_step(static_cast<double>(statement));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_reset(double statement)
{
    auto&& __result = sqlite_reset(static_cast<double>(statement));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_count(double statement)
{
    auto&& __result = sqlite_bind_count(static_cast<double>(statement));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_index(double statement, char* name)
{
    auto&& __result = sqlite_bind_index(static_cast<double>(statement), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_number(double statement, double index, double value)
{
    auto&& __result = sqlite_bind_number(static_cast<double>(statement), static_cast<std::int32_t>(index), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_real(double statement, double index, double value)
{
    auto&& __result = sqlite_bind_real(static_cast<double>(statement), static_cast<std::int32_t>(index), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_int64(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: statement, type: Float64
    double statement = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: value, type: UInt64
    std::uint64_t value = gm::wire::codec::readValue<std::uint64_t>(__br);

    auto&& __result = sqlite_bind_int64(statement, index, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_text(double statement, double index, char* value)
{
    auto&& __result = sqlite_bind_text(static_cast<double>(statement), static_cast<std::int32_t>(index), value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_null(double statement, double index)
{
    auto&& __result = sqlite_bind_null(static_cast<double>(statement), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_bind_blob(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: statement, type: Float64
    double statement = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = sqlite_bind_blob(statement, index, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_column_count(double statement)
{
    auto&& __result = sqlite_column_count(static_cast<double>(statement));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sqlite_column_name(double statement, double column)
{
    static std::string __result;
    __result = sqlite_column_name(static_cast<double>(statement), static_cast<std::int32_t>(column));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sqlite_column_type(double statement, double column)
{
    auto&& __result = sqlite_column_type(static_cast<double>(statement), static_cast<std::int32_t>(column));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_column_number(double statement, double column)
{
    auto&& __result = sqlite_column_number(static_cast<double>(statement), static_cast<std::int32_t>(column));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_column_int64(double statement, double column, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sqlite_column_int64(static_cast<double>(statement), static_cast<std::int32_t>(column));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__sqlite_column_text(double statement, double column)
{
    static std::string __result;
    __result = sqlite_column_text(static_cast<double>(statement), static_cast<std::int32_t>(column));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sqlite_column_size(double statement, double column)
{
    auto&& __result = sqlite_column_size(static_cast<double>(statement), static_cast<std::int32_t>(column));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_column_blob(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: statement, type: Float64
    double statement = gm::wire::codec::readValue<double>(__br);

    // field: column, type: Int32
    std::int32_t column = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = sqlite_column_blob(statement, column, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_blob_size(double db, char* table, char* column, double rowid)
{
    auto&& __result = sqlite_blob_size(static_cast<double>(db), table, column, static_cast<double>(rowid));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_blob_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Float64
    double db = gm::wire::codec::readValue<double>(__br);

    // field: table, type: String
    std::string_view table = gm::wire::codec::readValue<std::string_view>(__br);

    // field: column, type: String
    std::string_view column = gm::wire::codec::readValue<std::string_view>(__br);

    // field: rowid, type: Float64
    double rowid = gm::wire::codec::readValue<double>(__br);

    // field: from, type: Float64
    double from = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = sqlite_blob_read(db, table, column, rowid, from, size, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sqlite_blob_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: db, type: Float64
    double db = gm::wire::codec::readValue<double>(__br);

    // field: table, type: String
    std::string_view table = gm::wire::codec::readValue<std::string_view>(__br);

    // field: column, type: String
    std::string_view column = gm::wire::codec::readValue<std::string_view>(__br);

    // field: rowid, type: Float64
    double rowid = gm::wire::codec::readValue<double>(__br);

    // field: from, type: Float64
    double from = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = sqlite_blob_write(db, table, column, rowid, from, size, buffer, offset);
    return static_cast<double>(__result);
}

