# Raw Torque : Offroad

**Beyond Roads. Beyond Limits.** A Binary Builds Android game.

The primary project is the game recovered from the verified v0.4.0 Android debug build. Open game/project.godot in Godot 4.8 stable, Compatibility renderer, Jolt Physics. Import once with `godot --headless --editor --path game --import` and run `tools/check.sh` on Linux. The check uses isolated player data. Start with `godot --path game` or use `godot --path game -- --lab` for the original physics lab.

See [recovery notes](docs/RECOVERY.md) for scope, provenance and limitations. The separate [lighting prototype](archive/lighting-lab/prototype/) is preserved for comparison. It is unrelated to player progression.

## Android preview 0.9.0

[ARM64 APK](https://raw.githubusercontent.com/binarybuilds16-Ai/Raw-Torque---Offroad/main/archive/android/RawTorque-0.9.0.apk) · [Parallel APK](https://raw.githubusercontent.com/binarybuilds16-Ai/Raw-Torque---Offroad/main/archive/android/RawTorque-0.9.0-parallel.apk) · [Checksums](archive/android/SHA256SUMS)

Use the standard APK for a new installation or to update the archived 0.5.0 or 0.6.1 previews, or the standard 0.7.1 or 0.8.0 preview. **Keep 0.7.0 installed.** Its certificate differs. Install the parallel APK alongside it as Raw Torque 2.0 Test. That package has a separate profile and cannot import existing progress. Both packages are offline debug builds.

Use the parallel APK to update the parallel 0.7.1 or 0.8.0 installation. Try the Bridge Sprint under Classic Contracts to inspect the bridge, or First Tracks under Challenges to explore the ford.

![Home screen with Mica at Mossgate](docs/preview09/home.png)

Drag the vehicle on Home to inspect it. Pinch in the garage to zoom. During a drive, tap the minimap, select a point or destination and use Back to resume. Tap the same destination again to clear the pin. A pin lasts for the session and leaves the active contract and recovery point alone.

[Loading screen](docs/preview09/loading.png) · [Trail map](docs/preview09/map.png) · [Atlas on Mossgate bridge](docs/mossgate-bridge.png)

Open Garage → Fleet or Upgrades, Settings → Touch Setup, and Challenges → Classic Contracts. Tap the camera icon while driving to cycle views.

To reproduce the parallel build, use a separate clean checkout. Change the package ID from `com.binarybuilds.rawtorque.preview` to `com.binarybuilds.rawtorque.parallel` in game/export_presets.cfg and the verification in tools/android_debug.sh. Set the preset package name to Raw Torque 2.0 Test. Import and build as usual, then append -parallel to the APK filename.

## Android preview 0.6.1

[Download the 0.6.1 ARM64 APK](https://raw.githubusercontent.com/binarybuilds16-Ai/Raw-Torque---Offroad/main/archive/android/RawTorque-0.6.1.apk) · [SHA-256](archive/android/SHA256SUMS) · [Audit and build instructions](docs/AUDIT.md)

This offline preview updates 0.5.0 and 0.6.0. Install over the existing preview to retain progress. Keep the original 0.4.0 separate. Back on Android Home exits the game. The account prototype is disabled on Android. Garage service now requires a successful save.

## Android preview 0.6.0

Run `tools/android_debug.sh` with the setup below to produce the ARM64 debug APK and ZIP in `build/`. The local preview uses the 0.5.0 package and signing identity. Keep the original 0.4.0 installed separately. Saves migrate to schema 6. Avoid downgrading after saving.

In Garage, drag the vehicle view or use Rotate View. Tap Light for Neutral, Ice or Sunset. In Settings, select reduced motion to suppress intro movement, home drift, camera roll and speed blur. Turning blur back on restores normal motion. See [graphics checks and device test plan](docs/SHOWROOM.md).

![Mica in the Ice studio](docs/studio.png)

## Android preview 0.5.0

[Download the ARM64 debug APK](https://raw.githubusercontent.com/binarybuilds16-Ai/Raw-Torque---Offroad/main/archive/android/RawTorque-0.5.0.apk) and compare its SHA-256 with [the checksum](archive/android/SHA256SUMS). Keep the original game installed. This build has a new debug certificate and separate application ID `com.binarybuilds.rawtorque.preview`. Android stores its progress separately. The preview starts a fresh profile. The account prototype has no server and the export omits Internet permission.

In Settings, try Sunset and Rain, select High or Ultra, then drive through the river on the main trail. Medium and above support optional speed blur. Use Low to keep rain without the extra camera pass. See [graphics notes](docs/GRAPHICS.md).

To rebuild on Linux use matching Godot 4.8 stable templates, a local debug keystore, Android SDK Platform 36, Build Tools 36.1.0, command-line tools and platform tools. Configure Java and Android paths in Godot editor settings, set ANDROID_HOME and run `tools/android_debug.sh` after import. Supply your own signing credentials outside Git. No release signing or store publishing is configured.

![Mossgate ford in rain](docs/rain.png)

[Home screen](docs/home.png) · [Garage](docs/garage.png)
