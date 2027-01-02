extends GutTest

const EPSILON: float = 0.0001
const CLICK_POSITION: Vector2 = Vector2(300.0, 200.0)


func after_each() -> void:
	for action in PcInput.MOVE_ACTIONS:
		Input.action_release(action)


func test_all_actions_are_registered() -> void:
	PcInput.ensure_actions()
	for action in PcInput.ALL_ACTIONS:
		assert_true(InputMap.has_action(action), "missing action %s" % action)


func test_w_means_screen_up() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	Input.action_press(PcInput.ACTION_UP)
	pc._process(0.0)
	assert_signal_emitted_with_parameters(pc, "direction_changed", [Vector2.UP])


func test_d_means_screen_right() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	Input.action_press(PcInput.ACTION_RIGHT)
	pc._process(0.0)
	assert_signal_emitted_with_parameters(pc, "direction_changed", [Vector2.RIGHT])


func test_diagonal_keys_do_not_move_faster() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	Input.action_press(PcInput.ACTION_UP)
	Input.action_press(PcInput.ACTION_LEFT)
	pc._process(0.0)
	var params: Array = get_signal_parameters(pc, "direction_changed")
	assert_almost_eq((params[0] as Vector2).length(), 1.0, EPSILON)


func test_releasing_keys_sends_one_stop() -> void:
	var pc: PcInput = _make_pc()
	Input.action_press(PcInput.ACTION_UP)
	pc._process(0.0)
	Input.action_release(PcInput.ACTION_UP)
	watch_signals(pc)
	pc._process(0.0)
	assert_signal_emitted_with_parameters(pc, "direction_changed", [Vector2.ZERO])


func test_idle_keyboard_sends_nothing() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	pc._process(0.0)
	pc._process(0.0)
	assert_signal_not_emitted(pc, "direction_changed")


func test_unchanged_keys_send_only_once() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	Input.action_press(PcInput.ACTION_UP)
	pc._process(0.0)
	pc._process(0.0)
	assert_signal_emit_count(pc, "direction_changed", 1)


func test_left_click_sends_attack_click_with_position() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = CLICK_POSITION
	pc._unhandled_input(click)
	assert_signal_emitted_with_parameters(pc, "attack_clicked", [CLICK_POSITION])


func test_right_click_and_release_send_nothing() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	var right: InputEventMouseButton = InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.pressed = true
	pc._unhandled_input(right)
	var release: InputEventMouseButton = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	pc._unhandled_input(release)
	assert_signal_not_emitted(pc, "attack_clicked")


func test_number_keys_send_skill_slots() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	for slot in [1, 2, 3]:
		var key: InputEventKey = InputEventKey.new()
		key.physical_keycode = KEY_1 + slot - 1 as Key
		key.pressed = true
		pc._unhandled_input(key)
	assert_signal_emit_count(pc, "skill_pressed", 3)
	assert_eq(get_signal_parameters(pc, "skill_pressed", 2), [3])


func test_space_press_shows_the_range() -> void:
	var pc: PcInput = _make_pc()
	watch_signals(pc)
	pc._unhandled_input(_space_event(true, false))
	assert_signal_emitted_with_parameters(pc, "range_held_changed", [true])


func test_space_release_hides_the_range() -> void:
	var pc: PcInput = _make_pc()
	pc._unhandled_input(_space_event(true, false))
	watch_signals(pc)
	pc._unhandled_input(_space_event(false, false))
	assert_signal_emitted_with_parameters(pc, "range_held_changed", [false])


func test_space_key_repeat_sends_nothing() -> void:
	var pc: PcInput = _make_pc()
	pc._unhandled_input(_space_event(true, false))
	watch_signals(pc)
	pc._unhandled_input(_space_event(true, true))
	assert_signal_not_emitted(pc, "range_held_changed")


func _space_event(is_pressed: bool, is_echo: bool) -> InputEventKey:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_SPACE
	key.pressed = is_pressed
	key.echo = is_echo
	return key


func _make_pc() -> PcInput:
	var pc: PcInput = PcInput.new()
	add_child_autofree(pc)
	return pc
