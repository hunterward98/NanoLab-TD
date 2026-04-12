extends Node
## Manages premium unlock state and in-app purchases.
## Stub implementation — actual SDK integration deferred to platform builds.

const PRODUCT_PREMIUM := "com.nanolab.td.premium"
const FREE_LEVEL_CAP := 10
const FREE_CHAPTER_CAP := 1

signal purchase_completed(success: bool)
signal premium_state_changed

## Whether the player has the full game unlocked.
var is_premium: bool = false
## Session-only flag — true when debug build auto-granted premium.
var dev_override_premium: bool = false
## True when running on Steam (paid app — always premium).
var is_steam: bool = false
## True when running on Android or iOS.
var is_mobile: bool = false

func _ready() -> void:
	_detect_platform()
	_load_premium_state()
	if OS.is_debug_build() and not is_premium:
		is_premium = true
		dev_override_premium = true

func _detect_platform() -> void:
	# OS.has_feature("steam") would be set by Steamworks GDExtension.
	is_steam = OS.has_feature("steam")
	is_mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	if is_steam:
		is_premium = true

func _load_premium_state() -> void:
	if is_steam:
		return  # Steam users always have premium
	if SaveManager.save:
		is_premium = SaveManager.save.is_premium

## Returns true if the given chapter (0-indexed) is available.
func is_chapter_available(chapter: int) -> bool:
	if is_premium:
		return true
	return chapter <= FREE_CHAPTER_CAP - 1  # Chapter 0 (Ch.1) is free

## Returns true if the given level (1-indexed) is available.
func is_level_available(level_num: int) -> bool:
	if is_premium:
		return true
	return level_num <= FREE_LEVEL_CAP

## Stub: initiate premium purchase via platform IAP.
func purchase_premium() -> void:
	if is_premium:
		purchase_completed.emit(true)
		return
	if is_steam:
		# Steam users bought the game — should not reach here
		is_premium = true
		purchase_completed.emit(true)
		return
	_stub_purchase()

## Stub: restore previous purchases (iOS requirement, Android optional).
func restore_purchases() -> void:
	if is_steam:
		is_premium = true
		purchase_completed.emit(true)
		return
	# TODO: Call platform restore API
	# For now, check save data
	if SaveManager.save and SaveManager.save.is_premium:
		is_premium = true
		purchase_completed.emit(true)
	else:
		push_warning("StoreManager: restore_purchases stub — no purchase found")
		purchase_completed.emit(false)

func _stub_purchase() -> void:
	# TODO: Replace with actual IAP SDK call
	# Google Play Billing / Apple StoreKit
	push_warning("StoreManager: purchase_premium stub — no SDK integrated")
	if OS.is_debug_build():
		# In debug builds, simulate successful purchase for testing
		_on_purchase_success()
	else:
		purchase_completed.emit(false)

## Toggle premium state for dev testing. Debug builds only.
func toggle_dev_premium() -> void:
	is_premium = not is_premium
	dev_override_premium = is_premium
	premium_state_changed.emit()

func _on_purchase_success() -> void:
	is_premium = true
	if SaveManager.save:
		SaveManager.save.is_premium = true
		SaveManager.save_progress()
	purchase_completed.emit(true)
	premium_state_changed.emit()

func _on_purchase_failed() -> void:
	purchase_completed.emit(false)
