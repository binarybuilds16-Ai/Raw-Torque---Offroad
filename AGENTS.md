# AGENTS.md — Raw Torque : Offroad 2.0

Development workflow and guardrails for human and AI contributors working in this repository.

## Mandatory Session Workflow

1. Read `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_PROGRESS.md`, and `docs/KNOWN_ISSUES.md`.
2. Inspect `git status` and recent commits before editing.
3. Identify the active phase and acceptance criteria in `docs/ROADMAP.md`.
4. Implement the scoped subsystem cleanly without breaking legacy `res://` paths or save schemas.
5. Run `tools/check.sh` on Godot 4.8 stable and verify zero `ERROR:` lines and all `PASSED` markers.
6. Update `docs/DEVELOPMENT_PROGRESS.md` and `docs/CHANGELOG.md` for verified work.
7. Commit clean changes (do not commit `build/` artifacts or unintended `.import` churn) and push to GitHub.

## Non-Negotiable Constraints

- **Engine:** Godot 4.8 stable, GL Compatibility renderer, Jolt Physics.
- **Offline-first:** Never enable Internet permission, ads, or billing SDKs without explicit approval.
- **Save safety:** Preserve dual-slot atomic SHA-256 JSON saves and backward migration from schemas 0–6.
- **Variable wheel counts:** Physics and telemetry must support both 4×4 and 6×6 rigs.
- **Hardware honesty:** Never claim physical Android FPS/thermal results unless actually measured on device.
