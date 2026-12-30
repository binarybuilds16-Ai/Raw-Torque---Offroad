# Raw Torque : Offroad 2.0 — Architecture & Foundation

**Binary Builds — Beyond Roads. Beyond Limits.**

This document establishes the Phase 0 baseline architecture, system boundaries, dependency map, coding standards, save migration policy, and asset licensing rules for evolving Raw Torque from the v0.6.1 prototype into Raw Torque 2.0.

## 1. Engine Decision

- **Primary engine:** Godot 4.8 stable (`4.8.stable.official.6b1d9928d`)
- **Renderer:** Compatibility (`gl_compatibility` / OpenGL ES 3.0) for broad Android GPU support
- **Physics engine:** Jolt Physics (`3d/physics_engine="Jolt Physics"`)
- **Primary language:** GDScript with typed data-driven `Resource` configs
- **Optional native path:** C++ GDExtension only for profiled hotspots
- **Rationale:** The active Android build and regression suite already run on Godot 4.8 + Jolt Physics. Retaining this foundation avoids a costly rewrite while delivering modular physics, streaming terrain, and adaptive graphics at ₹0 additional software cost.

## 2. Current v0.6.1 System Audit

| Layer | Existing Files | Coupling Notes | 2.0 Evolution |
| :--- | :--- | :--- | :--- |
| Entry & Loop | `boot.gd`, `main.gd` | `main.gd` orchestrates world, car, camera, HUD, lighting, river, rain, grading, and career directly | Delegate quality presets to `graphics/quality_presets.gd`, modular physics to `physics/*`, HUD layout to `controls/control_config.gd` |
| Vehicle Physics | `physics/suv.gd`, `physics/spec.gd`, `physics/fleet.gd` | `suv.gd` hardcoded 4-wheel arrays (`for i in 4:`) and coupled engine/transmission/tyre/suspension/winch logic | Split into `physics/drivetrain/`, `physics/suspension/`, `physics/tyres/`, and `physics/recovery/` with variable wheel count (4×4, 6×6) |
| Camera | `orbit.gd` | Supports Chase, Inspection, Hood | Add Cockpit view, smooth view transitions, partial horizon stabilization, low-angle wheel inspection |
| World & Terrain | `world/mossgate.gd`, `world/chunk.gd`, `world/surfaces.gd` | All 130 chunks generated synchronously/frame-sliced at startup; no sparse mud deformation persistence | Add `terrain/deformation.gd` (sparse rut grid), `world/obstacles/obstacle_library.gd`, and `world/streaming/chunk_streamer.gd` |
| Missions & Career | `core/jobs.gd`, `core/career.gd`, `core/economy.gd` | 7 static routes; max level 10 | Preserve all 7 legacy route IDs for save compatibility; add `missions/challenge_catalog.gd` (100+ validated challenges + procedural generator) and 60-level progression |
| Graphics | `core/adaptive.gd`, `main.gd` (`quality()`) | 5 manual tiers + Auto (0..5) | Expand to 7 modes (`Auto`, `Potato`, `Ultra Low`, `Low`, `Medium`, `High`, `Ultra`) in `graphics/quality_presets.gd` |
| Storage | `core/profile.gd` | Dual-slot checksummed atomic JSON (schema 6) | Preserve schema 0–6 migration path; extend safely without invalidating older saves |
| UI & Controls | `ui/panel.gd`, `ui/screens.gd`, `ui/dashboard.gd` | Fixed HUD button rects; basic multitouch | Add `controls/control_config.gd`, inclination indicator, diff/drivetrain badges, simulation telemetry |

## 3. Target Repository Architecture

```text
Raw-Torque---Offroad/
├── game/
│   ├── core/                # Adaptive governor, career, economy, jobs, profile, services
│   ├── physics/
│   │   ├── drivetrain/      # Engine torque/RPM, transmission, transfer case, differentials
│   │   ├── suspension/      # Spring/damper, anti-roll, independent & solid-axle solver
│   │   ├── tyres/           # Slip angle, pressure, friction circle, mud sink, water buoyancy
│   │   └── recovery/        # Winch force solver, mechanical damage, rollover, difficulty modes
│   ├── terrain/             # Sparse persistent mud deformation grid
│   ├── world/
│   │   ├── streaming/       # Predictive spatial chunk streamer & LOD rings
│   │   └── obstacles/       # Reusable obstacle library & difficulty ratings
│   ├── missions/            # 100+ validated challenge catalog & procedural generator
│   ├── garage/              # Comprehensive vehicle customization & trade-offs
│   ├── controls/            # Customizable mobile control layout & sensitivity config
│   ├── graphics/            # Centralized 7-mode graphics quality presets
│   ├── tests/               # Headless automated verification suites
│   ├── ui/                  # HUD, menus, showroom, screens
│   └── art/                 # Models, shaders, textures, fonts, HDR sky
├── benchmarks/              # Repeatable benchmark runner & tier budgets
├── docs/                    # Architecture, audit, graphics, benchmark reports
├── tools/                   # Verification & Android export scripts
└── archive/                 # Historical APKs and lighting lab prototype
```

## 4. Coding & Testing Standards

1. **Deterministic simulation:** Physics must remain independent of graphics preset and frame rate (`--fixed-fps 60`).
2. **Backward compatibility:** Never delete or rename legacy save keys or route IDs (`trail`, `trial`, `haul`, `climb`, `north`, `frost`, `dunes`). Add schema migrations with checksum validation.
3. **Bounds validation:** Every `Resource` spec (`Spec.valid()`), challenge catalog entry, and control config must validate numeric ranges and invariants.
4. **No hardcoded wheel counts:** New physics, telemetry, and suspension code operates on `wheel_count` (supporting 4×4, 6×6, and future multi-axle rigs).
5. **Automated gates:** Every phase must pass `tools/check.sh` with zero `ERROR:` lines in Godot logs and explicit `PASSED` assertions.

## 5. Asset Acquisition & Licensing Strategy

- Prefer procedural meshes/shaders and in-house Blender exports (₹0 cost).
- Record provenance and license for every bundled texture, font, HDRI, and audio asset in `ASSET_LICENSES.md` and `game/NOTICES.txt`.
- Avoid proprietary or unverified third-party assets.

## 6. Recovery & Rollback Policy

- Tag/retain the v0.6.1 commit (`69420c2`) and archived APK (`archive/android/RawTorque-0.6.1.apk`) as the known-good recovery point.
- Validate save slot rollback (`profile.gd` dual-slot `.0`/`.1` with SHA-256 integrity checks) in every progression test run.
