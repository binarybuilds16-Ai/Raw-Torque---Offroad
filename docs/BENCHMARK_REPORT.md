# Raw Torque : Offroad 2.0 — Phase 1 Benchmark Report

**Engine Decision:** Retain **Godot 4.8 stable (`4.8-stable (official)`)** with **GL Compatibility** renderer and **Jolt Physics**. No rewrite required.

## Desktop Headless Baseline

- **Load duration (Mossgate boot to drive-ready):** `1857.9 ms`
- **Static memory:** `166.73 MB`
- **Scene objects / nodes:** `5478` objects / `1976` nodes
- **Android physical-device verification:** `false` (pending hardware test session on reference device such as vivo V25 Pro)

| Scenario | Frames | Avg Solver (μs) | P95 Solver (μs) | P99 Solver (μs) | Avg Frame (ms) | P99 Frame (ms) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `stationary` | 60 | 176.0 | 226.0 | 247.0 | 1.51 | 2.27 |
| `forest_drive` | 90 | 171.4 | 225.0 | 235.0 | 1.39 | 1.92 |
| `low_crawl` | 90 | 183.9 | 248.0 | 312.0 | 1.62 | 3.10 |
| `rain_headlights` | 60 | 181.6 | 246.0 | 272.0 | 1.53 | 1.91 |

All desktop physics solver timings sit well below the 2.0 ms flagship budget (`0.18 ms` avg, `0.31 ms` p99). Real Android GPU frame times, VRAM usage, battery drain, and 30-minute thermal throttling remain to be captured on physical ARM64 hardware using Perfetto and Android GPU Inspector.
