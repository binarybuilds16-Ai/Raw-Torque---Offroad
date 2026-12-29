#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --editor --path game --import >build/import.log 2>&1
godot --headless --path game --script res://tests/check.gd >build/test.log 2>&1
cat build/test.log
grep -q 'CHECK PASSED' build/test.log
if grep "ERROR:" build/import.log build/test.log; then exit 1; fi
