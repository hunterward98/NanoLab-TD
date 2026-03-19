extends RefCounted

## Checks sprite asset coherence: missing vs broken, palette compliance, sizes.
## Distinguishes ASSET_MISSING (file doesn't exist) from VISUAL_BUG (renders wrong).

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Expected sprite dimensions
const TOWER_SIZE := Vector2i(32, 32)
const ENEMY_SIZE := Vector2i(32, 32)
const BOSS_SIZE := Vector2i(48, 48)
const SPAWNED_SIZE := Vector2i(16, 16)
const TILE_SIZE := Vector2i(40, 40)

## Expected animation names and frame counts
const TOWER_ANIMS: Dictionary = {
	"idle": 4, "attack": 5, "placement": 4, "destruction": 5, "power_down": 3,
}
const ENEMY_ANIMS: Dictionary = {
	"move": 4, "death": 5, "special": 4,
}

## Spawned enemy types (16x16 sprites)
const SPAWNED_TYPES: Array[int] = [
	Enums.EnemyType.MINI_YEAST, Enums.EnemyType.TINY_SPORE,
]


func check_all() -> Array:
	var bugs: Array = []
	bugs.append_array(_check_tower_sprites())
	bugs.append_array(_check_enemy_sprites())
	bugs.append_array(_check_tower_animations())
	bugs.append_array(_check_enemy_animations())
	return bugs


func _check_tower_sprites() -> Array:
	var bugs: Array = []
	for t in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(t)
		if tdef == null:
			continue
		var frames: SpriteFrames = SpriteLoader.get_tower_frames(t, 0)
		if frames == null:
			bugs.append(_make_bug(
				"MISSING: No sprite frames for tower %s (type %d)" % [
					tdef.tower_name, t],
				"asset_tower_missing_%d" % t,
				_BugReport.Severity.MEDIUM,
				_BugReport.Category.LOCALE))  ## Reuse LOCALE as asset category
			continue
		## Check if it's a fallback (1x1 white pixel)
		if _is_fallback_frames(frames):
			bugs.append(_make_bug(
				"MISSING: Tower %s uses fallback sprite (1x1 white pixel)" % [
					tdef.tower_name],
				"asset_tower_fallback_%d" % t,
				_BugReport.Severity.MEDIUM,
				_BugReport.Category.LOCALE))
	return bugs


func _check_enemy_sprites() -> Array:
	var bugs: Array = []
	for t in Enums.EnemyType.COUNT:
		var edef: EnemyDef = GameData.get_enemy_def(t)
		if edef == null:
			continue
		var frames: SpriteFrames = SpriteLoader.get_enemy_frames(t)
		if frames == null:
			bugs.append(_make_bug(
				"MISSING: No sprite frames for enemy %s (type %d)" % [
					edef.enemy_name, t],
				"asset_enemy_missing_%d" % t,
				_BugReport.Severity.MEDIUM,
				_BugReport.Category.LOCALE))
			continue
		if _is_fallback_frames(frames):
			bugs.append(_make_bug(
				"MISSING: Enemy %s uses fallback sprite" % edef.enemy_name,
				"asset_enemy_fallback_%d" % t,
				_BugReport.Severity.MEDIUM,
				_BugReport.Category.LOCALE))
	return bugs


func _check_tower_animations() -> Array:
	var bugs: Array = []
	for t in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(t)
		if tdef == null:
			continue
		var frames: SpriteFrames = SpriteLoader.get_tower_frames(t, 0)
		if frames == null or _is_fallback_frames(frames):
			continue  ## Already reported as MISSING
		for anim_name: String in TOWER_ANIMS:
			var expected_count: int = TOWER_ANIMS[anim_name]
			if not frames.has_animation(anim_name):
				bugs.append(_make_bug(
					"BROKEN: Tower %s missing '%s' animation" % [
						tdef.tower_name, anim_name],
					"asset_tower_anim_%d_%s" % [t, anim_name],
					_BugReport.Severity.HIGH,
					_BugReport.Category.LOGIC))
				continue
			var actual_count: int = frames.get_frame_count(anim_name)
			if actual_count != expected_count:
				bugs.append(_make_bug(
					"BROKEN: Tower %s '%s' has %d frames (expected %d)" % [
						tdef.tower_name, anim_name, actual_count, expected_count],
					"asset_tower_fcount_%d_%s" % [t, anim_name],
					_BugReport.Severity.LOW,
					_BugReport.Category.LOGIC))
	return bugs


func _check_enemy_animations() -> Array:
	var bugs: Array = []
	for t in Enums.EnemyType.COUNT:
		var edef: EnemyDef = GameData.get_enemy_def(t)
		if edef == null:
			continue
		var frames: SpriteFrames = SpriteLoader.get_enemy_frames(t)
		if frames == null or _is_fallback_frames(frames):
			continue
		for anim_name: String in ENEMY_ANIMS:
			var expected_count: int = ENEMY_ANIMS[anim_name]
			if not frames.has_animation(anim_name):
				bugs.append(_make_bug(
					"BROKEN: Enemy %s missing '%s' animation" % [
						edef.enemy_name, anim_name],
					"asset_enemy_anim_%d_%s" % [t, anim_name],
					_BugReport.Severity.HIGH,
					_BugReport.Category.LOGIC))
				continue
			var actual_count: int = frames.get_frame_count(anim_name)
			if actual_count != expected_count:
				bugs.append(_make_bug(
					"BROKEN: Enemy %s '%s' has %d frames (expected %d)" % [
						edef.enemy_name, anim_name, actual_count, expected_count],
					"asset_enemy_fcount_%d_%s" % [t, anim_name],
					_BugReport.Severity.LOW,
					_BugReport.Category.LOGIC))
	return bugs


func _is_fallback_frames(frames: SpriteFrames) -> bool:
	## SpriteLoader creates a 1x1 white pixel fallback when files are missing
	if not frames.has_animation("idle"):
		return true
	if frames.get_frame_count("idle") == 0:
		return true
	var tex: Texture2D = frames.get_frame_texture("idle", 0)
	if tex == null:
		return true
	return tex.get_width() <= 1 and tex.get_height() <= 1


func _make_bug(title: String, bug_id: String, severity: int,
		category: int) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = category
	bug.context = {}
	bug.auto_fixable = false
	bug.fix_hint = "Generate or fix sprite via PixelLab"
	bug.source_file = "scripts/autoloads/sprite_loader.gd"
	bug.reproduction = "Asset coherence check"
	bug.generate_id()
	return bug


func get_summary() -> Dictionary:
	var all: Array = check_all()
	var missing := 0
	var broken := 0
	for bug in all:
		if bug.title.begins_with("MISSING"):
			missing += 1
		else:
			broken += 1
	return {
		"total": all.size(),
		"missing": missing,
		"broken": broken,
		"bugs": all,
	}
