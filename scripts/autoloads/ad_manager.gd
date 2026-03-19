extends Node
## Ad SDK wrapper. Stubs for AdMob integration.
## Handles interstitial frequency capping and banner visibility.

const INTERSTITIAL_LEVEL_INTERVAL := 3
const INTERSTITIAL_COOLDOWN_SEC := 300.0  # 5 minutes between interstitials

signal ad_closed()

## False if premium user (no ads for paying customers).
var ads_enabled: bool = true
## Tracks completed levels for interstitial frequency.
var _interstitial_count: int = 0
## Timestamp of last interstitial shown.
var _last_interstitial_time: float = 0.0
## Whether a banner is currently visible.
var _banner_visible: bool = false

func _ready() -> void:
	_update_ads_enabled()
	# TODO: Initialize AdMob SDK with child-directed treatment (COPPA)
	# AdMob.set_child_directed(true)
	# AdMob.set_max_ad_content_rating("G")
	if OS.is_debug_build():
		print("[AdManager] Initialized (stub) — ads_enabled=%s" % str(ads_enabled))

## Call after premium state changes to disable ads.
func _update_ads_enabled() -> void:
	if StoreManager and StoreManager.is_premium:
		ads_enabled = false
		if _banner_visible:
			hide_banner()
	else:
		ads_enabled = true

## Notify that a level was completed; may trigger interstitial.
func on_level_completed() -> void:
	if not ads_enabled:
		return
	_interstitial_count += 1
	if _interstitial_count >= INTERSTITIAL_LEVEL_INTERVAL:
		if can_show_interstitial():
			show_interstitial()
			_interstitial_count = 0

## Returns true if cooldown has elapsed and ads are enabled.
func can_show_interstitial() -> bool:
	if not ads_enabled:
		return false
	var now: float = Time.get_unix_time_from_system()
	return (now - _last_interstitial_time) >= INTERSTITIAL_COOLDOWN_SEC

## Stub: show a fullscreen interstitial ad.
func show_interstitial() -> void:
	if not ads_enabled:
		return
	_last_interstitial_time = Time.get_unix_time_from_system()
	if OS.is_debug_build():
		print("[AdManager] show_interstitial (stub)")
	# TODO: Call AdMob interstitial
	# AdMob.show_interstitial()
	# For stub, emit ad_closed immediately
	_on_interstitial_closed()

## Stub: show a banner ad (e.g., on level select screen).
func show_banner() -> void:
	if not ads_enabled:
		return
	_banner_visible = true
	if OS.is_debug_build():
		print("[AdManager] show_banner (stub)")
	# TODO: AdMob.show_banner(AdMob.BANNER_BOTTOM)

## Hide the banner ad.
func hide_banner() -> void:
	_banner_visible = false
	if OS.is_debug_build():
		print("[AdManager] hide_banner (stub)")
	# TODO: AdMob.hide_banner()

func _on_interstitial_closed() -> void:
	ad_closed.emit()
