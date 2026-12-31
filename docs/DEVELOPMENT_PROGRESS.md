# Raw Torque : Offroad 2.0 — Development Progress

## 0.8.0 · Mossgate terrain and scenery

- Phases 5 and 8 are in integration. The 130-cell map now retains coarse non-colliding terrain for the horizon and creates detailed terrain, tree groups and collision meshes around the player. The planner covers a 7 × 7 neighborhood plus velocity lookahead. The 3 × 3 safety area is built immediately, including during recovery. Other missing cells load one per physics tick. Coordinate seeds keep groves stable across eviction. Graphics changes propagate to existing and new tree groups.
- Added mixed birch and pine groves, ridged hills, curved shoreline, variable ford depth, shallows, stone clusters, planked bridge rails and supports, lodge detailing and site-specific signs. Twelve rock garden slabs use convex collision based on the visible stone shapes. Phase 4 now draws bounded tread impressions along wheel contact paths, including the Atlas middle axle. Visual prints are session-only. Phase 9 adds batched Atlas cab, chassis and bed trim.
- Godot 4.8 passed all five suites without error lines. The recovery suite verifies wheel contact after Summit, Salt, Bridge and Garage moves. A separate headless planner sweep sampled 402 positions along the two routes and observed a peak of 49 resident detailed cells. Run `godot --headless --path game --script ../tools/stream_sweep.gd --quit-after 180` and check for STREAM SWEEP PASSED. This verifies coverage, not traversal under vehicle physics. Software-rendered views inspected at 960 × 540 included Atlas, Bridge, Ford and Mud.
- Remaining work includes profiling Android frame spikes during chunk construction, budgeting asynchronous mesh preparation, improving horizon transitions and validating complete drives across both routes. Rocks outside the technical garden, bridge, verges and buildings still use static placement. No phone performance data or cross-session rut persistence is claimed.

## 0.7.1 integration checkpoint

- Phases 3 and 6 now run in the game. The camera button cycles chase, hood, driver-eye and inspection. Settings → Touch Setup offers nine independent adjustments. Auto can reach Potato and recover through Ultra. Saved graphics values use 0 for Auto and 1–6 for the six presets. The internal renderer still uses 0–5 for Potato through Ultra.
- Phases 7 and 10 expose ten Mossgate routes alongside seven Classic Contracts. First completions award the catalog coins, XP and reputation. Repeat payouts use the existing economy. Logging Contract requires a two-second stop at Timber. Lost Expedition and Mossgate Endurance disable manual reset and vehicle switching. Emergency out-of-bounds rescue remains enabled.
- Phase 9 exposes eight rigs in Garage → Fleet. The four new rigs are free for testing. The Kestrel still requires level 2 and 600 coins. Garage → Upgrades offers twelve parts across seven slots. Purchases and equipped parts belong to the selected vehicle. Stock restores its legacy setup. Drivetrain and expedition accessory slots remain pending.
- Profile schema 7 preserves dual-slot generation checks, SHA-256 and atomic writes. Schema 0–6 fixtures exercise migration and preset remapping. Legacy vehicle numbers and route keys remain unchanged. Avoid downgrading a migrated profile.
- Godot 4.8 stable passed PROGRESSION, RECOVERY, LAYOUT, SYSTEMS_V2 and SYSTEMS_V2_EXPANSION with zero error lines. Checks include simulated gate completion, eight rig switches with physics frames, Atlas six-hub garage and driving views, upgrade persistence, camera transitions and menu hitboxes at three aspect ratios. Software rendering revealed a garage wall blocking the Atlas camera. Adjusted the framing and confirmed the truck was visible.
- Pending checks include driving the routes end to end, vehicle interiors, physical Android cutouts, touch, save upgrades, thermal behavior and frame pacing. Current challenge mechanics use checkpoint routes. Lost Expedition has no separate stranded NPC yet. The 100-entry generator and regional streaming remain outside this integration.

| Phase | Area | Status | Notes |
| :--- | :--- | :--- | :--- |
| 0 | Architecture & Foundation | Complete | `docs/ARCHITECTURE.md`, `docs/BENCHMARKS.md`, `AGENTS.md` |
| 1 | Engine & Performance Benchmarking | Desktop Baseline Complete | `benchmarks/bench_runner.gd`, `benchmarks/budgets.json`, `docs/BENCHMARK_REPORT.md` (Android device session pending) |
| 2 | Advanced Modular Vehicle Physics | Core Complete | Modular engine, transmission, suspension, tyre, winch/damage; 4×4 & 6×6 support |
| 3 | Camera, Controls & HUD | Core Complete | Cockpit + cycle camera modes, `control_config.gd`, clinometer & multi-wheel telemetry |
| 4 | Terrain & Surface Simulation | Core Complete | Sparse mud deformation grid & 14-type obstacle library |
| 5 | Mossgate Reconstruction | In integration | Mixed groves, curved ford, bridge and lodge pass. Blender polish pending |
| 6 | Graphics & 7 Quality Modes | Config Complete | `graphics/quality_presets.gd` (Auto + Potato..Ultra) |
| 7 | Vertical Slice (10 Challenges) | Data Complete | 10 Mossgate vertical-slice challenges defined and validated |
| 8 | Seamless Open-World Streaming | In integration | Active Mossgate terrain ring with bounded residency and predictive loading |
| 9 | Fleet Expansion & Customization | Core Complete | 8 validated vehicles (incl. Atlas 6×6) & 10-category customization catalog |
| 10 | Career, Economy & 100+ Challenges | Core Complete | 100 validated challenges, procedural generator, 60 career levels |
| 11 | Regional World Expansion | Core Complete | `region_registry.gd` — 8 bidirectionally connected Wild Frontier regions |
| 12 | Living World, AI & Persistence | Core Complete | Distance-tiered `traffic_sim.gd` & bounded versioned `world_state.gd` |
| 13 | Weather, Audio & Services | Core Complete | `dynamic_environment.gd`, `audio_director.gd`, offline-first `optional_services.gd` |
| 14 | Production Optimization & Release | Checklist Ready | See `docs/TESTING.md`, `docs/KNOWN_ISSUES.md`, and `docs/RELEASE_CHECKLIST.md` |

All automated suites are executed via `tools/check.sh`.
