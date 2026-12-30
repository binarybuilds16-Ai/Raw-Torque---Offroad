# Testing & Verification

Run all automated suites on Linux with Godot 4.8 stable:

```sh
godot --headless --editor --path game --import
tools/check.sh
```

Suites executed by `tools/check.sh`:
1. `progression` — all 7 legacy routes, repeat trials, badges, store unlocks, schema backup/recovery, unsupported schema guard.
2. `recovery` — boot, schema 4/5/6 migration, studio lights, all legacy rigs, adaptive frame budget, headlights/rain/reflections, driving displacement, failed-service rollback, focus loss.
3. `layout` — HUD & menu geometry across `1280×720`, `1600×720`, and `1280×960`.
4. `systems_v2` — Phases 0–10 modular physics, 6×6 kinematics, diff locks, tyre pressure, winch/damage, control config, sparse mud deformation, obstacle library, 7 graphics presets, chunk streamer, 8-vehicle fleet, customization, 100-challenge catalog, procedural generator, 60-level economy.
5. `systems_v2_expansion` — Phases 11–13 Wild Frontier 8-region graph, distance-tiered AI simulation, bounded versioned world state, dynamic weather & day/night cycle, audio director, offline-first optional services.
