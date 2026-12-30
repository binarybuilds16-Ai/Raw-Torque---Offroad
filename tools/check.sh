#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path game --fixed-fps 60 --quit-after 2600 --script res://tests/recovery.gd >build/test.log 2>&1
head -40 build/test.log
if grep -q 'ERROR:' build/test.log; then exit 1; fi
grep -q 'RECOVERY PASSED' build/test.log
godot --headless --path game --fixed-fps 60 --quit-after 300 --script res://tests/layout.gd >build/layout.log 2>&1
head -40 build/layout.log
if grep -q 'ERROR:' build/layout.log; then exit 1; fi
grep -q 'LAYOUT PASSED' build/layout.log
