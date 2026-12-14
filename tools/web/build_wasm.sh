#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMSQLite.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMSQLite/source/GMSQLite_gml/extensions/GMSQLite/source; O=/tmp/gmsqlite_wasm; rm -rf $O; mkdir -p $O; cd $O
INC="-I$S/third_party -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/src/include -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections"
emcc -std=gnu99 $F ${SQLITE_OPT:--Oz} -w $INC -c $S/third_party/gmsqlite_sqlite3.c -o sqlite.o
export INC F
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMSQLiteInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
OWN=$(grep -oh '^WEB_EXPORT.*gmsq_[a-z_]*' $S/src/core/*.cpp | grep -o 'gmsq_[a-z_]*' | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMSQLite.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS$OWN -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMSQLite.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmsqlite_wasm/GMSQLite.wasm _work/web/
python tools/web/make_web.py _work/web/GMSQLite.wasm
python tools/web/make_web.py --yy
