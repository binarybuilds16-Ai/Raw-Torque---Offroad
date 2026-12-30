extends RefCounted

# Phase 13 — Offline-first backend adapter boundary.
# Keeps ALL network/auth/cloud/billing/ad integrations DISABLED by default.
# Provides deterministic local conflict resolution and offline score queueing so
# future approved services plug in without rewriting gameplay or save logic.

const OFFLINE_MODE := true
const MAX_QUEUED_SCORES := 64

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

static var score_queue: Array[Dictionary] = []

static func online_enabled() -> bool:
	if OFFLINE_MODE: return false
	for k in INTEGRATIONS:
		if INTEGRATIONS[k]: return true
	return false

static func sync_status() -> String:
	return "offline_only" if not online_enabled() else "online_configured"

static func resolve_save_conflict(local_record: Dictionary, remote_record: Dictionary) -> Dictionary:
	# Deterministic conflict resolver: prefer higher generation; break ties by SHA-256 presence.
	var l_gen := int(local_record.get("generation", -1))
	var r_gen := int(remote_record.get("generation", -1))
	if r_gen > l_gen and not str(remote_record.get("sha256", "")).is_empty():
		return {"winner": "remote", "record": remote_record}
	return {"winner": "local", "record": local_record}

static func queue_score(challenge_id: String, ticks: int, rating: String) -> bool:
	if challenge_id.is_empty() or ticks <= 0: return false
	if score_queue.size() >= MAX_QUEUED_SCORES:
		score_queue.remove_at(0)
	score_queue.append({
		"challenge_id": challenge_id,
		"ticks": ticks,
		"rating": rating,
		"synced": false,
		"timestamp": Time.get_unix_time_from_system(),
	})
	return true

static func flush_queue_offline() -> int:
	return score_queue.size()

static func clear_queue() -> void:
	score_queue.clear()

static func entitlement_active(product_id: String, local_owned: Array) -> bool:
	# Offline-first: honor locally persisted unlocks only until billing is enabled.
	return product_id in local_owned
