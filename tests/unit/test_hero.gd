extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const NEAR: Vector2 = Vector2(1.0, 0.0)
const AWAY: Vector2 = Vector2(30.0, 0.0)
const RESPAWN_TICKS: int = Factory.HERO_RESPAWN_TICKS


func test_hero_is_not_a_structure() -> void:
	assert_false(Factory.make_hero(Team.Id.BLUE, Vector2.ZERO).is_structure())


func test_dead_hero_stays_in_sim() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.take_damage(hero.hp)
	sim.tick()
	assert_true(sim.units.has(hero))
	assert_eq(hero.hp, 0)


func test_dead_hero_does_not_attack_and_cannot_be_attacked() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	sim.add_unit(hero)
	sim.add_unit(minion)
	hero.take_damage(hero.hp)
	sim.tick()
	assert_eq(minion.hp, Factory.DEFAULT_HP, "dead hero did not hit")
	assert_eq(hero.hp, 0, "hero was not hit again below zero")


func test_hero_is_still_dead_before_respawn_time() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.take_damage(hero.hp)
	for i in RESPAWN_TICKS - 1:
		sim.tick()
	assert_true(hero.is_dead())


func test_hero_respawns_at_spawn_position_with_full_hp() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.position = AWAY
	hero.take_damage(hero.hp)
	for i in RESPAWN_TICKS:
		sim.tick()
	assert_false(hero.is_dead())
	assert_eq(hero.hp, hero.stats.max_hp)
	assert_eq(hero.position, Vector2.ZERO)


func test_respawned_hero_has_no_cooldown_left() -> void:
	var sim: Sim = Sim.new(SEED)
	var hero: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	sim.add_unit(hero)
	hero.cooldown_ticks_left = RESPAWN_TICKS * 10
	hero.take_damage(hero.hp)
	for i in RESPAWN_TICKS:
		sim.tick()
	assert_eq(hero.cooldown_ticks_left, 0)


func test_tower_hits_enemy_hero_when_no_minion_in_range() -> void:
	var sim: Sim = Sim.new(SEED)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, 0)
	var hero: Unit = Factory.make_hero(Team.Id.RED, NEAR)
	sim.add_unit(tower)
	sim.add_unit(hero)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP - tower.stats.attack_damage)


func test_tower_prefers_minion_over_hero() -> void:
	var sim: Sim = Sim.new(SEED)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, 0)
	var hero: Unit = Factory.make_hero(Team.Id.RED, NEAR)
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	sim.add_unit(tower)
	sim.add_unit(hero)
	sim.add_unit(minion)
	sim.tick()
	assert_eq(hero.hp, Factory.HERO_HP)
	assert_eq(minion.hp, Factory.DEFAULT_HP - tower.stats.attack_damage)


func test_hero_data_is_valid() -> void:
	var stats: UnitStats = GameData.hero_stats()
	assert_eq(stats.kind, UnitStats.Kind.HERO)
	assert_gt(stats.respawn_ticks, 0)
	assert_gt(stats.move_speed, 0.0)
