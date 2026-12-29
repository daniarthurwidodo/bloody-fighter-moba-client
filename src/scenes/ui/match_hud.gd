class_name MatchHud
extends CanvasLayer
## Shows match time and the result. Reads the sim, never changes it.

const TEXT_FPS: String = "%d FPS"
const FONT_SIZE_FPS: int = 20
const FPS_TOP_OFFSET: float = 48.0
const TEXT_HINT: String = "WASD / arrows: move    Click an enemy: attack    1 2 3: skills (soon)"
const FONT_SIZE_HINT: int = 20
const HINT_BOTTOM_OFFSET: float = -16.0
const TEXT_TIME: String = "%02d:%02d"
const TEXT_VICTORY: String = "VICTORY"
const TEXT_DEFEAT: String = "DEFEAT"
const FONT_SIZE_TIME: int = 32
const FONT_SIZE_RESULT: int = 96
const SECONDS_PER_MINUTE: int = 60
const MARGIN: float = 24.0

var _time_label: Label
var _result_label: Label
var _fps_label: Label
var _hint_label: Label


func _ready() -> void:
	_time_label = _make_label(FONT_SIZE_TIME)
	_time_label.position = Vector2(MARGIN, MARGIN)
	_fps_label = _make_label(FONT_SIZE_FPS)
	_fps_label.position = Vector2(MARGIN, MARGIN + FPS_TOP_OFFSET)
	_hint_label = _make_label(FONT_SIZE_HINT)
	_hint_label.text = TEXT_HINT
	_hint_label.visible = not OS.has_feature("mobile")
	_hint_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_label.offset_bottom = HINT_BOTTOM_OFFSET
	_result_label = _make_label(FONT_SIZE_RESULT)
	_result_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_result_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_result_label.grow_vertical = Control.GROW_DIRECTION_BOTH


func show_sim(sim: Sim) -> void:
	# Whole seconds and whole minutes are wanted, so the lost decimal part is intended.
	@warning_ignore_start("integer_division")
	var seconds: int = sim.tick_count / GameData.TICKS_PER_SECOND
	_time_label.text = TEXT_TIME % [seconds / SECONDS_PER_MINUTE, seconds % SECONDS_PER_MINUTE]
	@warning_ignore_restore("integer_division")
	_result_label.text = _result_text(sim)
	_fps_label.text = TEXT_FPS % Engine.get_frames_per_second()


func result_text() -> String:
	return _result_label.text


func hint_text() -> String:
	return _hint_label.text


func fps_text() -> String:
	return _fps_label.text


func time_text() -> String:
	return _time_label.text


func _result_text(sim: Sim) -> String:
	if sim.state != Sim.MatchState.ENDED:
		return ""
	return TEXT_VICTORY if sim.winner == GameData.HUMAN_TEAM else TEXT_DEFEAT


func _make_label(font_size: int) -> Label:
	var label: Label = Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	add_child(label)
	return label
