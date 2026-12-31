extends GutTest

const HP: float = 900.4
const PHYSICAL_ATTACK: float = 40.4
const MAGIC_POWER: float = 20.3
const DEFENSE: float = 35.0
const ATTACK_SPEED: float = 1.5
const EXPECTED_COOLDOWN_TICKS: int = 13
const SLOW_ATTACK_SPEED: float = 100.0
const RANGE: float = 4.5
const MOVE_SPEED: float = 8.5


func _spec() -> HeroSpec:
	var spec: HeroSpec = HeroSpec.new()
	spec.damage_type = HeroSpec.DamageType.MIXED
	spec.max_hp = HP
	spec.physical_attack = PHYSICAL_ATTACK
	spec.magic_power = MAGIC_POWER
	spec.physical_defense = DEFENSE
	spec.magic_defense = DEFENSE / 2.0
	spec.attack_speed = ATTACK_SPEED
	spec.attack_range = RANGE
	spec.move_speed = MOVE_SPEED
	return spec


func test_spec_numbers_become_unit_stats() -> void:
	var stats: UnitStats = GameData.hero_stats_from_spec(_spec())
	assert_eq(stats.kind, UnitStats.Kind.HERO)
	assert_eq(stats.max_hp, 900)
	assert_eq(stats.attack_damage, 61)
	assert_eq(stats.attack_range, RANGE)
	assert_eq(stats.move_speed, MOVE_SPEED)
	assert_eq(stats.attack_cooldown_ticks, EXPECTED_COOLDOWN_TICKS)


func test_spec_damage_type_and_defense_carry_over() -> void:
	var stats: UnitStats = GameData.hero_stats_from_spec(_spec())
	assert_eq(stats.damage_type, HeroSpec.DamageType.MIXED)
	assert_eq(stats.physical_defense, DEFENSE)
	assert_eq(stats.magic_defense, DEFENSE / 2.0)
	assert_eq(stats.attack_type(), UnitStats.AttackType.RANGED)


func test_spec_hero_respawns_and_heals_like_the_default_hero() -> void:
	var stats: UnitStats = GameData.hero_stats_from_spec(_spec())
	assert_eq(stats.respawn_ticks, GameData.HERO_RESPAWN_TICKS)
	assert_eq(stats.base_heal_per_tick, GameData.HERO_BASE_HEAL_PER_TICK)


func test_cooldown_is_never_below_one_tick() -> void:
	var spec: HeroSpec = _spec()
	spec.attack_speed = SLOW_ATTACK_SPEED
	assert_eq(GameData.hero_stats_from_spec(spec).attack_cooldown_ticks, 1)


func test_spec_with_no_attack_speed_is_rejected_and_logged() -> void:
	var entries: Array = []
	Log.sink = func(level: int, tag: String, message: String) -> void:
		entries.append([level, tag, message])
	var spec: HeroSpec = _spec()
	spec.attack_speed = 0.0
	assert_null(GameData.hero_stats_from_spec(spec))
	assert_eq(entries.size(), 1)
	Log.reset()
