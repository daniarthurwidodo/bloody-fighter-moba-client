extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const NEAR: Vector2 = Vector2(1.0, 0.0)
const OUTER_RANK: int = 0
const INNER_RANK: int = 1


func test_same_team_cannot_attack() -> void:
	var a: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, NEAR)
	var b: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, NEAR)
	assert_false(CombatRules.can_attack(a, b, [a, b]))


func test_enemy_minion_can_be_attacked() -> void:
	var a: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, NEAR)
	var b: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	assert_true(CombatRules.can_attack(a, b, [a, b]))


func test_dead_target_cannot_be_attacked() -> void:
	var a: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, NEAR)
	var b: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	b.take_damage(b.hp)
	assert_false(CombatRules.can_attack(a, b, [a, b]))


func test_structure_cannot_attack_structure() -> void:
	var tower: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, OUTER_RANK)
	var enemy_tower: Unit = Factory.make_tower(Team.Id.RED, NEAR, OUTER_RANK)
	assert_false(CombatRules.can_attack(tower, enemy_tower, [tower, enemy_tower]))


func test_inner_tower_is_protected_while_outer_tower_lives() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var outer: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, OUTER_RANK)
	var inner: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, INNER_RANK)
	assert_false(CombatRules.can_attack(minion, inner, [minion, outer, inner]))


func test_inner_tower_can_be_attacked_after_outer_tower_is_gone() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var inner: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, INNER_RANK)
	assert_true(CombatRules.can_attack(minion, inner, [minion, inner]))


func test_outer_tower_can_be_attacked() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var outer: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, OUTER_RANK)
	var inner: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, INNER_RANK)
	assert_true(CombatRules.can_attack(minion, outer, [minion, outer, inner]))


func test_base_is_protected_while_any_tower_lives() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var inner: Unit = Factory.make_tower(Team.Id.BLUE, NEAR, INNER_RANK)
	var base: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.BASE, NEAR)
	assert_false(CombatRules.can_attack(minion, base, [minion, inner, base]))


func test_base_can_be_attacked_when_no_tower_lives() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var base: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.BASE, NEAR)
	assert_true(CombatRules.can_attack(minion, base, [minion, base]))


func test_enemy_towers_do_not_protect_the_base() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var enemy_tower: Unit = Factory.make_tower(Team.Id.RED, NEAR, OUTER_RANK)
	var base: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.BASE, NEAR)
	assert_true(CombatRules.can_attack(minion, base, [minion, enemy_tower, base]))
