extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const EPSILON: float = 0.0001
const SHORT_HOP: float = 0.05
const LONG_WAY: float = 10.0
const WALK_TICKS: int = 2000


func test_minion_moves_toward_next_waypoint_by_one_step() -> void:
	var sim: Sim = Sim.new(SEED)
	var minion: Unit = _minion_on_path(PackedVector2Array([Vector2.ZERO, Vector2(LONG_WAY, 0.0)]))
	sim.add_unit(minion)
	sim.tick()
	var step: float = minion.stats.move_speed / GameData.TICKS_PER_SECOND
	assert_almost_eq(minion.position.x, step, EPSILON)


func test_minion_does_not_overshoot_and_advances_to_next_waypoint() -> void:
	var sim: Sim = Sim.new(SEED)
	var path: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2(SHORT_HOP, 0.0), Vector2(LONG_WAY, 0.0)])
	var minion: Unit = _minion_on_path(path)
	sim.add_unit(minion)
	sim.tick()
	assert_almost_eq(minion.position.x, SHORT_HOP, EPSILON)
	assert_eq(minion.path_index, 2)


func test_minion_stops_at_end_of_path() -> void:
	var sim: Sim = Sim.new(SEED)
	var minion: Unit = _minion_on_path(PackedVector2Array([Vector2.ZERO, Vector2(SHORT_HOP, 0.0)]))
	sim.add_unit(minion)
	sim.tick()
	sim.tick()
	assert_almost_eq(minion.position.x, SHORT_HOP, EPSILON)


func test_minion_with_enemy_in_range_stands_still_and_attacks() -> void:
	var sim: Sim = Sim.new(SEED)
	var minion: Unit = _minion_on_path(PackedVector2Array([Vector2.ZERO, Vector2(LONG_WAY, 0.0)]))
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(1.0, 0.0))
	enemy.stats.move_speed = 0.0
	sim.add_unit(minion)
	sim.add_unit(enemy)
	sim.tick()
	assert_eq(minion.position, Vector2.ZERO)
	assert_eq(enemy.hp, Factory.DEFAULT_HP - minion.stats.attack_damage)


func test_structure_never_moves() -> void:
	var sim: Sim = Sim.new(SEED)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, 0)
	sim.add_unit(tower)
	sim.tick()
	assert_eq(tower.position, Vector2.ZERO)


func _minion_on_path(path: PackedVector2Array) -> Unit:
	var minion: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, path[0])
	minion.path = path
	minion.path_index = 1
	return minion


func test_steered_hero_cannot_leave_the_platform_sideways() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.set_move_direction(Vector2.DOWN)
	for i in WALK_TICKS:
		sim.tick()
	assert_lte(hero.position.y, LaneData.PLATFORM_HALF_DEPTH)


func test_steered_hero_cannot_leave_the_platform_past_the_end() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.set_move_direction(Vector2.RIGHT)
	for i in WALK_TICKS:
		sim.tick()
	var edge: float = LaneData.WAYPOINTS[LaneData.WAYPOINTS.size() - 1].x + LaneData.PLATFORM_END_MARGIN
	assert_lte(hero.position.x, edge)
