extends GutTest

const SEED: int = 1
const MAX_SPAWN_DRIFT: float = 1.0


func test_no_minions_before_first_wave() -> void:
	var sim: Sim = _sim_at_tick(GameData.FIRST_WAVE_TICK - 1)
	assert_eq(_minions(sim, Team.Id.BLUE).size(), 0)
	assert_eq(_minions(sim, Team.Id.RED).size(), 0)


func test_each_team_gets_a_wave_at_first_wave_tick() -> void:
	var sim: Sim = _sim_at_tick(GameData.FIRST_WAVE_TICK)
	for team in [Team.Id.BLUE, Team.Id.RED]:
		var minions: Array[Unit] = _minions(sim, team)
		assert_eq(minions.size(), GameData.WAVE_MELEE_COUNT + GameData.WAVE_RANGED_COUNT)
		assert_eq(_ranged(minions).size(), GameData.WAVE_RANGED_COUNT)


func test_wave_spawns_at_own_base() -> void:
	var sim: Sim = _sim_at_tick(GameData.FIRST_WAVE_TICK)
	for team in [Team.Id.BLUE, Team.Id.RED]:
		var base: Vector2 = LaneData.base_position(team)
		for minion in _minions(sim, team):
			assert_lt(minion.position.distance_to(base), MAX_SPAWN_DRIFT)


func test_next_wave_appears_at_base_after_the_interval() -> void:
	var sim: Sim = _sim_at_tick(GameData.FIRST_WAVE_TICK + GameData.WAVE_INTERVAL_TICKS)
	var per_wave: int = GameData.WAVE_MELEE_COUNT + GameData.WAVE_RANGED_COUNT
	var base: Vector2 = LaneData.base_position(Team.Id.BLUE)
	var at_base: Array[Unit] = _minions(sim, Team.Id.BLUE).filter(
		func(unit: Unit) -> bool: return unit.position.distance_to(base) < MAX_SPAWN_DRIFT)
	assert_eq(at_base.size(), per_wave)


func test_sim_without_map_spawns_nothing() -> void:
	var sim: Sim = Sim.new(SEED)
	for i in GameData.FIRST_WAVE_TICK:
		sim.tick()
	assert_eq(sim.units.size(), 0)


func _sim_at_tick(target_tick: int) -> Sim:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	while sim.tick_count < target_tick:
		sim.tick()
	return sim


func _minions(sim: Sim, team: Team.Id) -> Array[Unit]:
	var found: Array[Unit] = []
	for unit in sim.units:
		if unit.team == team and unit.stats.kind == UnitStats.Kind.MINION:
			found.append(unit)
	return found


func _ranged(minions: Array[Unit]) -> Array[Unit]:
	return minions.filter(func(unit: Unit) -> bool: return unit.stats.attack_range == GameData.RANGED_MINION_RANGE)
