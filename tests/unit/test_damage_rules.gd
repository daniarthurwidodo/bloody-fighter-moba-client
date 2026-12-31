extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const SEED: int = 1
const NEAR: Vector2 = Vector2(1.0, 0.0)
const DAMAGE: int = 100
## Defense equal to the defense scale halves the damage.
const HALVING_DEFENSE: float = HeroSpec.DEFENSE_SCALE
const HUGE_DEFENSE: float = 100000.0
## 60 physical damage halved is 30, plus 40 magic damage untouched.
const MIXED_EXPECTED: int = 70


func _stats(damage_type: HeroSpec.DamageType, damage: int = DAMAGE) -> UnitStats:
	var stats: UnitStats = Factory.make_stats(UnitStats.Kind.HERO)
	stats.attack_damage = damage
	stats.damage_type = damage_type
	return stats


func _defender(physical_defense: float, magic_defense: float) -> UnitStats:
	var stats: UnitStats = Factory.make_stats(UnitStats.Kind.HERO)
	stats.physical_defense = physical_defense
	stats.magic_defense = magic_defense
	return stats


func test_no_defense_takes_full_damage() -> void:
	assert_eq(DamageRules.damage_dealt(_stats(HeroSpec.DamageType.PHYSICAL), _defender(0.0, 0.0)), DAMAGE)


func test_physical_damage_is_cut_by_physical_defense() -> void:
	assert_eq(DamageRules.damage_dealt(_stats(HeroSpec.DamageType.PHYSICAL), _defender(HALVING_DEFENSE, 0.0)), DAMAGE / 2)


func test_physical_damage_ignores_magic_defense() -> void:
	assert_eq(DamageRules.damage_dealt(_stats(HeroSpec.DamageType.PHYSICAL), _defender(0.0, HALVING_DEFENSE)), DAMAGE)


func test_magic_damage_is_cut_by_magic_defense_only() -> void:
	var attacker: UnitStats = _stats(HeroSpec.DamageType.MAGIC)
	assert_eq(DamageRules.damage_dealt(attacker, _defender(HALVING_DEFENSE, 0.0)), DAMAGE)
	assert_eq(DamageRules.damage_dealt(attacker, _defender(0.0, HALVING_DEFENSE)), DAMAGE / 2)


func test_mixed_damage_splits_by_type() -> void:
	var attacker: UnitStats = _stats(HeroSpec.DamageType.MIXED)
	assert_eq(DamageRules.damage_dealt(attacker, _defender(HALVING_DEFENSE, 0.0)), MIXED_EXPECTED)


func test_a_hit_that_has_damage_always_deals_at_least_one() -> void:
	assert_eq(DamageRules.damage_dealt(_stats(HeroSpec.DamageType.PHYSICAL, 1), _defender(HUGE_DEFENSE, 0.0)), 1)


func test_no_attack_damage_deals_nothing() -> void:
	assert_eq(DamageRules.damage_dealt(_stats(HeroSpec.DamageType.PHYSICAL, 0), _defender(0.0, 0.0)), 0)


func test_unit_attack_uses_the_defense_of_the_target() -> void:
	var attacker: Unit = Unit.new(Team.Id.BLUE, Vector2.ZERO, _stats(HeroSpec.DamageType.PHYSICAL))
	var target: Unit = Unit.new(Team.Id.RED, NEAR, _defender(HALVING_DEFENSE, 0.0))
	attacker.attack(target)
	assert_eq(target.hp, target.stats.max_hp - DAMAGE / 2)


func test_sim_hit_uses_damage_type_and_defense() -> void:
	var sim: Sim = Sim.new(SEED)
	var attacker: Unit = Unit.new(Team.Id.BLUE, Vector2.ZERO, _stats(HeroSpec.DamageType.MAGIC))
	var target: Unit = Unit.new(Team.Id.RED, NEAR, _defender(HALVING_DEFENSE, 0.0))
	sim.add_unit(attacker)
	sim.add_unit(target)
	sim.tick()
	assert_eq(target.hp, target.stats.max_hp - DAMAGE, "physical defense does not cut magic damage")
