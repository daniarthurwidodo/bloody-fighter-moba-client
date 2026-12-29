extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const NEAR: Vector2 = Vector2(1.0, 0.0)
const FAR: Vector2 = Vector2(50.0, 0.0)
const OUTER_RANK: int = 0
const INNER_RANK: int = 1
const COOLDOWN_TICKS: int = Factory.DEFAULT_COOLDOWN_TICKS
const HP: int = Factory.DEFAULT_HP
const DAMAGE: int = Factory.DEFAULT_DAMAGE


func test_tower_hits_enemy_minion_in_range() -> void:
	var sim: Sim = Sim.new(SEED)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, OUTER_RANK)
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	sim.add_unit(tower)
	sim.add_unit(minion)
	sim.tick()
	assert_eq(minion.hp, HP - tower.stats.attack_damage)


func test_tower_waits_for_cooldown_before_next_hit() -> void:
	var sim: Sim = Sim.new(SEED)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, OUTER_RANK)
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	sim.add_unit(tower)
	sim.add_unit(minion)
	sim.tick()
	for i in COOLDOWN_TICKS - 1:
		sim.tick()
	assert_eq(minion.hp, HP - DAMAGE, "no second hit during cooldown")
	sim.tick()
	assert_eq(minion.hp, HP - 2 * DAMAGE, "second hit when cooldown ends")


func test_tower_does_not_attack_out_of_range() -> void:
	var sim: Sim = Sim.new(SEED)
	sim.add_unit(Factory.make_tower(Team.Id.BLUE, Vector2.ZERO, OUTER_RANK))
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, FAR)
	sim.add_unit(minion)
	sim.tick()
	assert_eq(minion.hp, HP)


func test_minion_prefers_enemy_minion_over_tower() -> void:
	var sim: Sim = Sim.new(SEED)
	var attacker: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, OUTER_RANK)
	var enemy_minion: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, NEAR)
	sim.add_unit(attacker)
	sim.add_unit(tower)
	sim.add_unit(enemy_minion)
	sim.tick()
	assert_eq(enemy_minion.hp, HP - DAMAGE)
	assert_eq(tower.hp, HP)


func test_minion_cannot_hurt_inner_tower_while_outer_tower_lives() -> void:
	var sim: Sim = Sim.new(SEED)
	var attacker: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	var outer: Unit = Factory.make_tower(Team.Id.BLUE, FAR, OUTER_RANK)
	var inner: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, INNER_RANK)
	sim.add_unit(attacker)
	sim.add_unit(outer)
	sim.add_unit(inner)
	sim.tick()
	assert_eq(inner.hp, HP)


func test_minion_cannot_hurt_base_while_a_tower_lives() -> void:
	var sim: Sim = Sim.new(SEED)
	var attacker: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, FAR, INNER_RANK)
	var base: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.BASE, NEAR)
	sim.add_unit(attacker)
	sim.add_unit(tower)
	sim.add_unit(base)
	sim.tick()
	assert_eq(base.hp, HP)


func test_minion_hurts_base_when_all_towers_are_gone() -> void:
	var sim: Sim = Sim.new(SEED)
	var attacker: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	var base: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.BASE, NEAR)
	sim.add_unit(attacker)
	sim.add_unit(base)
	sim.tick()
	assert_eq(base.hp, HP - DAMAGE)
