#!/bin/bash
# Builds tests/core_test.cpp and runs it: plain, with the sanitizers, and as a process that is killed while it writes. Then once
# more with GMJobs' threads when its sources lie beside this repo. Linux or macOS. Usage: tests/run.sh [rounds] [kills]
cd "$(dirname "$0")/.." || exit 1
SRC=source/GMSQLite_gml/extensions/GMSQLite/source
JOBS=../GMJobs/source/GMJobs_gml/extensions/GMJobs/source
OUT=${GMSQLITE_TEST_OUT:-/tmp/gmsqlite_test}
CXX=${CXX:-clang++}; CC=${CC:-clang}
mkdir -p "$OUT"
FLAGS="-std=c++17 -Wall -Wextra -Wno-missing-field-initializers -g -pthread"
INC="-I$SRC -I$SRC/src -I$SRC/src/core -I$SRC/src/native -I$SRC/src/include -I$SRC/third_party -I$SRC/code_gen"

build() { # name, flags
    local o="$OUT/$1"
    mkdir -p "$o/lib"
    [ "$o/sqlite.o" -nt $SRC/third_party/gmsqlite_sqlite3.c ] || $CC -w -O2 $2 -fPIC $INC -c $SRC/third_party/gmsqlite_sqlite3.c -o "$o/sqlite.o" || exit 1
    [ "$o/stamp" -nt $SRC/src/core/sq_core.h ] || rm -f "$o"/sq_*.o "$o"/core_test.o "$o"/GMSQLite_native.o
    for f in $SRC/src/core/*.cpp $SRC/src/native/*.cpp $SRC/code_gen/core/*.cpp tests/core_test.cpp; do
        t="$o/$(basename "$f" .cpp).o"
        [ "$t" -nt "$f" ] || { rm -f "$t"; $CXX $FLAGS $2 $INC -c "$f" -o "$t" & }
    done
    wait
    for f in $SRC/src/core/*.cpp $SRC/src/native/*.cpp tests/core_test.cpp; do [ -e "$o/$(basename "$f" .cpp).o" ] || exit 1; done
    touch "$o/stamp"
    $CXX $2 -pthread "$o"/*.o $([ "$(uname)" = Linux ] && echo -ldl) -o "$o/test" || exit 1
    if [ "$(uname)" = Linux ] && [ -d "$JOBS/src" ] && [ ! -e "$o/lib/libGMJobs.so" ]; then
        $CC -w -O2 $2 -fPIC -fvisibility=hidden -I$JOBS/third_party/miniz -c $JOBS/third_party/gmjobs_miniz.c -o "$o/lib/miniz.o" &&
            $CXX -std=c++17 -w $2 -fPIC -fvisibility=hidden -shared -pthread -I$JOBS/src/include -I$JOBS/src/core -I$JOBS/third_party \
                -I$JOBS/third_party/miniz $JOBS/src/core/*.cpp "$o/lib/miniz.o" -Wl,-soname,libGMJobs.so -o "$o/lib/libGMJobs.so"
    fi
    # linked, not preloaded: LD_PRELOAD would also reach the shells that the test starts, and the sanitizers don't like it
    [ ! -e "$o/lib/libGMJobs.so" ] || $CXX $2 -pthread "$o"/*.o -ldl -L"$o/lib" -Wl,--no-as-needed -lGMJobs -Wl,-rpath,"$o/lib" -o "$o/test_jobs" || exit 1
}
jobs_there() { [ -e "$OUT/$1/lib/libGMJobs.so" ]; }
run() { "$OUT/$1/test" $2 $3 || exit 1; }
run_jobs() { "$OUT/$1/test_jobs" $2 || exit 1; }

R=${1:-10}
build fast -O2
run fast $R
run fast ${2:-50} kill
jobs_there fast && run_jobs fast $R
build safe "-O1 -fsanitize=address,undefined -fno-sanitize-recover=undefined"
run safe $R
build race "-O1 -fsanitize=thread"
run race $R
jobs_there race && run_jobs race $R
echo "all good"
