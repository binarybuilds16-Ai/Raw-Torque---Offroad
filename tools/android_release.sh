#!/bin/sh
# Reproducible Android Release APK / AAB export script (credentials supplied via env, never committed).
# Required env vars:
#   RT_RELEASE_KEYSTORE   Absolute path to release .jks/.keystore
#   RT_KEYSTORE_PASSWORD  Keystore password
#   RT_KEY_ALIAS          Signing key alias
#   RT_KEY_PASSWORD       Key password
set -eu
cd "$(dirname "$0")/.."
: "${RT_RELEASE_KEYSTORE:?Set RT_RELEASE_KEYSTORE outside Git}"
: "${RT_KEYSTORE_PASSWORD:?Set RT_KEYSTORE_PASSWORD outside Git}"
: "${RT_KEY_ALIAS:?Set RT_KEY_ALIAS outside Git}"
: "${RT_KEY_PASSWORD:?Set RT_KEY_PASSWORD outside Git}"
test -f "$RT_RELEASE_KEYSTORE" || { echo "Keystore not found: $RT_RELEASE_KEYSTORE" >&2; exit 1; }
tools/doctor.sh
tools/check.sh
mkdir -p build/release
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$RT_RELEASE_KEYSTORE"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$RT_KEY_ALIAS"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$RT_KEYSTORE_PASSWORD"
godot --headless --path game --export-release "Android" "../build/release/RawTorque-release.apk"
sha256sum build/release/RawTorque-release.apk > build/release/SHA256SUMS
echo "Verified release artifact in build/release/"
