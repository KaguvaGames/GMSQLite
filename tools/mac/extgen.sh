#!/bin/bash
# Regenerates the glue code after a change of the API (laptop): spec.gmidl -> Mac (extgen) -> back here.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
# extgen names no minimum iOS version: without it the library is stamped with the newest one
ssh macmini 'cd ~/Github/GMSQLite/source/GMSQLite_gml/extensions/GMSQLite/source && ~/tools/extgen/extgen --config config.json && \
  perl -0pi -e "s/-DCMAKE_SYSTEM_NAME=Darwin\n/-DCMAKE_SYSTEM_NAME=Darwin\n    -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0\n/g unless /DEPLOYMENT_TARGET/" cmake/apple_mobile/extgen_xcframework_package.cmake'
bash tools/mac/pull_generated.sh
perl tools/patch_extcore_web.pl source/GMSQLite_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/patch_callbacks_web.py
python tools/patch_android_vm.py
python tools/web/make_web.py --yy
