# Raw Torque : Offroad 2.0 — Development Progress

| Phase | Area | Status | Notes |
| :--- | :--- | :--- | :--- |
| 0 | Architecture & Foundation | Complete | `docs/ARCHITECTURE.md`, `docs/BENCHMARKS.md`, `AGENTS.md` |
| 1 | Engine & Performance Benchmarking | Desktop Baseline Complete | `benchmarks/bench_runner.gd`, `benchmarks/budgets.json`, `docs/BENCHMARK_REPORT.md` (Android device session pending) |
| 2 | Advanced Modular Vehicle Physics | Core Complete | Modular engine, transmission, suspension, tyre, winch/damage; 4×4 & 6×6 support |
| 3 | Camera, Controls & HUD | Core Complete | Cockpit + cycle camera modes, `control_config.gd`, clinometer & multi-wheel telemetry |
| 4 | Terrain & Surface Simulation | Core Complete | Sparse mud deformation grid & 14-type obstacle library |
| 5 | Mossgate Reconstruction | Planned (Asset Phase) | Existing Mossgate chunk scene preserved; Blender/PBR upgrades pending |
| 6 | Graphics & 7 Quality Modes | Config Complete | `graphics/quality_presets.gd` (Auto + Potato..Ultra) |
| 7 | Vertical Slice (10 Challenges) | Data Complete | 10 Mossgate vertical-slice challenges defined and validated |
| 8 | Seamless Open-World Streaming | Core Complete | `chunk_streamer.gd` velocity lookahead, LOD rings & memory cap |
| 9 | Fleet Expansion & Customization | Core Complete | 8 validated vehicles (incl. Atlas 6×6) & 10-category customization catalog |
| 10 | Career, Economy & 100+ Challenges | Core Complete | 100 validated challenges, procedural generator, 60 career levels |
| 11 | Regional World Expansion | Core Complete | `region_registry.gd` — 8 bidirectionally connected Wild Frontier regions |
| 12 | Living World, AI & Persistence | Core Complete | Distance-tiered `traffic_sim.gd` & bounded versioned `world_state.gd` |
| 13 | Weather, Audio & Services | Core Complete | `dynamic_environment.gd`, `audio_director.gd`, offline-first `optional_services.gd` |
| 14 | Production Optimization & Release | Checklist Ready | See `docs/TESTING.md`, `docs/KNOWN_ISSUES.md`, and `docs/RELEASE_CHECKLIST.md` |

All automated suites are executed via `tools/check.sh`.
