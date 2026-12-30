extends RefCounted

# Phase 13 — Optional online services interface (strictly OFFLINE-FIRST).
# No network calls, ads, billing SDKs, or Internet permissions are active.
# Future integrations require explicit configuration, privacy compliance, and approval.

const INTEGRATIONS := {
	"google_play_games_auth": false,
	"cloud_save_backup": false,
	"leaderboards": false,
	"google_play_billing": false,
	"rewarded_ads": false,
	"cosmetic_iap": false,
	"remove_ads": false,
	"expansion_packs": false,
}

static func online_enabled() -> bool:
	for k in INTEGRATIONS:
		if INTEGRATIONS[k]: return true
	return false

static func sync_status() -> String:
	return "offline_only" if not online_enabled() else "online_configured"
