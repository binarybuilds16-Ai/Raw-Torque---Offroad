# Phase 14 — Production Optimization & Release Checklist

## Technical Audit
- [ ] Profile memory leaks across 30+ minute Android driving sessions
- [ ] Audit draw calls, texture duplication, and shader compilation stutter on real GPUs
- [ ] Validate terrain chunk streaming stalls under rapid movement
- [ ] Measure thermal throttling and battery drain on reference device (vivo V25 Pro)
- [ ] Verify APK / AAB size against `benchmarks/budgets.json`

## Reliability Testing
- [x] Dual-slot save migration & corrupted-save recovery (`game/tests/progression.gd`, `game/tests/recovery.gd`)
- [x] Focus loss / pause input release & trial invalidation (`game/tests/recovery.gd`)
- [x] Offline gameplay with zero active network calls (`game/services/optional_services.gd`)
- [ ] Fresh install, in-place upgrade, low-storage, and process-death tests on Android hardware

## Release Preparation
- [ ] Release keystore signing configured outside Git
- [ ] Android App Bundle (`.aab`) export validated
- [ ] Privacy policy published and Play Store data-safety form completed
- [ ] Commercial license verification completed for all bundled assets in `ASSET_LICENSES.md`
- [ ] Device compatibility report and final release notes finalized
