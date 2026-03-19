extends RefCounted

## Visual smoke tests — verifies sprites load, grid renders, UI elements present.
## Requires display mode (NOT headless). Captures viewport screenshots and
## analyzes pixel data to detect rendering failures.
##
## Run: ~/.local/bin/godot --path ~/games --scene res://tools/autoplay/runner/visual_runner.tscn

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Minimum non-black pixel ratio for a frame to be considered "rendered"
const MIN_CONTENT_RATIO := 0.05
## Minimum unique colors to consider a frame "not stuck"
const MIN_UNIQUE_COLORS := 10


func check_viewport_not_blank(viewport: Viewport) -> Array:
	var bugs: Array = []
	var img := viewport.get_texture().get_image()
	if img == null:
		bugs.append(_make_bug(
			"Viewport image is null — rendering not initialized",
			"visual_null_viewport", _BugReport.Severity.CRITICAL))
		return bugs

	var total := img.get_width() * img.get_height()
	var non_black := 0
	var unique_colors: Dictionary = {}

	## Sample pixels (checking every pixel is slow; sample 1 in 16)
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var c := img.get_pixel(x, y)
			if c.r > 0.02 or c.g > 0.02 or c.b > 0.02:
				non_black += 1
			var key := (int(c.r * 15) << 8) | (int(c.g * 15) << 4) | int(c.b * 15)
			unique_colors[key] = true

	var sample_total := (img.get_width() / 4) * (img.get_height() / 4)
	var ratio := float(non_black) / maxf(sample_total, 1.0)

	if ratio < MIN_CONTENT_RATIO:
		bugs.append(_make_bug(
			"Viewport mostly black (%.1f%% non-black, need %.0f%%)" % [
				ratio * 100, MIN_CONTENT_RATIO * 100],
			"visual_black_screen", _BugReport.Severity.CRITICAL))

	if unique_colors.size() < MIN_UNIQUE_COLORS:
		bugs.append(_make_bug(
			"Viewport has only %d unique colors (need %d)" % [
				unique_colors.size(), MIN_UNIQUE_COLORS],
			"visual_no_variety", _BugReport.Severity.HIGH))

	return bugs


## Check that a region of the viewport has content (not all one color).
func check_region_has_content(viewport: Viewport, region: Rect2,
		region_name: String) -> Array:
	var bugs: Array = []
	var img := viewport.get_texture().get_image()
	if img == null:
		return bugs

	var unique_colors: Dictionary = {}
	var x_start := int(region.position.x)
	var y_start := int(region.position.y)
	var x_end := mini(int(region.end.x), img.get_width())
	var y_end := mini(int(region.end.y), img.get_height())

	for y in range(y_start, y_end, 2):
		for x in range(x_start, x_end, 2):
			var c := img.get_pixel(x, y)
			var key := (int(c.r * 15) << 8) | (int(c.g * 15) << 4) | int(c.b * 15)
			unique_colors[key] = true

	if unique_colors.size() < 3:
		bugs.append(_make_bug(
			"%s region has only %d colors (likely not rendering)" % [
				region_name, unique_colors.size()],
			"visual_region_%s" % region_name.to_lower().replace(" ", "_"),
			_BugReport.Severity.HIGH))

	return bugs


## Verify tower sprites load for all 20 types.
func check_tower_sprites() -> Array:
	var bugs: Array = []
	for t in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(t)
		var frames := SpriteLoader.get_tower_frames(t, 0)
		if frames == null:
			bugs.append(_make_bug(
				"No sprite frames for tower %s (type %d)" % [
					tdef.tower_name, t],
				"visual_tower_sprite_%d" % t, _BugReport.Severity.HIGH))
			continue
		if not frames.has_animation("idle"):
			bugs.append(_make_bug(
				"Tower %s missing 'idle' animation" % tdef.tower_name,
				"visual_tower_idle_%d" % t, _BugReport.Severity.MEDIUM))
	return bugs


## Verify enemy sprites load for all types.
func check_enemy_sprites() -> Array:
	var bugs: Array = []
	for t in Enums.EnemyType.COUNT:
		var edef: EnemyDef = GameData.get_enemy_def(t)
		if edef == null:
			continue
		var frames := SpriteLoader.get_enemy_frames(t)
		if frames == null:
			bugs.append(_make_bug(
				"No sprite frames for enemy %s (type %d)" % [
					edef.enemy_name, t],
				"visual_enemy_sprite_%d" % t, _BugReport.Severity.MEDIUM))
	return bugs


## Save viewport as PNG for manual review.
func save_screenshot(viewport: Viewport, path: String) -> bool:
	var img := viewport.get_texture().get_image()
	if img == null:
		return false
	return img.save_png(path) == OK


func _make_bug(title: String, bug_id: String,
		severity: int) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.LOGIC
	bug.context = {}
	bug.auto_fixable = false
	bug.fix_hint = "Check sprite loading and rendering pipeline"
	bug.source_file = "scripts/autoloads/sprite_loader.gd"
	bug.reproduction = "Visual tester"
	bug.generate_id()
	return bug
