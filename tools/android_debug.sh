#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tools/doctor.sh
mkdir -p build
tools="$ANDROID_HOME/build-tools/36.1.0"
version=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' game/export_presets.cfg)
base="RawTorque-$version"
apk="$PWD/build/$base.apk"
godot --headless --path game --export-debug Android "$apk" >build/export.log 2>&1 || { tail -60 build/export.log; exit 1; }
if grep -q 'ERROR:' build/export.log; then grep 'ERROR:' build/export.log; exit 1; fi
"$tools/apksigner" verify --verbose "$apk"
"$tools/zipalign" -c -P 16 4 "$apk"
"$tools/aapt" dump badging "$apk" >build/badging.log
grep -F "package: name='com.binarybuilds.rawtorque.preview'" build/badging.log
grep -Fx "native-code: 'arm64-v8a'" build/badging.log
if grep -q 'android.permission.INTERNET' build/badging.log; then echo "Unexpected Internet permission"; exit 1; fi
unzip -Z1 "$apk" >build/files.log
grep -Fx 'assets/NOTICES.txt' build/files.log
if grep -q '^assets/tests/' build/files.log; then echo "Packaged tests"; exit 1; fi
(cd build && sha256sum "$base.apk" && zip -jq "$base.zip" "$base.apk" && unzip -p "$base.zip" "$base.apk" | cmp - "$base.apk")
