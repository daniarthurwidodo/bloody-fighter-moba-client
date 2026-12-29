extends GutTest

const SEED: int = 1
const IDLE_TICKS: int = 10


func test_match_keeps_running_while_both_bases_stand() -> void:
	var sim: Sim = _map_sim()
	for i in IDLE_TICKS:
		sim.tick()
	assert_eq(sim.state, Sim.MatchState.RUNNING)
	assert_eq(sim.winner, Team.Id.NONE)


func test_destroyed_blue_base_ends_match_and_red_wins() -> void:
	var sim: Sim = _map_sim()
	_destroy_base(sim, Team.Id.BLUE)
	sim.tick()
	assert_eq(sim.state, Sim.MatchState.ENDED)
	assert_eq(sim.winner, Team.Id.RED)


func test_destroyed_red_base_ends_match_and_blue_wins() -> void:
	var sim: Sim = _map_sim()
	_destroy_base(sim, Team.Id.RED)
	sim.tick()
	assert_eq(sim.state, Sim.MatchState.ENDED)
	assert_eq(sim.winner, Team.Id.BLUE)


func test_sim_without_map_never_ends_by_itself() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.tick()
	assert_eq(sim.state, Sim.MatchState.RUNNING)


func test_units_stop_changing_after_the_match_ends() -> void:
	var sim: Sim = _map_sim()
	_destroy_base(sim, Team.Id.BLUE)
	sim.tick()
	var before: Dictionary = sim.snapshot()
	sim.tick()
	assert_eq(sim.snapshot(), before)


func _map_sim() -> Sim:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	return sim


func _destroy_base(sim: Sim, team: Team.Id) -> void:
	for unit in sim.units:
		if unit.team == team and unit.stats.kind == UnitStats.Kind.BASE:
			unit.take_damage(unit.hp)
