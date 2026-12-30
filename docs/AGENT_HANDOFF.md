# Raw Torque : Offroad 2.0 — Agent Handoff Guide

**For:** Codex, Antigravity, or any AI coding agent connected to `binarybuilds16-Ai/Raw-Torque---Offroad`.
**Baseline commit:** `e73d731` on `main` (Godot 4.8 stable, GL Compatibility, Jolt Physics).

## 1. Read First
1. `AGENTS.md` — mandatory session workflow and non-negotiable constraints.
2. `docs/ARCHITECTURE.md` — system boundaries and directory layout.
3. `docs/DEVELOPMENT_PROGRESS.md` — phase-by-phase status (Phases 0–14).
4. `docs/KNOWN_ISSUES.md` — honest list of pending hardware, art, and signing items.
5. `docs/ASSET_LICENSE_AUDIT.md` — commercial clearance status for every asset in `game/`.

## 2. Current State (Verified on Godot 4.8 Stable)
All 5 headless suites pass via `tools/check.sh` with zero `ERROR:` lines:
- `PROGRESSION PASSED` — legacy 7 routes, repeat trials, badges, store unlocks, dual-slot SHA-256 save backup/migration (schemas 0–6).
- `RECOVERY PASSED` — boot, migration, studio lights, adaptive governor, driving displacement (`4.4914 m`, `4.6647 m/s`), failed-service rollback, focus loss.
- `LAYOUT PASSED` — UI geometry at `1280×720`, `1600×720`, `1280×960`.
- `SYSTEMS_V2 PASSED` — Phases 0–10 modular systems.
- `SYSTEMS_V2_EXPANSION PASSED` — Phases 11–13 systems, procedural 3D meshes, and offline-first backend adapters.

Headless desktop benchmark (`benchmarks/bench_runner.gd`, see `docs/BENCHMARK_REPORT.md`):
- Load: `1857.9 ms` | Static RAM: `166.73 MB` | Physics solver: `171.4–183.9 μs` avg (`0.31 ms` p99).
- **Physical Android GPU/thermal metrics are NOT yet measured.** Never fabricate them.

## 3. Map of Raw Torque 2.0 Modules
- **Physics (4×4 & 6×6):** `game/physics/suv.gd` delegating to:
  - `game/physics/drivetrain/engine.gd`, `transmission.gd`
  - `game/physics/suspension/suspension.gd`
  - `game/physics/tyres/tyre_model.gd`
  - `game/physics/recovery/winch_damage.gd`
  - `game/physics/vehicle_meshes.gd` (procedural shells for rigs 4–7)
  - `game/physics/fleet.gd` (8 validated rigs: `Mica`, `Alder`, `Tern`, `Kestrel`, `Boreal SUV`, `Atlas 6×6`, `Warden Recovery`, `Tundra Crawler`)
- **Camera & Controls:** `game/orbit.gd` (chase/hood/cockpit/inspection + `cycle_mode()`), `game/controls/control_config.gd`, `game/ui/panel.gd` (clinometer + variable wheel telemetry).
- **Terrain, Streaming & Regions:** `game/terrain/deformation.gd`, `game/world/obstacles/obstacle_library.gd`, `game/world/streaming/chunk_streamer.gd`, `game/world/regions/region_registry.gd` (8 Wild Frontier regions, `12.3 km²` target).
- **Missions, Garage & Career:** `game/missions/challenge_catalog.gd` (10 vertical slice + 100 validated challenges + deterministic generator), `game/garage/customization.gd` (10 categories), `game/core/economy.gd` (60 levels + Bronze/Silver/Gold ratings).
- **Living World, Weather, Audio & Services:** `game/ai/traffic_sim.gd`, `game/storage/world_state.gd`, `game/world/dynamic_environment.gd`, `game/audio/audio_director.gd`, `game/services/optional_services.gd` (strictly `OFFLINE_MODE = true`).
- **Graphics & Benchmarks:** `game/graphics/quality_presets.gd` (7 modes: Auto + Potato..Ultra), `benchmarks/bench_runner.gd`, `benchmarks/budgets.json`, `benchmarks/rt_perfetto.pbtxt`.
- **Android Scripts:** `tools/doctor.sh`, `tools/check.sh`, `tools/android_debug.sh`, `tools/android_release.sh`, `tools/profile_android.sh`.

## 4. Non-Negotiable Rules
1. Keep **Godot 4.8 stable**, **GL Compatibility**, and **Jolt Physics**.
2. Keep the app **offline-first**: do NOT add Internet permission, ads, or billing SDKs without explicit owner approval.
3. Preserve **dual-slot atomic SHA-256 saves**, schemas 0–6 migration, and legacy route IDs (`trail`, `trial`, `haul`, `climb`, `north`, `frost`, `dunes`) + fleet indices `0..3`.
4. Never commit `build/` artifacts, keystores, passwords, or unintended `.import` churn.
5. Always run `tools/check.sh` and confirm zero `ERROR:` lines before committing.

## 5. High-Priority Next Tasks
1. **Rebuild & verify a new ARM64 debug APK** from `main` using `tools/android_debug.sh` (the archived `archive/android/RawTorque-0.6.1.apk` predates the 2.0 commits).
2. **Wire new 2.0 modules into active gameplay UI:**
   - Expose all 8 vehicles (`Boreal SUV`, `Atlas 6×6`, `Warden Recovery`, `Tundra Crawler`) in the Garage UI with safe unlock/preview rules.
   - Connect `game/controls/control_config.gd`, `game/orbit.gd` (`cycle_mode()`), `game/graphics/quality_presets.gd` (7 modes), `game/missions/challenge_catalog.gd` (10 vertical-slice challenges), and `game/garage/customization.gd` into menus/screens without breaking `layout.gd` or `progression.gd`.
3. **Physical Android profiling:** Run `tools/profile_android.sh` on a real ARM64 phone (e.g. vivo V25 Pro) and record real FPS/RAM/thermal results in `docs/BENCHMARK_REPORT.md`.
4. **Asset upgrades & license ledger:** Replace procedural shells with Blender models where desired and resolve unverified provenance items in `docs/ASSET_LICENSE_AUDIT.md`.
