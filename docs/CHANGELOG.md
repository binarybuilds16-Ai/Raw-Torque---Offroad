# Changelog

## 0.7.1 (branch `feat/rt2-vertical-slice`)
- Wired all 8 fleet vehicles (`Mica`, `Alder`, `Tern`, `Kestrel`, `Boreal SUV`, `Atlas 6×6`, `Warden Recovery`, `Tundra Crawler`) live across `profile.gd`, `main.gd`, `showroom.gd`, `headlights.gd`, and `dashboard.gd` (with 6 visual wheel hubs & 6 showroom contact shadow pads for `Atlas 6×6`, skipping unowned `Kestrel`).
- Fixed out-of-bounds crash in `headlights.gd` and `showroom.gd` when selecting models `4..7`.
- Wired `camera.cycle_mode()` (`Chase → Hood → Cockpit → Inspection`), manual shift (`M`/`E`/`Z`), front/center diff locks (`U`/`I`), tyre pressure (`P`), and Casual/Simulation mode (`O`) with live HUD badges.
- Connected `DynamicEnvironment` to `car.weather_grip` so rain/storm/fog alter traction even on lowest graphics tiers.
- Added `docs/IMPLEMENTATION_CLASSIFICATION.md` and `game/tests/live_integration.gd` (all 6 automated suites pass with zero errors).
- Rebuilt and verified ARM64 preview APK `RawTorque-0.7.1.apk` (`versionCode=11`).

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
