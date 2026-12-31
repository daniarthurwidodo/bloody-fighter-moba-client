extends GutTest

const HP: float = 1200.0
const DEFENSE: float = 60.0
const EHP_DEFENSE_BASE: float = 120.0


func _make_spec() -> HeroSpec:
	var spec: HeroSpec = HeroSpec.new()
	spec.max_hp = HP
	spec.physical_defense = DEFENSE
	spec.magic_defense = 0.0
	return spec


func test_physical_ehp_uses_physical_defense() -> void:
	var expected: float = HP * (EHP_DEFENSE_BASE + DEFENSE) / EHP_DEFENSE_BASE
	assert_almost_eq(_make_spec().ehp_physical(), expected, 0.001)


func test_magic_ehp_uses_magic_defense() -> void:
	assert_almost_eq(_make_spec().ehp_magic(), HP, 0.001)


func test_power_is_zero_at_the_free_baseline() -> void:
	var spec: HeroSpec = HeroSpec.new()
	spec.max_hp = HeroSpecData.STAT_BASE[HeroSpec.Stat.HP]
	spec.attack_speed = HeroSpecData.STAT_BASE[HeroSpec.Stat.ATTACK_SPEED]
	spec.attack_range = HeroSpecData.STAT_BASE[HeroSpec.Stat.RANGE]
	spec.move_speed = HeroSpecData.STAT_BASE[HeroSpec.Stat.MOVE_SPEED]
	spec.physical_attack = HeroSpecData.STAT_BASE[HeroSpec.Stat.ATTACK]
	assert_almost_eq(spec.power(), 0.0, 0.001)


func test_power_counts_both_attack_types() -> void:
	var physical: HeroSpec = HeroSpec.new()
	physical.physical_attack = HeroSpecData.STAT_BASE[HeroSpec.Stat.ATTACK] + 10.0
	var split: HeroSpec = HeroSpec.new()
	split.physical_attack = HeroSpecData.STAT_BASE[HeroSpec.Stat.ATTACK] + 6.0
	split.magic_power = 4.0
	assert_almost_eq(split.power(), physical.power(), 0.001)
