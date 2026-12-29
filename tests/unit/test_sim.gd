extends GutTest

const SEED: int = 12345
const OTHER_SEED: int = 54321
const LONG_RUN_TICKS: int = 1000
const UNIT_HP: int = 50


func test_new_sim_is_running_at_tick_zero() -> void:
	var sim: Sim = Sim.new(SEED)
	assert_eq(sim.tick_count, 0)
	assert_eq(sim.state, Sim.MatchState.RUNNING)


func test_tick_increases_tick_count_by_one() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.tick()
	assert_eq(sim.tick_count, 1)


func test_same_seed_and_ticks_give_same_snapshot() -> void:
	var first: Sim = _run(SEED, LONG_RUN_TICKS)
	var second: Sim = _run(SEED, LONG_RUN_TICKS)
	assert_eq(first.snapshot(), second.snapshot())


func test_different_seed_gives_different_snapshot() -> void:
	var first: Sim = _run(SEED, LONG_RUN_TICKS)
	var second: Sim = _run(OTHER_SEED, LONG_RUN_TICKS)
	assert_ne(first.snapshot(), second.snapshot())


func test_end_match_sets_ended_state() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.end_match()
	assert_eq(sim.state, Sim.MatchState.ENDED)


func test_tick_does_nothing_after_match_ended() -> void:
	var sim: Sim = _run(SEED, 3)
	sim.end_match()
	var before: Dictionary = sim.snapshot()
	sim.tick()
	assert_eq(sim.snapshot(), before)


func _run(seed_value: int, ticks: int) -> Sim:
	var sim: Sim = Sim.new(seed_value)
	for i in ticks:
		sim.tick()
	return sim


func test_tick_removes_dead_units() -> void:
	var sim: Sim = Sim.new(SEED)
	var alive: Unit = _make_unit(Team.Id.BLUE)
	var dead: Unit = _make_unit(Team.Id.RED)
	dead.take_damage(UNIT_HP)
	sim.add_unit(alive)
	sim.add_unit(dead)
	sim.tick()
	assert_eq(sim.units, [alive])


func test_tick_keeps_living_units() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.add_unit(_make_unit(Team.Id.BLUE))
	sim.tick()
	assert_eq(sim.units.size(), 1)


func _make_unit(team: Team.Id) -> Unit:
	var stats: UnitStats = UnitStats.new()
	stats.max_hp = UNIT_HP
	return Unit.new(team, Vector2.ZERO, stats)
