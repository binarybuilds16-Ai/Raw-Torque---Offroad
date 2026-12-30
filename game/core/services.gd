extends RefCounted

class Billing:
	func purchase(_product: String, _transaction: String) -> bool: return false
	func restore() -> Array: return []

class Ads:
	func offer(_placement: String, _scene: String, _attempt: String) -> bool: return false

class MockBilling extends Billing:
	var owned: = {}
	var receipts: = {}
	func purchase(product: String, transaction: String) -> bool:
		if product not in ["remove_ads", "paint_pack"] or transaction == "" or receipts.has(transaction): return false
		receipts[transaction] = product
		owned[product] = true
		return true
	func restore() -> Array: return owned.keys()

class MockAds extends Ads:
	var billing: Billing
	var allowed: = false
	var attempts: = {}
	var interstitials: = false
	func _init(provider: Billing):
		billing = provider
	func offer(placement: String, scene: String, attempt: String) -> bool:
		if not allowed or scene != "garage" or attempt == "" or attempts.has(attempt): return false
		if placement == "interstitial" and ( not interstitials or "remove_ads" in billing.restore()): return false
		if placement not in ["rewarded", "interstitial"]: return false
		attempts[attempt] = placement
		return true
