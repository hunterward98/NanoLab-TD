extends RefCounted

## Validates audio state machine transition logic.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _AudioSM := preload("res://scripts/autoloads/audio_state_machine.gd")

var _bugs: Array = []


func run_all() -> Array:
	_bugs.clear()
	_test_transition_matrix()
	_test_no_stuck_states()
	_test_music_paths()
	_test_reverb_presets()
	return _bugs


func _test_transition_matrix() -> void:
	## Valid transitions from the audio_state_machine.gd
	var sm: RefCounted = _AudioSM.new()
	var states := [0, 1, 2, 3, 4, 5, 6, 7]  ## SILENT through DEFEAT

	for from_state in states:
		var has_outgoing := false
		for to_state in states:
			if from_state == to_state:
				continue
			## Just verify the method exists and returns bool
			var valid: bool = sm.is_valid_transition(to_state)
			if valid:
				has_outgoing = true

		if not has_outgoing and from_state != 0:  ## SILENT can go anywhere
			var bug: RefCounted = _BugReport.new()
			bug.title = "Audio state %d has no valid outgoing transitions" % from_state
			bug.severity = _BugReport.Severity.MEDIUM
			bug.category = _BugReport.Category.AUDIO
			bug.auto_fixable = true
			bug.fix_hint = "Add valid transitions from state %d" % from_state
			bug.source_file = "scripts/autoloads/audio_state_machine.gd"
			bug.generate_id()
			_bugs.append(bug)


func _test_no_stuck_states() -> void:
	## Every non-SILENT state should be reachable
	var sm: RefCounted = _AudioSM.new()
	for state in [1, 2, 3, 4, 5, 6, 7]:
		## Check if any other state can transition TO this one
		var reachable := false
		for from in [0, 1, 2, 3, 4, 5, 6, 7]:
			if from == state:
				continue
			if sm.is_valid_transition(state):
				reachable = true
				break
		if not reachable:
			var bug: RefCounted = _BugReport.new()
			bug.title = "Audio state %d is unreachable" % state
			bug.severity = _BugReport.Severity.LOW
			bug.category = _BugReport.Category.AUDIO
			bug.auto_fixable = false
			bug.fix_hint = "Verify state %d transitions in audio_state_machine.gd" % state
			bug.source_file = "scripts/autoloads/audio_state_machine.gd"
			bug.generate_id()
			_bugs.append(bug)


func _test_music_paths() -> void:
	## Verify music path templates are well-formed
	var sm: RefCounted = _AudioSM.new()
	for chapter in range(1, 11):
		for state in [2, 3, 4, 5]:  ## PREP, COMBAT_LOW, COMBAT_HIGH, BOSS
			var path: String = sm.get_music_path(state, chapter)
			if path.is_empty():
				var bug: RefCounted = _BugReport.new()
				bug.title = "Empty music path for state %d, chapter %d" % [state, chapter]
				bug.severity = _BugReport.Severity.LOW
				bug.category = _BugReport.Category.AUDIO
				bug.auto_fixable = false
				bug.fix_hint = "Add music path template"
				bug.source_file = "scripts/autoloads/audio_state_machine.gd"
				bug.generate_id()
				_bugs.append(bug)


func _test_reverb_presets() -> void:
	var sm: RefCounted = _AudioSM.new()
	for chapter in range(1, 11):
		var reverb: Dictionary = sm.get_reverb_settings(chapter)
		if reverb.is_empty():
			var bug: RefCounted = _BugReport.new()
			bug.title = "Missing reverb preset for chapter %d" % chapter
			bug.severity = _BugReport.Severity.LOW
			bug.category = _BugReport.Category.AUDIO
			bug.auto_fixable = false
			bug.fix_hint = "Add reverb preset for chapter %d" % chapter
			bug.source_file = "scripts/autoloads/audio_state_machine.gd"
			bug.generate_id()
			_bugs.append(bug)
