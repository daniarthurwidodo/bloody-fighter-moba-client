extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const EPSILON: float = 0.0001
const RIGHT: Vector2 = Vector2.RIGHT
const LONG_DRAG: Vector2 = Vector2(5.0, 0.0)
const DIAGONAL_3_4: Vector2 = Vector2(3.0, 4.0)
const NEAR: Vector2 = Vector2(1.0, 0.0)
const RESPAWN_TICKS: int = Factory.HERO_RESPAWN_TICKS

var _errors: Array = []


func before_each() -> void:
	Log.reset()
	_errors = []
	Log.sink = func(level: int, _tag: String, _message: String) -> void:
		if level == Log.Level.ERROR:
			_errors.append(level)


func after_each() -> void:
	Log.reset()


func test_hero_moves_one_step_in_command_direction() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	assert_almost_eq(hero.position.x, _step(hero), EPSILON)
	assert_almost_eq(hero.position.y, 0.0, EPSILON)


func test_long_drag_is_not_faster_than_full_speed() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, LONG_DRAG))
	sim.tick()
	assert_almost_eq(hero.position.length(), _step(hero), EPSILON)


func test_diagonal_drag_moves_at_most_full_speed() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, DIAGONAL_3_4))
	sim.tick()
	assert_almost_eq(hero.position.length(), _step(hero), EPSILON)
	assert_gt(hero.position.y, 0.0)


func test_hero_keeps_moving_until_released() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	sim.tick()
	assert_almost_eq(hero.position.x, 2.0 * _step(hero), EPSILON)


func test_release_stops_the_hero() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	sim.submit(MoveCommand.new(hero, Vector2.ZERO))
	var stopped_at: Vector2 = hero.position
	sim.tick()
	sim.tick()
	assert_eq(hero.position, stopped_at)


func test_dead_hero_does_not_move() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	hero.take_damage(hero.hp)
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	assert_eq(hero.position, Vector2.ZERO)


func test_respawned_hero_does_not_keep_old_direction() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	hero.take_damage(hero.hp)
	for i in RESPAWN_TICKS:
		sim.tick()
	sim.tick()
	assert_eq(hero.position, hero.spawn_position)


func test_hero_moves_even_with_an_enemy_in_range() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.add_unit(Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR))
	sim.submit(MoveCommand.new(hero, RIGHT))
	sim.tick()
	assert_gt(hero.position.x, 0.0)


func test_command_without_unit_is_ignored_and_logged() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.submit(MoveCommand.new(null, RIGHT))
	sim.tick()
	assert_eq(_errors.size(), 1)


func _add_hero(sim: Sim) -> Unit:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	return hero


func _step(hero: Unit) -> float:
	return hero.stats.move_speed / GameData.TICKS_PER_SECOND
