#!/bin/sh
# Run from the same environment as the Android export.
set -eu
cd "$(dirname "$0")/.."
fail() { echo "$*" >&2; exit 1; }
for cmd in godot java keytool zip unzip sha256sum; do
    command -v "$cmd" >/dev/null || fail "Missing $cmd"
done
engine=$(godot --version)
case "$engine" in
    4.8.stable.*) echo "Godot $engine" ;;
    *) fail "Expected Godot 4.8 stable, got $engine" ;;
esac
templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.8.stable"
test -s "$templates/android_debug.apk" || fail "Missing Android debug template in $templates"
java -version
sdk="${ANDROID_HOME:?Set ANDROID_HOME}"
test -x "$sdk/cmdline-tools/latest/bin/sdkmanager" || fail "Missing Android Command-line Tools"
test -s "$sdk/platforms/android-36/android.jar" || fail "Missing Android SDK Platform 36"
"$sdk/platform-tools/adb" version
for tool in apksigner zipalign aapt; do
    test -x "$sdk/build-tools/36.1.0/$tool" || fail "Missing Android Build Tools 36.1.0 $tool"
done
"$sdk/build-tools/36.1.0/apksigner" version
version=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' game/export_presets.cfg)
test -n "$version" && grep -Fxq "config/version=\"$version\"" game/project.godot || fail "Mismatched preview versions"
echo "Toolchain ready for $version"
