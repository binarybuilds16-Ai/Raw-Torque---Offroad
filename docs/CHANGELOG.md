# Changelog

## 2.0-foundation (Phases 0–14)
- **Phases 0–1:** Added architecture docs, benchmarking procedures, Android tier budgets, headless benchmark runner, and desktop baseline report.
- **Phase 2:** Modularized vehicle physics into `drivetrain/`, `suspension/`, `tyres/`, and `recovery/` with 4×4/6×6 support, front/rear/center diff locks, manual shift, tyre pressure, and component damage.
- **Phase 3:** Added `control_config.gd`, Cockpit camera view with `cycle_mode()`, pitch/roll clinometer HUD, and variable wheel-count debug telemetry.
- **Phase 4:** Added sparse persistent mud deformation grid and 14-type obstacle library.
- **Phase 6:** Added centralized 7-mode graphics presets (`Auto`, `Potato`, `Ultra Low`, `Low`, `Medium`, `High`, `Ultra`).
- **Phases 7–10:** Added 10 vertical-slice challenges, 100 validated challenges + deterministic procedural generator, predictive chunk streamer, 8-vehicle fleet (including `Atlas 6×6`), 10-category customization catalog, and 60-level career economy with Bronze/Silver/Gold ratings.
- **Phase 11:** Added `region_registry.gd` defining the 8 bidirectionally connected Wild Frontier regions.
- **Phase 12:** Added distance-tiered `traffic_sim.gd` AI and bounded versioned `world_state.gd`.
- **Phase 13:** Added `dynamic_environment.gd`, `audio_director.gd`, and offline-first `optional_services.gd`.
- **Phase 14:** Added `AGENTS.md`, required documentation suite, release readiness checklist, and automated verification suites.

## 0.6.1
- Audited offline progression and controls, upgraded to Godot 4.8 stable, and verified ARM64 preview APK.
