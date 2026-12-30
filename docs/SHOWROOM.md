# Android cinematic pass 0.6

## Roadmap prepared before implementation

1. Use the saved 0.5.0 frames at 960 × 540 as a baseline. Keep Godot 4.7.2 Compatibility, Jolt, GLB imports, Godot materials and native input. No website dependencies or new online service are needed. Preserve the amber controls, landscape layout, Barlow fonts and save data.
2. Rebuild the vehicle bay as a procedural photography stage. Replace repeated wall and seam nodes with a continuous curved backdrop and instanced architecture. Shade a machined turntable, add soft contact darkening and accent lighting. Improve suspension geometry and vehicle materials. Provide touch lighting and a damped turn with a reduced motion setting.
3. Preserve the existing HDR sky, instanced forest LODs, fog, shadows, GPU rain, film pass and optional peripheral speed blur. Use local glow around emissive sources and bounded shafts in bad weather. Avoid costly depth blur, screen-space AO and full volumetric ray marching. Reserve the second camera for the flat river. Inspect costly passes and reduce work when idle.
4. Replace permanent quality reductions with a measured feedback loop. Allow recovery after sustained headroom, avoid rapid oscillations, honor manual choices and keep fixed-step physics independent. Verify migrations, input, route transitions, tier switching, viewport layout and export. Compare visible draw calls with the same camera path. Use a physical device for thermal and 60 Hz validation.

## Implementation and checks

The bay uses a continuous wall shader, MultiMesh ribs and a procedural deck with contact shading. The vehicle shares coil geometry across suspension units. Weather shafts and localized additive lamp halos approximate scattering and bloom without a screen-wide blur. Marker posts use 64 m batches for culling. The river reuses its previous reflection when the camera is stationary, so changes in reflected objects can lag until camera movement. Menu rendering is capped at 30 FPS with static HUD redraws limited to changes. It still renders the 3D scene.

Auto samples frame intervals over three seconds. Below 84% of target or over 24% late frames costs one tier. After a drop it waits 24 seconds and requires four good windows to regain a tier. Manual graphics choices bypass the loop. This measures frame pacing, not GPU time.

Run tools/check.sh after import. Recovery and layout suites passed in Godot 4.7.2, covering schema 4 and 5 upgrades, simulated frame intervals, vehicle travel, reduced motion, garage lighting, simultaneous steering and throttle and control bounds at 1280 × 720, 1600 × 720 and 1280 × 960. For captures run:

    godot --path game --resolution 960x540 --fixed-fps 60 --audio-driver Dummy --script res://tests/render.gd

| Main viewport visible draws | 0.5.0 | 0.6.0 | Reduction |
| --- | ---: | ---: | ---: |
| Home | 391 | 308 | 21% |
| Garage entry | 481 | 172 | 64% |
| Rainy ford, Ultra | 580 | 441 | 24% |

These are individual snapshots on Mesa llvmpipe with a fixed simulation clock. Counts exclude the secondary reflection viewport and shadow passes. The new run also cycles studio lighting and switches vehicles and back before the ford. These results cannot establish device FPS, power use or GPU savings.

The ARM64 debug export passed signature and 16 KB zip alignment checks. The signing certificate matches 0.5.0. Before release, test an in-place upgrade, process death and resume, screen cutouts, real touch gestures and sustained 30/60 Hz pacing on low and high tier Android devices. Measure memory and GPU time during repeated garage transitions and a 20-minute rainy drive. Check reflections, shader startup stalls and readability outdoors.
