# Commercial Asset License Audit

This ledger audits every bundled runtime asset in `game/` for provenance and commercial-release readiness.

| Asset | Type | Source / Provenance | Commercial Clearance Status | Action Required |
| :--- | :--- | :--- | :--- | :--- |
| `game/art/mossgate_dawn.png` | Loading artwork | Generated with OpenAI image generation for this project, original prompt, no external reference assets | Generated media, no third-party stock licence | Review applicable usage terms and branding before commercial distribution |
| `game/art/BarlowCondensed-ExtraBoldItalic.ttf` | Font | Barlow Condensed (SIL OFL 1.1) | Cleared (preserve license notice in `game/NOTICES.txt`) | None |
| `game/art/BarlowCondensed-SemiBold.ttf` | Font | Barlow Condensed (SIL OFL 1.1) | Cleared (preserve license notice in `game/NOTICES.txt`) | None |
| `game/art/forest_ground_04.jpg` | Texture | Identified as Poly Haven CC0 in project history | Pending re-verification against original download manifest | Archive source URL + checksum |
| `game/art/grass_path_2.jpg` | Texture | Identified as Poly Haven CC0 in project history | Pending re-verification against original download manifest | Archive source URL + checksum |
| `game/art/rocky_terrain.jpg` | Texture | Identified as Poly Haven CC0 in project history | Pending re-verification against original download manifest | Archive source URL + checksum |
| `game/art/sky.hdr` | HDRI Sky | Identified as Poly Haven CC0 in project history | Pending re-verification against original download manifest | Archive source URL + checksum |
| `game/art/mica.glb`, `alder.glb`, `tern.glb`, `kestrel.glb`, `wheel.glb`, `bog.glb`, `rack.glb` | 3D Meshes | Recovered from v0.4.0 APK; authoring files unavailable | **Unverified** — no license ledger on file | Verify ownership or replace with authored Blender assets |
| `game/art/boot.png`, `game/mark.svg` | Branding | Supplied inside v0.4.0 APK | **Unverified** | Confirm original Binary Builds high-res brand source |
| `game/physics/vehicle_meshes.gd` | Procedural 3D | Authored in project code (Raw Torque 2.0) | Cleared (100% original code) | Optional Blender polish pass later |
| `game/art/*.gdshader`, `game/world/*.gdshader` | Shaders | Authored in project code | Cleared (100% original code) | None |
| `game/physics/coilover.gd` | Procedural 3D | Authored in project code | Cleared (100% original code) | None |

> **Honesty notice:** This audit does not claim commercial clearance for recovered GLB/branding files whose external authoring ledgers are absent. Reconcile or replace unverified assets before Play Store publication.
