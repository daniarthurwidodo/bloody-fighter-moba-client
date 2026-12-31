extends GutTest

const SEED_COUNT: int = 20
const POWER_TOLERANCE: float = 0.05
const MIXED_PHYSICAL_SHARE: float = 0.6
const SHARE_TOLERANCE: float = 0.0001
const MAX_RETRIES: int = 10
const BASE_SEED: int = 7

const ROLE_LANE: Dictionary = {
	HeroSpec.Role.TANK: HeroSpec.Lane.ROAM,
	HeroSpec.Role.FIGHTER: HeroSpec.Lane.EXP,
	HeroSpec.Role.ASSASSIN: HeroSpec.Lane.JUNGLE,
	HeroSpec.Role.MAGE: HeroSpec.Lane.MID,
	HeroSpec.Role.MARKSMAN: HeroSpec.Lane.GOLD,
	HeroSpec.Role.SUPPORT: HeroSpec.Lane.ROAM,
}

var _entries: Array = []


func before_each() -> void:
	Log.reset()
	_entries = []
	Log.sink = func(level: int, tag: String, message: String) -> void:
		_entries.append([level, tag, message])


func after_each() -> void:
	Log.reset()


func _request(role: HeroSpec.Role, rng_seed: int = BASE_SEED) -> HeroSpecRequest:
	var request: HeroSpecRequest = HeroSpecRequest.new(role, ROLE_LANE[role])
	request.rng_seed = rng_seed
	return request


func _error_count() -> int:
	return _entries.filter(func(entry: Array) -> bool: return entry[0] == Log.Level.ERROR).size()


func test_same_request_gives_identical_specs() -> void:
	var a: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.FIGHTER))
	var b: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.FIGHTER))
	assert_not_null(a)
	assert_eq(a.max_hp, b.max_hp)
	assert_eq(a.physical_attack, b.physical_attack)
	assert_eq(a.attack_speed, b.attack_speed)
	assert_eq(a.move_speed, b.move_speed)
	assert_eq(a.rng_seed, b.rng_seed)


func test_different_seeds_give_different_specs() -> void:
	var a: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.FIGHTER, 1))
	var b: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.FIGHTER, 100))
	assert_ne(a.max_hp, b.max_hp)


func test_every_role_makes_a_spec_with_power_within_five_percent_of_budget() -> void:
	for role: int in HeroSpec.Role.values():
		for rng_seed: int in SEED_COUNT:
			var spec: HeroSpec = HeroSpecGenerator.generate(_request(role, rng_seed))
			assert_not_null(spec, "role %d seed %d" % [role, rng_seed])
			if spec == null:
				continue
			assert_almost_eq(spec.power(), spec.budget, spec.budget * POWER_TOLERANCE, "role %d seed %d" % [role, rng_seed])


func test_spec_seed_is_request_seed_plus_retries() -> void:
	var spec: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.MAGE))
	assert_between(spec.rng_seed, BASE_SEED, BASE_SEED + MAX_RETRIES - 1)


func test_lane_that_does_not_fit_fails_with_an_error_log() -> void:
	var request: HeroSpecRequest = HeroSpecRequest.new(HeroSpec.Role.TANK, HeroSpec.Lane.GOLD)
	assert_null(HeroSpecGenerator.generate(request))
	assert_eq(_error_count(), 1)


func test_tilt_keeps_shares_at_one_and_non_negative() -> void:
	for role: int in HeroSpec.Role.values():
		for specialty: int in HeroSpec.Specialty.values():
			var specialties: Array[HeroSpec.Specialty] = [specialty]
			var shares: PackedFloat64Array = HeroSpecGenerator.tilted_shares(role, specialties)
			var total: float = 0.0
			for share: float in shares:
				assert_gte(share, 0.0)
				total += share
			assert_almost_eq(total, 1.0, SHARE_TOLERANCE, "role %d specialty %d" % [role, specialty])


func test_guard_raises_tank_defense_share() -> void:
	var none: Array[HeroSpec.Specialty] = []
	var guard: Array[HeroSpec.Specialty] = [HeroSpec.Specialty.GUARD]
	var plain: PackedFloat64Array = HeroSpecGenerator.tilted_shares(HeroSpec.Role.TANK, none)
	var tilted: PackedFloat64Array = HeroSpecGenerator.tilted_shares(HeroSpec.Role.TANK, guard)
	assert_gt(tilted[HeroSpec.Stat.DEFENSE], plain[HeroSpec.Stat.DEFENSE])


