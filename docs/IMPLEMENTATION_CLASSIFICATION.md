# Enhancement Classification — Raw Torque : Offroad 2.0

Classification of every requested enhancement against our mobile-first Godot 4.8 (GL Compatibility + Jolt Physics) offline Android target.

| System / Feature | Classification | Status | Rationale |
| :--- | :--- | :--- | :--- |
| Rigid-body vehicle physics, fixed timestep, spring-damper suspension, 4×4/6×6 support | **Required** | Implemented & verified | Core simulation pillar (`suv.gd`, `drivetrain/`, `suspension/`, `tyres/`, `recovery/`). |
| Diff locks (front/rear/center), low range, HDC, manual/auto gearshift, tyre pressure | **Required** | Implemented & wired | Wired to live vehicle actions & HUD readouts. |
| Weather physics separated from visual particles/reflections | **Required** | Implemented & wired | `DynamicEnvironment` drives `car.weather_grip` regardless of graphics tier. |
| Persistent sparse mud deformation & obstacle library | **Required** | Core implemented | Bounded sparse grid (`MAX_CELLS = 8192`) keeps Android memory predictable. |
| Multitouch camera & controls (Chase, Hood, Cockpit, Inspection) | **Required** | Implemented & wired | `orbit.gd` `cycle_mode()` wired; `control_config.gd` validated. |
| Dual-slot atomic SHA-256 offline saves & migration | **Required** | Implemented & verified | Zero data loss across schemas 0–6; expanded to 8 vehicles (`0..7`). |
| Adaptive graphics & low-end presets | **Required** | Core implemented | Hysteresis + cooldown governor in `adaptive.gd`; 7-mode table in `quality_presets.gd`. |
| Android ARM64 debug APK pipeline | **Required** | Verified | `RawTorque-0.7.x.apk`, 16 KB aligned, v2/v3 signed, zero Internet permission. |
| Procedural 3D meshes for new fleet rigs (incl. Atlas 6×6) | **Recommended** | Implemented & wired | Distinct silhouettes with `Paint`/`Glass`/`Lens`/`Lamp` overrides; 6 visual hubs live in Garage. |
| 100+ data-driven challenges, 8 Wild Frontier regions, 60 career levels | **Recommended** | Data/core implemented | Validated catalog + deterministic generator + bidirectional region graph. |
| Distance-tiered AI traffic & bounded world state | **Recommended** | Core implemented | `traffic_sim.gd` scales fidelity by player distance. |
| Dynamic day/night cycle & RPM-responsive audio director | **Recommended** | Core implemented | Lightweight clock and audio cue state ready for WAV/OGG banks. |
| Dedicated Blender vehicle models & Poly Haven PBR asset replacement | **Recommended** | Pending art pass | Requires external Blender authoring and source license ledger confirmation. |
| Optional cloud saves, Play Games, leaderboards, billing, rewarded ads | **Optional** | Offline adapter only | Kept strictly disabled (`OFFLINE_MODE = true`) pending approval & privacy review. |
| Heavy ray-traced GI, full-screen volumetric fog, continuous motion blur during technical crawling | **Unsuitable** | Excluded | Excessive GPU cost on mobile GL Compatibility GPUs and hurts crawling visibility. |
| Three.js / Capacitor rewrite | **Unsuitable** | Excluded | Existing Godot 4.8 + Jolt Physics Android export already meets budgets with ₹0 rewrite cost. |
| Heat distortion, shock diamonds, flight aerodynamics/stall | **Unsuitable** | Excluded | Not applicable to off-road ground vehicle simulation genre. |
