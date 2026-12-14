// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMSQLiteInternal_ios.h"
#import "native/GMSQLiteInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMSQLiteInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMSQLiteInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__sqlite_get_version
{
    return __EXT_NATIVE__sqlite_get_version();
}
- (double)__EXT_NATIVE__sqlite_is_ready
{
    return __EXT_NATIVE__sqlite_is_ready();
}
- (double)__EXT_NATIVE__sqlite_on_ready:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_on_ready(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sqlite_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_get_storage:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sqlite_get_storage(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_shutdown
{
    return __EXT_NATIVE__sqlite_shutdown();
}
- (double)__EXT_NATIVE____sqlite_set_folders:(char*)save_area arg1:(char*)included arg2:(char*)game
{
    return __EXT_NATIVE____sqlite_set_folders(save_area, included, game);
}
- (double)__EXT_NATIVE__sqlite_last_error_code
{
    return __EXT_NATIVE__sqlite_last_error_code();
}
- (char*)__EXT_NATIVE__sqlite_last_error
{
    return __EXT_NATIVE__sqlite_last_error();
}
- (double)__EXT_NATIVE__sqlite_last_error_extended
{
    return __EXT_NATIVE__sqlite_last_error_extended();
}
- (double)__EXT_NATIVE__sqlite_last_error_position
{
    return __EXT_NATIVE__sqlite_last_error_position();
}
- (double)__EXT_NATIVE__sqlite_last_error_line
{
    return __EXT_NATIVE__sqlite_last_error_line();
}
- (double)__EXT_NATIVE__sqlite_last_error_column
{
    return __EXT_NATIVE__sqlite_last_error_column();
}
- (char*)__EXT_NATIVE__sqlite_last_error_sql
{
    return __EXT_NATIVE__sqlite_last_error_sql();
}
- (double)__EXT_NATIVE____sqlite_fail:(double)code arg1:(char*)message
{
    return __EXT_NATIVE____sqlite_fail(code, message);
}
- (char*)__EXT_NATIVE__sqlite_error_name:(double)code
{
    return __EXT_NATIVE__sqlite_error_name(code);
}
- (double)__EXT_NATIVE____sqlite_open:(char*)name arg1:(double)mode
{
    return __EXT_NATIVE____sqlite_open(name, mode);
}
- (double)__EXT_NATIVE____sqlite_open_included:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_open_included(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_open_memory
{
    return __EXT_NATIVE__sqlite_open_memory();
}
- (double)__EXT_NATIVE__sqlite_open_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_open_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_close:(double)db
{
    return __EXT_NATIVE__sqlite_close(db);
}
- (double)__EXT_NATIVE__sqlite_is_open:(double)db
{
    return __EXT_NATIVE__sqlite_is_open(db);
}
- (char*)__EXT_NATIVE__sqlite_get_path:(double)db
{
    return __EXT_NATIVE__sqlite_get_path(db);
}
- (double)__EXT_NATIVE__sqlite_set_option:(double)db arg1:(double)option arg2:(double)value
{
    return __EXT_NATIVE__sqlite_set_option(db, option, value);
}
- (double)__EXT_NATIVE__sqlite_get_option:(double)db arg1:(double)option
{
    return __EXT_NATIVE__sqlite_get_option(db, option);
}
- (double)__EXT_NATIVE__sqlite_file_exists:(char*)name
{
    return __EXT_NATIVE__sqlite_file_exists(name);
}
- (double)__EXT_NATIVE__sqlite_file_delete:(char*)name
{
    return __EXT_NATIVE__sqlite_file_delete(name);
}
- (double)__EXT_NATIVE__sqlite_flush:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_flush(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_backup:(double)db arg1:(char*)name
{
    return __EXT_NATIVE__sqlite_backup(db, name);
}
- (double)__EXT_NATIVE__sqlite_restore:(double)db arg1:(char*)name
{
    return __EXT_NATIVE__sqlite_restore(db, name);
}
- (char*)__EXT_NATIVE__sqlite_check:(double)db
{
    return __EXT_NATIVE__sqlite_check(db);
}
- (double)__EXT_NATIVE____sqlite_serialize:(double)db
{
    return __EXT_NATIVE____sqlite_serialize(db);
}
- (double)__EXT_NATIVE__sqlite_begin:(double)db
{
    return __EXT_NATIVE__sqlite_begin(db);
}
- (double)__EXT_NATIVE__sqlite_commit:(double)db
{
    return __EXT_NATIVE__sqlite_commit(db);
}
- (double)__EXT_NATIVE__sqlite_rollback:(double)db
{
    return __EXT_NATIVE__sqlite_rollback(db);
}
- (double)__EXT_NATIVE____sqlite_undo:(double)db
{
    return __EXT_NATIVE____sqlite_undo(db);
}
- (double)__EXT_NATIVE__sqlite_transaction_depth:(double)db
{
    return __EXT_NATIVE__sqlite_transaction_depth(db);
}
- (double)__EXT_NATIVE__sqlite_changes:(double)db
{
    return __EXT_NATIVE__sqlite_changes(db);
}
- (double)__EXT_NATIVE__sqlite_last_insert_id:(double)db
{
    return __EXT_NATIVE__sqlite_last_insert_id(db);
}
- (double)__EXT_NATIVE____sqlite_script:(double)db arg1:(char*)sql
{
    return __EXT_NATIVE____sqlite_script(db, sql);
}
- (double)__EXT_NATIVE____sqlite_run:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_run(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____sqlite_stage_blob:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_stage_blob(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____sqlite_clear_stage
{
    return __EXT_NATIVE____sqlite_clear_stage();
}
- (double)__EXT_NATIVE____sqlite_result_size:(double)result
{
    return __EXT_NATIVE____sqlite_result_size(result);
}
- (double)__EXT_NATIVE____sqlite_result_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_result_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____sqlite_result_blob:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_result_blob(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____sqlite_result_free:(double)result
{
    return __EXT_NATIVE____sqlite_result_free(result);
}
- (double)__EXT_NATIVE____sqlite_run_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____sqlite_run_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_cancel:(double)job
{
    return __EXT_NATIVE__sqlite_cancel(job);
}
- (double)__EXT_NATIVE__sqlite_jobs:(double)db
{
    return __EXT_NATIVE__sqlite_jobs(db);
}
- (double)__EXT_NATIVE__sqlite_prepare:(double)db arg1:(char*)sql
{
    return __EXT_NATIVE__sqlite_prepare(db, sql);
}
- (double)__EXT_NATIVE__sqlite_finalize:(double)statement
{
    return __EXT_NATIVE__sqlite_finalize(statement);
}
- (double)__EXT_NATIVE__sqlite_step:(double)statement
{
    return __EXT_NATIVE__sqlite_step(statement);
}
- (double)__EXT_NATIVE__sqlite_reset:(double)statement
{
    return __EXT_NATIVE__sqlite_reset(statement);
}
- (double)__EXT_NATIVE__sqlite_bind_count:(double)statement
{
    return __EXT_NATIVE__sqlite_bind_count(statement);
}
- (double)__EXT_NATIVE__sqlite_bind_index:(double)statement arg1:(char*)name
{
    return __EXT_NATIVE__sqlite_bind_index(statement, name);
}
- (double)__EXT_NATIVE__sqlite_bind_number:(double)statement arg1:(double)index arg2:(double)value
{
    return __EXT_NATIVE__sqlite_bind_number(statement, index, value);
}
- (double)__EXT_NATIVE__sqlite_bind_real:(double)statement arg1:(double)index arg2:(double)value
{
    return __EXT_NATIVE__sqlite_bind_real(statement, index, value);
}
- (double)__EXT_NATIVE__sqlite_bind_int64:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_bind_int64(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_bind_text:(double)statement arg1:(double)index arg2:(char*)value
{
    return __EXT_NATIVE__sqlite_bind_text(statement, index, value);
}
- (double)__EXT_NATIVE__sqlite_bind_null:(double)statement arg1:(double)index
{
    return __EXT_NATIVE__sqlite_bind_null(statement, index);
}
- (double)__EXT_NATIVE__sqlite_bind_blob:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_bind_blob(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_column_count:(double)statement
{
    return __EXT_NATIVE__sqlite_column_count(statement);
}
- (char*)__EXT_NATIVE__sqlite_column_name:(double)statement arg1:(double)column
{
    return __EXT_NATIVE__sqlite_column_name(statement, column);
}
- (double)__EXT_NATIVE__sqlite_column_type:(double)statement arg1:(double)column
{
    return __EXT_NATIVE__sqlite_column_type(statement, column);
}
- (double)__EXT_NATIVE__sqlite_column_number:(double)statement arg1:(double)column
{
    return __EXT_NATIVE__sqlite_column_number(statement, column);
}
- (double)__EXT_NATIVE__sqlite_column_int64:(double)statement arg1:(double)column arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sqlite_column_int64(statement, column, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__sqlite_column_text:(double)statement arg1:(double)column
{
    return __EXT_NATIVE__sqlite_column_text(statement, column);
}
- (double)__EXT_NATIVE__sqlite_column_size:(double)statement arg1:(double)column
{
    return __EXT_NATIVE__sqlite_column_size(statement, column);
}
- (double)__EXT_NATIVE__sqlite_column_blob:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_column_blob(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_blob_size:(double)db arg1:(char*)table arg2:(char*)column arg3:(double)rowid
{
    return __EXT_NATIVE__sqlite_blob_size(db, table, column, rowid);
}
- (double)__EXT_NATIVE__sqlite_blob_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_blob_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sqlite_blob_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sqlite_blob_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMSQLite_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSQLite_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMSQLite_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSQLite_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

