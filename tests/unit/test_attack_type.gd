extends GutTest

const MELEE_RANGE: float = 2.0
const JUST_UNDER: float = 3.4


func _stats_with_range(attack_range: float) -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.attack_range = attack_range
	return stats


func test_short_range_is_melee() -> void:
	assert_eq(_stats_with_range(MELEE_RANGE).attack_type(), UnitStats.AttackType.MELEE)
	assert_eq(_stats_with_range(JUST_UNDER).attack_type(), UnitStats.AttackType.MELEE)


func test_range_at_the_limit_or_more_is_ranged() -> void:
	assert_eq(_stats_with_range(GameData.RANGED_MIN_RANGE).attack_type(), UnitStats.AttackType.RANGED)
	assert_eq(_stats_with_range(GameData.RANGED_MIN_RANGE + 1.0).attack_type(), UnitStats.AttackType.RANGED)


func test_default_units_have_the_expected_attack_type() -> void:
	assert_eq(GameData.melee_minion_stats().attack_type(), UnitStats.AttackType.MELEE)
	assert_eq(GameData.ranged_minion_stats().attack_type(), UnitStats.AttackType.RANGED)
	assert_eq(GameData.tower_stats(0).attack_type(), UnitStats.AttackType.RANGED)
	assert_eq(GameData.hero_stats().attack_type(), UnitStats.AttackType.MELEE)


func test_default_units_deal_physical_damage_and_have_no_defense() -> void:
	for stats: UnitStats in [GameData.melee_minion_stats(), GameData.tower_stats(0), GameData.hero_stats()]:
		assert_eq(stats.damage_type, HeroSpec.DamageType.PHYSICAL)
		assert_eq(stats.physical_defense, 0.0)
		assert_eq(stats.magic_defense, 0.0)


func test_spec_attack_type_follows_its_range() -> void:
	var spec: HeroSpec = HeroSpec.new()
	spec.attack_range = MELEE_RANGE
	assert_eq(spec.attack_type(), UnitStats.AttackType.MELEE)
	spec.attack_range = GameData.RANGED_MIN_RANGE
	assert_eq(spec.attack_type(), UnitStats.AttackType.RANGED)
