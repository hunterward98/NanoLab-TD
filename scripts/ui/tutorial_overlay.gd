extends Control

## Tutorial system — translated from tutorial.cpp
## NOTE: Unused legacy script. Tutorial is not yet integrated into game.gd.

signal tutorial_advanced(step: int)
signal tutorial_skipped

var state: Dictionary = {
	"step": Enums.TutorialStep.NONE,
	"step_timer": 0.0,
	"spotlight": Rect2(),
	"has_spotlight": false,
	"paused": false,
}

var font: Font

const MESSAGE_KEYS := {
	Enums.TutorialStep.NONE: "",
	Enums.TutorialStep.WELCOME: "TUTORIAL_WELCOME",
	Enums.TutorialStep.SELECT_TOWER: "TUTORIAL_SELECT_TOWER",
	Enums.TutorialStep.PLACE_TOWER: "TUTORIAL_PLACE_TOWER",
	Enums.TutorialStep.TOWER_PLACED: "TUTORIAL_TOWER_PLACED",
	Enums.TutorialStep.WAIT_ENEMIES: "TUTORIAL_WAIT_ENEMIES",
	Enums.TutorialStep.COMBAT: "TUTORIAL_COMBAT",
	Enums.TutorialStep.ENEMY_TRAITS: "TUTORIAL_ENEMY_TRAITS",
	Enums.TutorialStep.TRY_SECOND: "TUTORIAL_TRY_SECOND",
	Enums.TutorialStep.INSPECT_TOWER: "TUTORIAL_INSPECT",
	Enums.TutorialStep.UPGRADE_TOWER: "TUTORIAL_UPGRADE",
	Enums.TutorialStep.UPGRADE_DONE: "TUTORIAL_UPGRADE_DONE",
	Enums.TutorialStep.SELL_PROMPT: "TUTORIAL_SELL_PROMPT",
	Enums.TutorialStep.SELL_DONE: "TUTORIAL_SELL_DONE",
	Enums.TutorialStep.FREE_PLAY: "TUTORIAL_FREE_PLAY",
	Enums.TutorialStep.RESULTS_STARS: "TUTORIAL_RESULTS_STARS",
	Enums.TutorialStep.RESULTS_RP: "TUTORIAL_RESULTS_RP",
	Enums.TutorialStep.LEVEL_SELECT_HINT: "TUTORIAL_LEVEL_SELECT",
	Enums.TutorialStep.RESEARCH_INTRO: "TUTORIAL_RESEARCH_INTRO",
	Enums.TutorialStep.COMPLETE: "",
}

const PROMPT_STEPS := [
	Enums.TutorialStep.WELCOME,
	Enums.TutorialStep.TOWER_PLACED,
	Enums.TutorialStep.ENEMY_TRAITS,
	Enums.TutorialStep.UPGRADE_DONE,
	Enums.TutorialStep.SELL_DONE,
	Enums.TutorialStep.FREE_PLAY,
	Enums.TutorialStep.RESULTS_STARS,
	Enums.TutorialStep.RESULTS_RP,
	Enums.TutorialStep.LEVEL_SELECT_HINT,
	Enums.TutorialStep.RESEARCH_INTRO,
]

const PAUSE_STEPS := [
	Enums.TutorialStep.WELCOME,
	Enums.TutorialStep.TOWER_PLACED,
	Enums.TutorialStep.ENEMY_TRAITS,
	Enums.TutorialStep.UPGRADE_DONE,
	Enums.TutorialStep.SELL_DONE,
]

func init_tutorial() -> void:
	var step: int = SaveManager.save.tutorial_step
	if step <= 0:
		step = Enums.TutorialStep.WELCOME
	if step >= Enums.TutorialStep.COMPLETE:
		state.step = Enums.TutorialStep.NONE
		return
	state.step = step
	state.step_timer = 0
	state.has_spotlight = false
	state.paused = step in PAUSE_STEPS

func is_active() -> bool:
	return state.step != Enums.TutorialStep.NONE and state.step != Enums.TutorialStep.COMPLETE

func should_pause() -> bool:
	return state.paused

func advance() -> void:
	var next: int = state.step + 1
	if next >= Enums.TutorialStep.COMPLETE:
		state.step = Enums.TutorialStep.COMPLETE
		SaveManager.save.tutorial_step = Enums.TutorialStep.COMPLETE
		SaveManager.save_game()
		return
	state.step = next
	state.step_timer = 0
	state.has_spotlight = false
	state.paused = next in PAUSE_STEPS
	SaveManager.save.tutorial_step = next
	SaveManager.save_game()
	tutorial_advanced.emit(next)

func skip() -> void:
	state.step = Enums.TutorialStep.COMPLETE
	state.has_spotlight = false
	state.paused = false
	SaveManager.save.tutorial_step = Enums.TutorialStep.COMPLETE
	SaveManager.save_game()
	tutorial_skipped.emit()

func _process(dt: float) -> void:
	if is_active():
		state.step_timer += dt
		queue_redraw()

func _draw() -> void:
	if not is_active():
		return

	# Spotlight highlight
	if state.has_spotlight:
		var pulse := 0.6 + 0.4 * sin(state.step_timer * 3.0)
		var alpha := pulse * 0.78
		var r: Rect2 = state.spotlight
		draw_rect(Rect2(r.position - Vector2(2, 2), r.size + Vector2(4, 4)),
			Color(1, 0.86, 0.31, alpha), false, 2.0)

	# Message box
	var msg_key: String = MESSAGE_KEYS.get(state.step, "")
	var msg: String = tr(msg_key) if not msg_key.is_empty() else ""
	var prompt: String = tr("TUTORIAL_PROMPT") if state.step in PROMPT_STEPS else ""
	if msg.is_empty():
		return

	var box_w := 300.0
	var lines := msg.split("\n")
	var line_h := 18.0
	var box_h := lines.size() * line_h + 40.0
	if not prompt.is_empty():
		box_h += 24.0

	var box_pos := Vector2(640 - box_w / 2, 360 - box_h / 2)
	if state.has_spotlight:
		box_pos.y = state.spotlight.position.y + state.spotlight.size.y + 15

	# Background
	draw_rect(Rect2(box_pos, Vector2(box_w, box_h)), Color(0.06, 0.07, 0.11, 0.92))
	draw_rect(Rect2(box_pos, Vector2(box_w, box_h)), Color(0.39, 0.71, 1.0, 0.71), false, 1.0)

	# Text
	var text_y := box_pos.y + 20
	if font:
		for line in lines:
			draw_string(font, Vector2(box_pos.x + 20, text_y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.90, 0.92, 1.0))
			text_y += line_h
		if not prompt.is_empty():
			draw_string(font, Vector2(box_pos.x + 20, box_pos.y + box_h - 18), prompt,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.71, 0.78, 1.0, 0.63))

	# Skip button
	var skip_rect := Rect2(10, 10, 60, 24)
	draw_rect(skip_rect, Color(0.16, 0.14, 0.14, 0.71))
	draw_rect(skip_rect, Color(0.59, 0.39, 0.39, 0.59), false, 1.0)
	if font:
		draw_string(font, Vector2(24, 28), tr("UI_SKIP"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.71, 0.55, 0.55))
