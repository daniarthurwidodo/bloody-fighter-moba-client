extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const HEAL: int = 4
const DAMAGE: int = 100
const FAR_FROM_BASE: Vector2 = Vector2(0.0, 0.0)

var _errors: Array = []


func before_each() -> void:
	Log.reset()
	_errors = []
	Log.sink = func(level: int, _tag: String, _message: String) -> void:
		if level == Log.Level.ERROR:
			_errors.append(level)


func after_each() -> void:
	Log.reset()


func test_hero_at_own_base_heals_each_tick() -> void:
	var sim: Sim = _map_sim()
	var hero: Unit = _add_hero(sim, LaneData.base_position(Team.Id.BLUE))
	hero.take_damage(DAMAGE)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP - DAMAGE + HEAL)


func test_heal_never_goes_above_max_hp() -> void:
	var sim: Sim = _map_sim()
	var hero: Unit = _add_hero(sim, LaneData.base_position(Team.Id.BLUE))
	hero.take_damage(HEAL - 1)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP)


func test_hero_away_from_base_does_not_heal() -> void:
	var sim: Sim = _map_sim()
	var hero: Unit = _add_hero(sim, FAR_FROM_BASE)
	hero.take_damage(DAMAGE)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP - DAMAGE)


func test_hero_does_not_heal_at_the_enemy_base() -> void:
	var sim: Sim = _map_sim()
	var hero: Unit = _add_hero(sim, LaneData.base_position(Team.Id.RED))
	hero.take_damage(DAMAGE)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP - DAMAGE)


func test_unit_without_base_heal_does_not_heal() -> void:
	var sim: Sim = _map_sim()
	var minion: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, LaneData.base_position(Team.Id.BLUE))
	sim.add_unit(minion)
	minion.take_damage(DAMAGE)
	sim.tick()
	assert_eq(minion.hp, Factory.DEFAULT_HP - DAMAGE)


func test_dead_hero_is_not_healed() -> void:
	var sim: Sim = _map_sim()
	var hero: Unit = _add_hero(sim, LaneData.base_position(Team.Id.BLUE))
	hero.take_damage(hero.hp)
	sim.tick()
	assert_eq(hero.hp, 0)


func test_negative_heal_is_rejected_and_logged() -> void:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	hero.take_damage(DAMAGE)
	hero.heal(-HEAL)
	assert_eq(hero.hp, Factory.HERO_HP - DAMAGE)
	assert_eq(_errors.size(), 1)


## No map: the heal rule only needs the base positions, and towers would shoot the test hero.
func _map_sim() -> Sim:
	return Sim.new(SEED)


func _add_hero(sim: Sim, position: Vector2) -> Unit:
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, position)
	hero.stats.base_heal_per_tick = HEAL
	sim.add_unit(hero)
	return hero