func test_specialty_the_role_does_not_accept_fails_with_an_error_log() -> void:
	var request: HeroSpecRequest = _request(HeroSpec.Role.MARKSMAN)
	request.specialties = [HeroSpec.Specialty.GUARD]
	assert_null(HeroSpecGenerator.generate(request))
	assert_eq(_error_count(), 1)


func test_three_specialties_fail_with_an_error_log() -> void:
	var request: HeroSpecRequest = _request(HeroSpec.Role.FIGHTER)
	request.specialties = [HeroSpec.Specialty.BURST, HeroSpec.Specialty.CHASE, HeroSpec.Specialty.REAP]
	assert_null(HeroSpecGenerator.generate(request))
	assert_eq(_error_count(), 1)


func test_repeated_specialty_fails_with_an_error_log() -> void:
	var request: HeroSpecRequest = _request(HeroSpec.Role.FIGHTER)
	request.specialties = [HeroSpec.Specialty.BURST, HeroSpec.Specialty.BURST]
	assert_null(HeroSpecGenerator.generate(request))
	assert_eq(_error_count(), 1)


func test_damage_type_the_role_does_not_accept_fails_with_an_error_log() -> void:
	var request: HeroSpecRequest = _request(HeroSpec.Role.TANK)
	request.damage_type = HeroSpec.DamageType.MAGIC
	assert_null(HeroSpecGenerator.generate(request))
	assert_eq(_error_count(), 1)


func test_magic_hero_has_magic_power_and_no_physical_attack() -> void:
	var spec: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.MAGE))
	assert_eq(spec.physical_attack, 0.0)
	assert_gt(spec.magic_power, 0.0)


func test_physical_hero_has_physical_attack_and_no_magic_power() -> void:
	var spec: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.MARKSMAN))
	assert_eq(spec.magic_power, 0.0)
	assert_gt(spec.physical_attack, 0.0)


func test_mixed_hero_splits_attack_sixty_forty() -> void:
	var request: HeroSpecRequest = _request(HeroSpec.Role.FIGHTER)
	request.damage_type = HeroSpec.DamageType.MIXED
	var spec: HeroSpec = HeroSpecGenerator.generate(request)
	var ratio: float = spec.physical_attack / (spec.physical_attack + spec.magic_power)
	assert_almost_eq(ratio, MIXED_PHYSICAL_SHARE, SHARE_TOLERANCE)


func test_mixed_hero_budget_is_ten_percent_lower() -> void:
	var physical: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.FIGHTER))
	var request: HeroSpecRequest = _request(HeroSpec.Role.FIGHTER)
	request.damage_type = HeroSpec.DamageType.MIXED
	var mixed: HeroSpec = HeroSpecGenerator.generate(request)
	assert_almost_eq(mixed.budget, physical.budget * HeroSpecData.MIXED_BUDGET_FACTOR, 0.001)


func test_defense_splits_evenly_between_types() -> void:
	var spec: HeroSpec = HeroSpecGenerator.generate(_request(HeroSpec.Role.TANK))
	assert_almost_eq(spec.physical_defense, spec.magic_defense, 0.001)


func test_marksman_and_mage_are_ranged_and_fighter_tank_assassin_are_melee() -> void:
	var ranged: Array[int] = [HeroSpec.Role.MARKSMAN, HeroSpec.Role.MAGE]
	var melee: Array[int] = [HeroSpec.Role.FIGHTER, HeroSpec.Role.TANK, HeroSpec.Role.ASSASSIN]
	for rng_seed: int in SEED_COUNT:
		for role: int in ranged:
			assert_eq(HeroSpecGenerator.generate(_request(role, rng_seed)).attack_type(), UnitStats.AttackType.RANGED, "role %d seed %d" % [role, rng_seed])
		for role: int in melee:
			assert_eq(HeroSpecGenerator.generate(_request(role, rng_seed)).attack_type(), UnitStats.AttackType.MELEE, "role %d seed %d" % [role, rng_seed])
