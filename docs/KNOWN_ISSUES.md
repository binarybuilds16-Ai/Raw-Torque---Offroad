# Known Issues & Pending Hardware Verification

- **Physical Android profiling unverified:** Desktop headless solver timing is verified (`~0.18 ms` avg), but GPU frame times, VRAM, battery drain, and 30-minute thermal throttling require testing on real ARM64 hardware (e.g., vivo V25 Pro) with Perfetto / Android GPU Inspector.
- **Placeholder vehicle meshes for new fleet rigs:** `Boreal SUV`, `Atlas 6×6`, `Warden Recovery`, and `Tundra Crawler` have distinct validated `.tres` physics specs (including 6-wheel kinematics for `Atlas 6×6`), while reusing existing `.glb` visuals until dedicated Blender assets are authored.
- **Android release signing & store compliance:** Debug APK export exists in `tools/android_debug.sh`; production signing keys, AAB export, privacy policy, and commercial asset license audit remain required before Google Play submission.
- **Online services disabled by design:** `game/services/optional_services.gd` keeps all cloud/auth/billing/ad flags `false` until approved.
