# Architecture & Design Decisions (ADR Log)

1. **ADR-001 — Retain Godot 4.8 + Jolt Physics:** Avoid a rewrite to Three.js; existing Android exports, shaders, Jolt physics, and automated tests already run cleanly on Godot 4.8 stable at ₹0 additional cost.
2. **ADR-002 — Preserve Legacy Save Keys & Route IDs:** Keep `profile.gd` schema 0–6 migration and all 7 legacy route IDs intact while adding Raw Torque 2.0 modules incrementally.
3. **ADR-003 — Variable Wheel-Count Physics:** Remove 4-wheel hardcoding in `suv.gd`, suspension, transmission, and telemetry to support 6×6 heavy haulers (`Atlas 6×6`).
4. **ADR-004 — Sparse Bounded Terrain Deformation:** Use a cell-keyed sparse dictionary (`MAX_CELLS = 8192`) for mud/sand/snow ruts to keep Android memory bounded and chunk serialization trivial.
5. **ADR-005 — Offline-First Services Boundary:** Keep `optional_services.gd` strictly offline by default with zero network permissions or billing SDKs until separate approval.
