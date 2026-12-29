extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const EPSILON: float = 0.0001
const CLOSE: Vector2 = Vector2(3.0, 0.0)
const CLOSER_PLUS: Vector2 = Vector2(4.0, 0.0)
const FAR: Vector2 = Vector2(30.0, 0.0)
const MANY_TICKS: int = 400

var _errors: Array = []


func before_each() -> void:
	Log.reset()
	_errors = []
	Log.sink = func(level: int, _tag: String, _message: String) -> void:
		if level == Log.Level.ERROR:
			_errors.append(level)


func after_each() -> void:
	Log.reset()


func test_hero_walks_toward_a_far_target_and_ignores_a_closer_enemy() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var decoy: Unit = _add_enemy(sim, CLOSE)
	var target: Unit = _add_enemy(sim, FAR)
	sim.submit(AttackCommand.new(hero, target))
	sim.tick()
	assert_gt(hero.position.x, 0.0, "moved toward the target")
	assert_eq(decoy.hp, Factory.DEFAULT_HP, "did not auto-attack the decoy")


func test_hero_in_range_hits_the_chosen_target_not_the_closest() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var closest: Unit = _add_enemy(sim, CLOSE)
	var chosen: Unit = _add_enemy(sim, CLOSER_PLUS)
	sim.submit(AttackCommand.new(hero, chosen))
	sim.tick()
	assert_eq(chosen.hp, Factory.DEFAULT_HP - hero.stats.attack_damage)
	assert_eq(closest.hp, Factory.DEFAULT_HP)


func test_hero_stops_when_the_target_is_in_range() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var target: Unit = _add_enemy(sim, FAR)
	target.stats.attack_damage = 0
	sim.submit(AttackCommand.new(hero, target))
	for i in MANY_TICKS:
		sim.tick()
	assert_lte(hero.distance_to(target), hero.stats.attack_range + EPSILON)
	var stopped_at: Vector2 = hero.position
	sim.tick()
	assert_eq(hero.position, stopped_at)


func test_order_ends_when_the_target_dies_and_auto_attack_returns() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var other: Unit = _add_enemy(sim, CLOSE)
	var target: Unit = _add_enemy(sim, CLOSER_PLUS)
	target.take_damage(target.hp - 1)
	sim.submit(AttackCommand.new(hero, target))
	sim.tick()
	assert_null(hero.focus_target)
	for i in hero.stats.attack_cooldown_ticks:
		sim.tick()
	assert_lt(other.hp, Factory.DEFAULT_HP)


func test_move_command_cancels_the_order() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var target: Unit = _add_enemy(sim, FAR)
	sim.submit(AttackCommand.new(hero, target))
	sim.tick()
	sim.submit(MoveCommand.new(hero, Vector2.UP))
	sim.tick()
	assert_null(hero.focus_target)


func test_stop_command_does_not_cancel_the_order() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var target: Unit = _add_enemy(sim, FAR)
	sim.submit(AttackCommand.new(hero, target))
	sim.tick()
	sim.submit(MoveCommand.new(hero, Vector2.ZERO))
	sim.tick()
	assert_eq(hero.focus_target, target)


func test_order_on_a_friend_is_ignored() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var friend: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, CLOSE)
	sim.add_unit(friend)
	sim.submit(AttackCommand.new(hero, friend))
	sim.tick()
	assert_null(hero.focus_target)


func test_order_on_a_protected_tower_is_ignored() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var outer: Unit = Factory.make_tower(Team.Id.RED, FAR, 0)
	var inner: Unit = Factory.make_tower(Team.Id.RED, CLOSE, 1)
	sim.add_unit(outer)
	sim.add_unit(inner)
	sim.submit(AttackCommand.new(hero, inner))
	sim.tick()
	assert_null(hero.focus_target)


func test_order_without_target_is_ignored_and_logged() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	sim.submit(AttackCommand.new(hero, null))
	sim.tick()
	assert_null(hero.focus_target)
	assert_eq(_errors.size(), 1)


func test_dead_hero_ignores_the_order() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = _add_hero(sim)
	var target: Unit = _add_enemy(sim, CLOSE)
	hero.take_damage(hero.hp)
	sim.submit(AttackCommand.new(hero, target))
	sim.tick()
	assert_null(hero.focus_target)


func test_respawn_clears_the_order() -> void:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	hero.focus_target = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, CLOSE)
	hero.take_damage(hero.hp)
	hero.respawn()
	assert_null(hero.focus_target)


func _add_hero(sim: Sim) -> Unit:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	return hero


func _add_enemy(sim: Sim, position: Vector2) -> Unit:
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, position)
	enemy.stats.move_speed = 0.0
	sim.add_unit(enemy)
	return enemy
