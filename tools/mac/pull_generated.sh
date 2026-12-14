#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMSQLite.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMSQLite/source/GMSQLite_gml/extensions/GMSQLite
ssh macmini "cd ~/Github && tar cf - GMSQLite/docs GMSQLite/source/GMSQLite_gml/scripts/GMSQLite_API GMSQLite/source/GMSQLite_gml/scripts/ExtensionCore_api \
  $E/GMSQLite.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMSQLite_native.h \
  \$(ls -d $E/libGMSQLite.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
