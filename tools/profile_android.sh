#!/bin/sh
# Ready-to-run ARM64 Android profiling & thermal soak capture helper.
# Usage: tools/profile_android.sh [package_name] [duration_seconds]
set -eu
PKG="${1:-com.binarybuilds.rawtorque.preview}"
DUR="${2:-1800}"
OUT="build/profile_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"
command -v adb >/dev/null || { echo "adb not found on PATH" >&2; exit 1; }
adb get-state >/dev/null || { echo "No authorized Android device connected" >&2; exit 1; }
echo "Capturing device metadata, gfxinfo, meminfo, and thermal state for $PKG (${DUR}s)..."
adb shell getprop ro.product.model > "$OUT/device.txt"
adb shell getprop ro.build.version.release >> "$OUT/device.txt"
adb push benchmarks/rt_perfetto.pbtxt /data/local/tmp/rt_perfetto.pbtxt >/dev/null
adb shell dumpsys gfxinfo "$PKG" reset >/dev/null || true
adb shell dumpsys thermalservice > "$OUT/thermal_start.txt" || true
adb shell dumpsys meminfo "$PKG" > "$OUT/mem_start.txt" || true
adb shell perfetto -c /data/local/tmp/rt_perfetto.pbtxt --txt -o /data/misc/perfetto-traces/rt.perfetto-trace || true
adb pull /data/misc/perfetto-traces/rt.perfetto-trace "$OUT/rt.perfetto-trace" || true
sleep "$DUR"
adb shell dumpsys gfxinfo "$PKG" framestats > "$OUT/gfxinfo_end.txt" || true
adb shell dumpsys meminfo "$PKG" > "$OUT/mem_end.txt" || true
adb shell dumpsys thermalservice > "$OUT/thermal_end.txt" || true
echo "Profile bundle saved to $OUT"
