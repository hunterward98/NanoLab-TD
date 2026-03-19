extends RefCounted
## Steam Workshop integration stub for custom level sharing.
## Actual implementation requires Steamworks GDExtension.

signal upload_completed(success: bool, item_id: int)
signal download_completed(success: bool, filename: String)
signal items_listed(items: Array)

const WORKSHOP_APP_ID := 0  # Set when Steam app ID is assigned

## Upload a custom level to Steam Workshop.
## Requires: level saved via LevelSerializer, preview image path.
static func upload_level(filename: String, _preview_path: String = "") -> void:
	push_warning("WorkshopStub: upload not implemented — requires Steamworks SDK")
	# TODO: Steamworks implementation
	# 1. Steam.ugcCreateItem(WORKSHOP_APP_ID)
	# 2. Set title, description, tags, preview image
	# 3. Set content folder (level JSON)
	# 4. Steam.ugcSubmitItemUpdate()
	if OS.is_debug_build():
		print("[Workshop] upload_level stub: %s" % filename)


## Download a Workshop level by item ID.
static func download_level(_item_id: int) -> void:
	push_warning("WorkshopStub: download not implemented — requires Steamworks SDK")
	# TODO: Steamworks implementation
	# 1. Steam.ugcDownloadItem(item_id)
	# 2. Copy downloaded JSON to user://custom_levels/
	# 3. Emit download_completed


## List popular Workshop levels.
static func list_popular(_page: int = 1) -> void:
	push_warning("WorkshopStub: list not implemented — requires Steamworks SDK")
	# TODO: Steamworks implementation
	# 1. Steam.ugcCreateQueryAllRequest(page)
	# 2. Filter by app ID, sort by votes
	# 3. Emit items_listed with results


## Check if Steamworks is available.
static func is_available() -> bool:
	return OS.has_feature("steam") and Engine.has_singleton("Steam")
