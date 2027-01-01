#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
test_home=$(mktemp -d)
trap 'rm -rf -- "$test_home"' EXIT
export XDG_DATA_HOME="$test_home"
check_suite() {
    log="build/$1.log"
    if ! godot --headless --path game --fixed-fps 60 --quit-after "$2" --script "res://tests/$1.gd" >"$log" 2>&1 ||
       grep -q 'ERROR:' "$log" || ! grep -qx "$3 PASSED" "$log"; then
        tail -60 "$log"
        exit 1
    fi
    cat "$log"
}
check_suite progression 100 PROGRESSION
check_suite recovery 2600 RECOVERY
check_suite layout 300 LAYOUT
check_suite systems_v2 120 SYSTEMS_V2
check_suite systems_v2_expansion 120 SYSTEMS_V2_EXPANSION
check_suite live_integration 300 LIVE_V2
