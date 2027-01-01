# Changelog

## 0.9.0 — Mossgate dawn

- Added an illustrated loading screen with stage progress, a short optional reveal and no forced wait after initialization.
- Reframed the live home vehicle, added drag inspection, driver stats and navigation icons. Added garage pinch zoom, revised window reflections and extended the southern forest edge.
- Added a full trail map with 16 selectable locations, a HUD shortcut, direction markers and independent session pins. Added engine health and low fuel or critical hull warnings.
- Preserved save schema 7 and offline operation. ARM64 preview version code 13.

## 0.8.0 — Mossgate preview

- Connected predictive terrain loading, checkpoint preloading, eviction and low-detail horizon meshes.
- Reworked the river, ford, bridge, woodland, rock garden, trail ruts and lodge exteriors.
- Added contact-aligned tyre prints, rear-axle spray and Atlas 6×6 mechanical trim.
- Added terrain regression checks and a standalone route sweep. Retained save schema 7, legacy missions and fleet order. ARM64 debug version code 12.

## 0.7.1 — Android gameplay preview

- Connected Fleet, Workshop, Touch Setup, seven graphics modes, camera cycling and ten Mossgate challenges to live play.
- Added variable showroom wheel arrays, contact shadows, rear axles and vehicle-specific lighting positions. Corrected Atlas garage framing and servicing of large fuel tanks.
- Added schema 7 migration for controls, parts, reputation and inserted graphics tier. Kept all seven original contracts and existing vehicle indices.
- Added integration checks to the existing suites. Updated the invalid-preset and future-schema fixtures for the new upper bounds.
- ARM64 preview code 11 uses the 0.6.1 debug signer. The 0.7.0 certificate is different. Use the parallel package for a fresh profile alongside that installation.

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
