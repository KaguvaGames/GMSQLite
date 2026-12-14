// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SqliteError : std::int32_t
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
    };

    enum class SqliteOpen : std::int32_t
    {
        Create = 0,
        Existing = 1,
        ReadOnly = 2,
        Included = 3
    };

    enum class SqliteOption : std::int32_t
    {
        Journal = 0,
        Safety = 1,
        BusyTimeout = 2,
        TimeLimit = 3,
        ForeignKeys = 4,
        Integers = 5,
        CacheSize = 6
    };

    enum class SqliteJournal : std::int32_t
    {
        Wal = 0,
        Delete = 1,
        Memory = 2
    };

    enum class SqliteSafety : std::int32_t
    {
        Fast = 0,
        Normal = 1,
        Full = 2
    };

    enum class SqliteIntegers : std::int32_t
    {
        Number = 0,
        Int64 = 1
    };

    enum class SqliteType : std::int32_t
    {
        Null = 0,
        Integer = 1,
        Real = 2,
        Text = 3,
        Blob = 4
    };

    enum class SqliteStorage : std::int32_t
    {
        Files = 0,
        Loading = 1,
        Browser = 2,
        MemoryOnly = 3
    };

}


namespace gm_structs
{
    struct SqliteInfo;
    struct SqliteStorageInfo;

    struct SqliteInfo
    {
        double databases;
        double statements;
        double results;
        double jobs;
        bool gmjobs;
    };

    struct SqliteStorageInfo
    {
        std::int32_t state;
        bool saving;
        std::int32_t error;
        double bytes;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SqliteInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SqliteInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.databases);
        gm::wire::codec::writeValue(_buf, obj.statements);
        gm::wire::codec::writeValue(_buf, obj.results);
        gm::wire::codec::writeValue(_buf, obj.jobs);
        gm::wire::codec::writeValue(_buf, obj.gmjobs);
    }

    template<>
    inline gm_structs::SqliteInfo readValue<gm_structs::SqliteInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SqliteInfo obj;
        obj.databases = gm::wire::codec::readValue<double>(_buf);
        obj.statements = gm::wire::codec::readValue<double>(_buf);
        obj.results = gm::wire::codec::readValue<double>(_buf);
        obj.jobs = gm::wire::codec::readValue<double>(_buf);
        obj.gmjobs = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SqliteStorageInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SqliteStorageInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.saving);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.bytes);
    }

    template<>
    inline gm_structs::SqliteStorageInfo readValue<gm_structs::SqliteStorageInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SqliteStorageInfo obj;
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.saving = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SqliteInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SqliteStorageInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::string sqlite_get_version();
bool sqlite_is_ready();
std::int32_t sqlite_on_ready(const gm::wire::GMFunction& callback);
gm_structs::SqliteInfo sqlite_get_info();
gm_structs::SqliteStorageInfo sqlite_get_storage();
std::int32_t sqlite_shutdown();
std::int32_t __sqlite_set_folders(std::string_view save_area, std::string_view included, std::string_view game);
std::int32_t sqlite_last_error_code();
std::string sqlite_last_error();
std::int32_t sqlite_last_error_extended();
std::int32_t sqlite_last_error_position();
std::int32_t sqlite_last_error_line();
std::int32_t sqlite_last_error_column();
std::string sqlite_last_error_sql();
std::int32_t __sqlite_fail(std::int32_t code, std::string_view message);
std::string sqlite_error_name(std::int32_t code);
double __sqlite_open(std::string_view name, std::int32_t mode);
double __sqlite_open_included(std::string_view name, std::int32_t mode, gm::wire::GMBuffer buffer, double size);
double sqlite_open_memory();
double sqlite_open_buffer(gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t sqlite_close(double db);
bool sqlite_is_open(double db);
std::string sqlite_get_path(double db);
std::int32_t sqlite_set_option(double db, std::int32_t option, double value);
double sqlite_get_option(double db, std::int32_t option);
bool sqlite_file_exists(std::string_view name);
std::int32_t sqlite_file_delete(std::string_view name);
std::int32_t sqlite_flush(double db, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t sqlite_backup(double db, std::string_view name);
std::int32_t sqlite_restore(double db, std::string_view name);
std::string sqlite_check(double db);
double __sqlite_serialize(double db);
std::int32_t sqlite_begin(double db);
std::int32_t sqlite_commit(double db);
std::int32_t sqlite_rollback(double db);
std::int32_t __sqlite_undo(double db);
std::int32_t sqlite_transaction_depth(double db);
double sqlite_changes(double db);
double sqlite_last_insert_id(double db);
double __sqlite_script(double db, std::string_view sql);
std::int32_t __sqlite_run(double db, std::string_view sql, gm::wire::GMBuffer params, gm::wire::GMBuffer out);
std::int32_t __sqlite_stage_blob(gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t __sqlite_clear_stage();
double __sqlite_result_size(double result);
double __sqlite_result_read(double result, double from, gm::wire::GMBuffer buffer, double offset);
double __sqlite_result_blob(double result, std::int32_t index, gm::wire::GMBuffer buffer, double offset);
std::int32_t __sqlite_result_free(double result);
double __sqlite_run_async(double db, std::string_view sql, gm::wire::GMBuffer params, std::int32_t kind, const gm::wire::GMFunction& callback);
std::int32_t sqlite_cancel(double job);
std::int32_t sqlite_jobs(double db);
double sqlite_prepare(double db, std::string_view sql);
std::int32_t sqlite_finalize(double statement);
std::int32_t sqlite_step(double statement);
std::int32_t sqlite_reset(double statement);
std::int32_t sqlite_bind_count(double statement);
std::int32_t sqlite_bind_index(double statement, std::string_view name);
std::int32_t sqlite_bind_number(double statement, std::int32_t index, double value);
std::int32_t sqlite_bind_real(double statement, std::int32_t index, double value);
std::int32_t sqlite_bind_int64(double statement, std::int32_t index, std::uint64_t value);
std::int32_t sqlite_bind_text(double statement, std::int32_t index, std::string_view value);
std::int32_t sqlite_bind_null(double statement, std::int32_t index);
std::int32_t sqlite_bind_blob(double statement, std::int32_t index, gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t sqlite_column_count(double statement);
std::string sqlite_column_name(double statement, std::int32_t column);
std::int32_t sqlite_column_type(double statement, std::int32_t column);
double sqlite_column_number(double statement, std::int32_t column);
std::uint64_t sqlite_column_int64(double statement, std::int32_t column);
std::string sqlite_column_text(double statement, std::int32_t column);
double sqlite_column_size(double statement, std::int32_t column);
double sqlite_column_blob(double statement, std::int32_t column, gm::wire::GMBuffer buffer, double offset);
double sqlite_blob_size(double db, std::string_view table, std::string_view column, double rowid);
double sqlite_blob_read(double db, std::string_view table, std::string_view column, double rowid, double from, double size, gm::wire::GMBuffer buffer, double offset);
double sqlite_blob_write(double db, std::string_view table, std::string_view column, double rowid, double from, double size, gm::wire::GMBuffer buffer, double offset);
