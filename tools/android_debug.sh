#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
tools="${ANDROID_HOME:?Set ANDROID_HOME}/build-tools/36.0.0"
apk="$PWD/build/RawTorque-0.5.0.apk"
godot --headless --path game --export-debug Android "$apk" >build/export.log 2>&1 || { tail -60 build/export.log; exit 1; }
"$tools/apksigner" verify --verbose "$apk"
"$tools/zipalign" -c -P 16 4 "$apk"
"$tools/aapt" dump badging "$apk" | grep -E '^(package:|native-code:|application-label:)'
sha256sum "$apk"
zip -jq build/RawTorque-0.5.0.zip "$apk"
