# Security & Offline-First Policy

- **No Internet permission in Android preview exports.**
- **No active billing, ad SDKs, or cloud backends.** See `game/services/optional_services.gd` — all flags are `false`.
- **Save integrity:** Dual-slot JSON writes with SHA-256 verification, generation bounds, and read-only lock when newer unsupported schemas are detected.
- **Credentials & signing keys:** Never commit keystores, passwords, API tokens, or service-account JSON files to Git.
