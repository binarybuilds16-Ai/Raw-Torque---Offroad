# Raw Torque : Offroad | Lighting Lab

This is an isolated graphics experiment for Binary Builds. It does not contain the missing game. Keep the original installation and its private data intact. Never overwrite a recovered project with this directory.

Open game/project.godot in Godot 4.7.2 Compatibility. Drag to orbit. Cruise toggles automatic travel on a repeating road. Rain toggles wetness, particles and fog density. Eco disables dynamic shadows, reflected camera and lamp cones. Blur is an optional speed-driven screen effect. Front and Rear reset the camera.

Run tools/check.sh for import and toggle checks. Run godot --path game --script res://tests/render.gd with a display for a screenshot at /tmp/lab.png. Set ANDROID_HOME and the editor's Android SDK, Java and debug signing paths before running tools/android_debug.sh with Android Build Tools 36.0.0 and matching Godot templates.

## Recovery handoff

Preserve any supplied archive unchanged. Inspect paths before extraction into a fresh directory. Prefer original source with AGENTS.md, documentation, tests and version history. For an APK, inspect the app ID, signer, version and file digest, then recover available resources separately. A packaged build can omit source comments, tools, backend, tests, original imports and editor data. Verify a baseline before porting visual effects.

The flat road uses a reflected camera across y=0 with layer 2 excluded. For uneven terrain limit the mirror to level pools. Keep the film pass below the HUD. Drive blur from actual camera motion and respect reduced-motion settings. Pool lamp lights near the vehicle and profile the reflection pass and transparent overdraw on real devices before enabling by default.

The SUV, vegetation and street are procedural placeholders. Wheel meshes are static. Light shafts use translucent cones, not volumetric scattering. Blur is radial. Cruise loops at 144 m with a discontinuity in surrounding foliage. No physics, save data, accounts, branding files or payments are included.
