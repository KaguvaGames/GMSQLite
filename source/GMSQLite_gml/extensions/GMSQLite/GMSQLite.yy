{
  "$GMExtension": "",
  "%Name": "GMSQLite",
  "androidactivityinject": null,
  "androidclassname": "GMSQLite",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMSQLite",
  "copyToTargets": -1,
  "description": "SQLite databases",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMSQLite.ext",
      "final": "sqlite_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_on_ready",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_on_ready",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_on_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_get_storage",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_get_storage",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_get_storage",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_set_folders",
          "argCount": 3,
          "args": [
            1,
            1,
            1
          ],
          "documentation": "@param {String} save_area\n@param {String} included\n@param {String} game\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_set_folders",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_set_folders",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_extended",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_extended",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_extended",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_position",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_line",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_line",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_column",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_column",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_column",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_error_sql",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_last_error_sql",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_error_sql",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_fail",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} code\n@param {String} message\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_fail",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_fail",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_error_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} code\n@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_error_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_error_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} name\n@param {Real} mode\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_open_included",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_open_included",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_open_included",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_open_memory",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_open_memory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_open_memory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_open_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_open_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_open_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_is_open",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_is_open",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_is_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_get_path",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_get_path",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_get_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_set_option",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} db\n@param {Real} option\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_set_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_set_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_get_option",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} db\n@param {Real} option\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_get_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_get_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_file_exists",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_file_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_file_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_file_delete",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_file_delete",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_file_delete",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_flush",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_flush",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_flush",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_backup",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} db\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_backup",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_backup",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_restore",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} db\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_restore",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_restore",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_check",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_check",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_check",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_serialize",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_serialize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_serialize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_begin",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_commit",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_commit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_commit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_rollback",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_rollback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_rollback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_undo",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_undo",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_undo",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_transaction_depth",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_transaction_depth",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_transaction_depth",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_changes",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_changes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_changes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_last_insert_id",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_last_insert_id",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_last_insert_id",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_script",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} db\n@param {String} sql\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_script",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_script",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_run",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_run",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_run",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_stage_blob",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_stage_blob",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_stage_blob",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_clear_stage",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_clear_stage",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_clear_stage",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_result_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} result\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_result_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_result_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_result_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_result_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_result_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_result_blob",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_result_blob",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_result_blob",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_result_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} result\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_result_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__sqlite_result_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____sqlite_run_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____sqlite_run_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____sqlite_run_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_jobs",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} db\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_jobs",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_jobs",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_prepare",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} db\n@param {String} sql\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_prepare",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_prepare",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_finalize",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} statement\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_finalize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_finalize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_step",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} statement\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_step",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_step",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} statement\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} statement\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_index",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} statement\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_index",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_index",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_number",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} index\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_real",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} index\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_real",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_real",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_bind_int64",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_int64",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_bind_int64",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_text",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} statement\n@param {Real} index\n@param {String} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_bind_null",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_null",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_bind_null",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_bind_blob",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_bind_blob",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_bind_blob",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} statement\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_name",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_column_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_type",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_number",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_number",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_number",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_column_int64",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_int64",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_column_int64",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_text",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@returns {String}",
          "externalName": "__EXT_NATIVE__sqlite_column_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_column_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} statement\n@param {Real} column\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_column_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_column_blob",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_column_blob",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_column_blob",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sqlite_blob_size",
          "argCount": 4,
          "args": [
            2,
            1,
            1,
            2
          ],
          "documentation": "@param {Real} db\n@param {String} table\n@param {String} column\n@param {Real} rowid\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_blob_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sqlite_blob_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_blob_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_blob_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_blob_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sqlite_blob_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sqlite_blob_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sqlite_blob_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSQLite_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSQLite_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSQLite_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSQLite_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSQLite_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSQLite_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMSQLite.dll",
          "name": "GMSQLite.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSQLite.dylib",
          "name": "libGMSQLite.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSQLite.so",
          "name": "libGMSQLite.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMSQLite.js",
          "name": "GMSQLite.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMSQLite.xcframework",
      "embed": 0,
      "name": "GMSQLite.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMSQLite",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMSQLite",
    "path": "folders/GMSQLite.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}