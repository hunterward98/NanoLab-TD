extends RefCounted

## Golden screenshot capture, compare, and approve workflow.
## Captures viewport PNGs at defined game state checkpoints.
## Compares current screenshots against approved references.
##
## Checkpoints: prep_start, wave_1_combat, mid_game, boss_wave, victory, defeat
## Modes: capture (save new refs), compare (test against refs), update (overwrite)

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _ImageComp := preload("res://tools/autoplay/qa/image_comparator.gd")

## Checkpoint identifiers
const CHECKPOINTS: Array[String] = [
	"prep_start", "wave_1_combat", "mid_game", "boss_wave", "victory", "defeat",
]

## Where reference images are stored
const REF_BASE_PATH := "res://tools/autoplay/references"

## Comparison thresholds
const MAX_PHASH_DISTANCE := 5
const MAX_HISTOGRAM_DISTANCE := 0.3
const MAX_PIXEL_DIFF_RATIO := 0.02  ## 2% different pixels allowed

var _comparator: RefCounted = null
var _captured: Dictionary = {}  ## {checkpoint_name: Image}
var _level: int = 0
var _mode: String = "compare"  ## "capture", "compare", "update"


func _init() -> void:
	_comparator = _ImageComp.new()


func set_level(level: int) -> void:
	_level = level


func set_mode(mode: String) -> void:
	_mode = mode


## Call at each checkpoint to capture or compare the viewport.
func on_checkpoint(checkpoint: String, viewport: Viewport) -> Array:
	if checkpoint not in CHECKPOINTS:
		return []

	var img := viewport.get_texture().get_image()
	if img == null:
		return [_make_bug(
			"Null viewport image at checkpoint '%s'" % checkpoint,
			"ref_null_%s_%d" % [checkpoint, _level],
			_BugReport.Severity.CRITICAL)]

	_captured[checkpoint] = img

	match _mode:
		"capture", "update":
			_save_reference(checkpoint, img)
			return []
		"compare":
			return _compare_against_reference(checkpoint, img)
		_:
			return []


## Save all captured images as references (batch mode).
func save_all_captured() -> int:
	var count := 0
	for checkpoint: String in _captured:
		_save_reference(checkpoint, _captured[checkpoint])
		count += 1
	return count


## Get list of checkpoints that have saved references for this level.
func get_available_references() -> Array[String]:
	var available: Array[String] = []
	for cp in CHECKPOINTS:
		var path := _ref_path(cp)
		if FileAccess.file_exists(path):
			available.append(cp)
	return available


## Compare a single checkpoint image against its reference.
func _compare_against_reference(checkpoint: String, current: Image) -> Array:
	var bugs: Array = []
	var ref_path := _ref_path(checkpoint)

	if not FileAccess.file_exists(ref_path):
		bugs.append(_make_bug(
			"No reference image for level %d checkpoint '%s'" % [
				_level, checkpoint],
			"ref_missing_%s_%d" % [checkpoint, _level],
			_BugReport.Severity.LOW))
		return bugs

	var ref_img := Image.load_from_file(ref_path)
	if ref_img == null:
		bugs.append(_make_bug(
			"Failed to load reference image: %s" % ref_path,
			"ref_load_fail_%s_%d" % [checkpoint, _level],
			_BugReport.Severity.MEDIUM))
		return bugs

	## Quick check: perceptual hash
	var phash_dist: int = _comparator.phash_distance(current, ref_img)
	if phash_dist <= MAX_PHASH_DISTANCE:
		return bugs  ## Images are similar enough, skip detailed comparison

	## Detailed comparison: pixel diff
	var diff_result: Dictionary = _comparator.pixel_diff(current, ref_img)
	var diff_ratio: float = diff_result.get("diff_ratio", 1.0)

	if diff_ratio > MAX_PIXEL_DIFF_RATIO:
		## Check histogram as a secondary measure
		var hist_dist: float = _comparator.histogram_distance(current, ref_img)
		if hist_dist > MAX_HISTOGRAM_DISTANCE:
			bugs.append(_make_bug(
				"Visual regression at level %d '%s': %.1f%% pixels differ, " \
				+ "histogram dist=%.3f, phash dist=%d" % [
					_level, checkpoint, diff_ratio * 100,
					hist_dist, phash_dist],
				"ref_regression_%s_%d" % [checkpoint, _level],
				_BugReport.Severity.HIGH))

			## Save diff image for review
			var diff_img: Image = diff_result.get("diff_image")
			if diff_img:
				var diff_path := _diff_path(checkpoint)
				_ensure_dir(diff_path)
				diff_img.save_png(diff_path)

	return bugs


## Run comparison for all available checkpoints.
func compare_all(viewport: Viewport) -> Array:
	var bugs: Array = []
	for cp in CHECKPOINTS:
		if _captured.has(cp):
			bugs.append_array(
				_compare_against_reference(cp, _captured[cp]))
	return bugs


func get_summary() -> Dictionary:
	var refs := get_available_references()
	return {
		"level": _level,
		"mode": _mode,
		"checkpoints_captured": _captured.size(),
		"references_available": refs.size(),
		"reference_checkpoints": refs,
	}


## --- Path helpers ---


func _ref_path(checkpoint: String) -> String:
	return "%s/level_%d/%s.png" % [REF_BASE_PATH, _level, checkpoint]


func _diff_path(checkpoint: String) -> String:
	return "res://tools/autoplay/results/regression/level_%d/%s_diff.png" % [
		_level, checkpoint]


func _save_reference(checkpoint: String, img: Image) -> void:
	var path := _ref_path(checkpoint)
	_ensure_dir(path)
	img.save_png(path)
	print("  Saved reference: %s" % path)


func _ensure_dir(file_path: String) -> void:
	var global_path: String = ProjectSettings.globalize_path(file_path)
	var dir := global_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)


func _make_bug(title: String, bug_id: String,
		severity: int) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.LOGIC
	bug.context = {"level": _level}
	bug.auto_fixable = false
	bug.fix_hint = "Review reference screenshots and update if intentional"
	bug.source_file = "tools/autoplay/qa/visual_reference.gd"
	bug.reproduction = "Visual regression test"
	bug.generate_id()
	return bug
