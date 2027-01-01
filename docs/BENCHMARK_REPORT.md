# Raw Torque : Offroad 2.0 — Benchmark Report

**Engine Decision:** Retain **Godot 4.8 stable (`4.8-stable (official)`)** with **GL Compatibility** renderer and **Jolt Physics**. No rewrite required.

## Desktop Headless Comparison (Before vs After Live 2.0 Integration)

| Metric | Baseline (`0.7.0` foundation) | Integrated (`0.7.1` branch `feat/rt2-vertical-slice`) | Delta |
| :--- | :--- | :--- | :--- |
| Load duration | `1857.9 ms` | `1729.7 ms` | `-128.2 ms` |
| Static memory | `166.73 MB` | `166.85 MB` | `+0.12 MB` |
| Scene nodes / objects | `1976 / 5478` | `1978 / 5483` | `+2 / +5` |
| `stationary` avg solver | `176.0 μs` | `167.1 μs` | `-8.9 μs` |
| `forest_drive` avg solver | `171.4 μs` | `162.7 μs` | `-8.7 μs` |
| `low_crawl` avg solver | `183.9 μs` | `165.9 μs` | `-18.0 μs` |
| `rain_headlights` avg solver | `181.6 μs` | `158.6 μs` | `-23.0 μs` |

- **Android physical-device verification:** `false` (pending hardware test session on reference ARM64 device such as vivo V25 Pro using `tools/profile_android.sh`).
- All desktop physics solver timings sit well below the 2.0 ms flagship budget.
