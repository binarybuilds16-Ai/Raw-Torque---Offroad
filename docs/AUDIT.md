# Android preview audit · 0.6.1

Scope covers the active Godot project, data, player saves, game controls, renderer, build scripts, Android preset and package. The archived lighting prototype and historical APKs are reference material. No backend or payment provider is bundled.

## Reproduce on Linux

1. Install [Godot 4.8 stable](https://github.com/godotengine/godot/releases/tag/4.8-stable) and matching Android debug template. Use the standard Linux template directory. Set PATH so godot resolves to 4.8. The editor and template bundle were verified against GitHub release SHA-256 digests.
2. Set ANDROID_HOME and Godot's Java and Android SDK paths. The template export uses OpenJDK runtime 21.0.13, Android Platform 36, Build Tools 36.1.0, Android Command-line Tools 24.0 and Platform Tools 37.0.3. Use the Android SDK Manager to install these packages. The older 36.0.0 package fails the 4.8 export check. The replacement was checked against Google's SDK manifest. No Gradle build, Java compilation, plugin or Git LFS dependency is required for this debug export.
3. Configure a local Android debug key in editor settings. Keep credentials outside Git. A different key cannot update an installed preview. Use a separate application ID for independent testing.
4. From the repository root, run the following commands.

```sh
tools/doctor.sh
godot --headless --editor --path game --import
tools/check.sh
godot --path game --resolution 960x540 --fixed-fps 60 --audio-driver Dummy --script res://tests/render.gd
tools/android_debug.sh
```

The render check needs a display with OpenGL support. Screenshots are under build/new. The APK and ZIP are under build. The export script checks signatures, 16 KB alignment, package, ABI, notices, absence of test scripts and Internet permission, and ZIP contents.

## Fixes and regression coverage

- Back from Home used the same command as Continue. Android now exits from Home. Escape stays on Home. Cancellation releases a touch instead of pressing it again.
- Offline Android builds exposed an unreachable test login. Only desktop debug sessions explicitly started with `-- --local-account` can use the prototype. Use dummy credentials only.
- Vehicle service previously applied repairs before a failed save. The new path commits the mission reset first. Recovery and focus loss clear incomplete unloading time. Focus loss also cancels held controls and invalidates trial records.
- Profile writes now guard the generation limit and retain a private copy after committing. A successful repair clears stale warnings. Invalid graphics and conflicting motion settings are rejected. Tests cover schema 4/5 migration, damaged newest slot, newer unsupported schema, and retry after failed service.
- Progression tests exercise all seven routes through simulated gate visits, interrupted unloading, slower repeat trials, duplicate reward and purchase attempts, and all three store unlocks. Screen checks cover 11 states at 1280 × 720, 1600 × 720 and 1280 × 960. The physics test moves a vehicle under throttle and checks recovery. These tests do not drive every route end to end.

## Remaining release checks

Verify upgrades on ARM64 hardware, cutouts, Android Back, tilt, multitouch, pause and process death. Profile sustained GPU frame times, temperature and memory on real devices. Reconcile recovered asset provenance and third-party notices before commercial distribution. The debug APK is for testing only.

## Results

The three automated suites passed from a fresh Git tree imported with Godot 4.8.stable.official.6b1d9928d. The driving check recorded 4.49 m of travel in its throttle segment. Mesa llvmpipe rendered Home, the three studio lights, rainy ford and settings at 960 × 540. The virtual display could not change V-Sync. Main-view draw counts for Home, Garage entry and rain were 308, 172 and 441, unchanged from the 0.6.0 captures. These counts do not measure physical device FPS.

[Godot SDK requirements](https://github.com/godotengine/godot/blob/4.8-stable/editor/export/android_sdk_manager.cpp) mark NDK and CMake optional. They were omitted. The 4.7.2 installation was retained separately. Git integrity and staged whitespace checks passed. A basic scan of tracked paths and common credential patterns found no signing keys or secrets. This is not an independent security assessment.
