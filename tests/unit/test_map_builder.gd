extends GutTest

const SEED: int = 1
const TOWERS_PER_TEAM: int = 2


func test_each_team_has_one_base_and_two_towers() -> void:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	for team in [Team.Id.BLUE, Team.Id.RED]:
		assert_eq(_count(sim, team, UnitStats.Kind.BASE), 1)
		assert_eq(_count(sim, team, UnitStats.Kind.TOWER), TOWERS_PER_TEAM)


func test_towers_have_ranks_zero_and_one() -> void:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	var ranks: Array = []
	for unit in sim.units:
		if unit.team == Team.Id.BLUE and unit.stats.kind == UnitStats.Kind.TOWER:
			ranks.append(unit.stats.tower_rank)
	ranks.sort()
	assert_eq(ranks, [0, 1])


func test_structures_stand_at_lane_data_positions() -> void:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	for unit in sim.units:
		if unit.stats.kind == UnitStats.Kind.BASE:
			assert_eq(unit.position, LaneData.base_position(unit.team))
		else:
			assert_eq(unit.position, LaneData.tower_position(unit.team, unit.stats.tower_rank))


func _count(sim: Sim, team: Team.Id, kind: UnitStats.Kind) -> int:
	var total: int = 0
	for unit in sim.units:
		if unit.team == team and unit.stats.kind == kind:
			total += 1
	return total


func test_add_hero_puts_a_hero_at_the_team_base() -> void:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	var hero: Unit = MapBuilder.add_hero(sim, Team.Id.RED)
	assert_eq(hero.stats.kind, UnitStats.Kind.HERO)
	assert_eq(hero.team, Team.Id.RED)
	assert_eq(hero.position, LaneData.base_position(Team.Id.RED))
	assert_true(sim.units.has(hero))
