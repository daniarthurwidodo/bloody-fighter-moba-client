extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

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


func test_living_hero_shows_no_respawn_timer() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_respawn(Factory.make_hero(Team.Id.BLUE, Vector2.ZERO))
	assert_eq(hud.respawn_text(), "")


func test_dead_hero_shows_seconds_until_respawn() -> void:
	var hud: MatchHud = _make_hud()
	var hero: Unit = _dead_hero(10 * GameData.TICKS_PER_SECOND)
	hud.show_respawn(hero)
	assert_eq(hud.respawn_text(), MatchHud.TEXT_RESPAWN % 10)


func test_respawn_timer_rounds_a_part_second_up() -> void:
	var hud: MatchHud = _make_hud()
	hud.show_respawn(_dead_hero(2 * GameData.TICKS_PER_SECOND + 1))
	assert_eq(hud.respawn_text(), MatchHud.TEXT_RESPAWN % 3)


func test_respawn_timer_counts_down_with_the_sim() -> void:
	var hud: MatchHud = _make_hud()
	var hero: Unit = _dead_hero(3 * GameData.TICKS_PER_SECOND)
	hero.respawn_ticks_left -= GameData.TICKS_PER_SECOND
	hud.show_respawn(hero)
	assert_eq(hud.respawn_text(), MatchHud.TEXT_RESPAWN % 2)


func test_respawn_timer_hides_after_the_hero_respawns() -> void:
	var hud: MatchHud = _make_hud()
	var hero: Unit = _dead_hero(GameData.TICKS_PER_SECOND)
	hud.show_respawn(hero)
	hero.respawn()
	hud.show_respawn(hero)
	assert_eq(hud.respawn_text(), "")


func _dead_hero(ticks_left: int) -> Unit:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	hero.take_damage(hero.hp)
	hero.respawn_ticks_left = ticks_left
	return hero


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
