/* SQLite 3.55.0, unchanged (sqlite/), with the options and the names of GMSQLite. https://sqlite.org/compile.html */
#include "gmsqlite_names.h"

/* What games use */
#define SQLITE_ENABLE_FTS5 1
#define SQLITE_ENABLE_RTREE 1
#define SQLITE_ENABLE_MATH_FUNCTIONS 1

/* Each connection is used by one thread at a time (GMSQLite sees to it); different connections at once */
#if defined(__EMSCRIPTEN__)
#define SQLITE_THREADSAFE 0
#define SQLITE_OS_OTHER 1 /* the files are in src/core/sq_webfiles.cpp */
#define SQLITE_OMIT_WAL 1
/* 'localtime': WebAssembly's C library knows no time zones, the browser does (src/core/sq_webfiles.cpp) */
#include <time.h>
struct tm *gmsq_localtime(const time_t *t, struct tm *out);
#define HAVE_LOCALTIME_R 1
#define localtime_r gmsq_localtime
#else
#define SQLITE_THREADSAFE 2
#endif

/* Defaults. GMSQLite sets journal and safety itself when it opens a file */
#define SQLITE_DEFAULT_FOREIGN_KEYS 1
#define SQLITE_DEFAULT_MEMSTATUS 0
#define SQLITE_DEFAULT_WAL_SYNCHRONOUS 1
#define SQLITE_TEMP_STORE 3 /* temporary tables and sorting in memory: phones have no folder for them */

/* "text" in double quotes is a name, not a text: a misspelt column is an error instead of a string */
#define SQLITE_DQS 0
#define SQLITE_TRUSTED_SCHEMA 0
#define SQLITE_LIKE_DOESNT_MATCH_BLOBS 1

/* Not needed */
#define SQLITE_OMIT_DEPRECATED 1
#define SQLITE_OMIT_LOAD_EXTENSION 1 /* a database must not load libraries */
#define SQLITE_OMIT_SHARED_CACHE 1

#if defined(__APPLE__) || defined(__ANDROID__) || defined(__linux__)
#define HAVE_USLEEP 1
#endif

#include "sqlite/sqlite3.c"
