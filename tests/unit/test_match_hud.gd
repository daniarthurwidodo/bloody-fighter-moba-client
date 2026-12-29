extends GutTest

const SEED: int = 1
const TICKS_FOR_ONE_MINUTE_TWO_SECONDS: int = 62 * GameData.TICKS_PER_SECOND


func test_running_match_shows_no_result() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_sim(Sim.new(SEED))
	assert_eq(hud.result_text(), "")


func test_blue_win_shows_victory() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_sim(_ended_sim(Team.Id.BLUE))
	assert_eq(hud.result_text(), MatchHud.TEXT_VICTORY)


func test_red_win_shows_defeat() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_sim(_ended_sim(Team.Id.RED))
	assert_eq(hud.result_text(), MatchHud.TEXT_DEFEAT)


func test_time_is_shown_as_minutes_and_seconds() -> void:
	var hud: MatchHud = _make_hud()
	var sim: Sim = Sim.new(SEED)
	for i in TICKS_FOR_ONE_MINUTE_TWO_SECONDS:
		sim.tick()
	hud.show_sim(sim)
	assert_eq(hud.time_text(), "01:02")


func _make_hud() -> MatchHud:
	var hud: MatchHud = MatchHud.new()
	add_child_autofree(hud)
	return hud


func _ended_sim(winner: Team.Id) -> Sim:
	var sim: Sim = Sim.new(SEED)
	sim.end_match(winner)
	return sim


func test_fps_is_shown_as_a_number_with_unit() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_sim(Sim.new(SEED))
	assert_true(hud.fps_text().ends_with("FPS"))


func test_controls_hint_names_the_pc_keys() -> void:
	var hud: MatchHud = _make_hud()
	assert_true(hud.hint_text().contains("WASD"))
