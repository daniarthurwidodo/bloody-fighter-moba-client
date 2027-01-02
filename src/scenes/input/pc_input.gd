class_name PcInput
extends Node
## Keyboard and mouse for the PC. W A S D or arrows move, left click attacks, 1 2 3 are skills, hold space to show the attack range.
## It only sends signals. The match turns them into commands.

signal direction_changed(direction: Vector2)
signal attack_clicked(screen_position: Vector2)
signal skill_pressed(slot: int)
signal range_held_changed(is_held: bool)

const ACTION_UP: String = "move_up"
const ACTION_DOWN: String = "move_down"
const ACTION_LEFT: String = "move_left"
const ACTION_RIGHT: String = "move_right"
const MOVE_ACTIONS: Array[String] = [ACTION_UP, ACTION_DOWN, ACTION_LEFT, ACTION_RIGHT]
const ACTION_RANGE: String = "show_range"
const SKILL_ACTIONS: Array[String] = ["skill_1", "skill_2", "skill_3"]
const ALL_ACTIONS: Array[String] = [
	ACTION_UP, ACTION_DOWN, ACTION_LEFT, ACTION_RIGHT, ACTION_RANGE, "skill_1", "skill_2", "skill_3",
]
const KEYS_BY_ACTION: Dictionary = {
	ACTION_UP: [KEY_W, KEY_UP],
	ACTION_DOWN: [KEY_S, KEY_DOWN],
	ACTION_LEFT: [KEY_A, KEY_LEFT],
	ACTION_RIGHT: [KEY_D, KEY_RIGHT],
	ACTION_RANGE: [KEY_SPACE],
	"skill_1": [KEY_1],
	"skill_2": [KEY_2],
	"skill_3": [KEY_3],
}

var _last_direction: Vector2 = Vector2.ZERO


static func ensure_actions() -> void:
	for action in ALL_ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in KEYS_BY_ACTION[action]:
			var event: InputEventKey = InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _ready() -> void:
	ensure_actions()


func _process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector(ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN)
	if direction == _last_direction:
		return
	_last_direction = direction
	direction_changed.emit(direction)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		attack_clicked.emit(event.position)
		return
	if event.is_action_pressed(ACTION_RANGE, false, true):
		range_held_changed.emit(true)
		return
	if event.is_action_released(ACTION_RANGE):
		range_held_changed.emit(false)
		return
	for slot in SKILL_ACTIONS.size():
		if event.is_action_pressed(SKILL_ACTIONS[slot]):
			skill_pressed.emit(slot + 1)
