extends GutTest

const TOLERANCE: float = 0.0001


func _sum(values: Array) -> float:
	var total: float = 0.0
	for value: float in values:
		total += value
	return total


func test_every_role_template_has_a_row_that_sums_to_one() -> void:
	for role: int in HeroSpec.Role.values():
		assert_almost_eq(_sum(HeroSpecData.ROLE_SHARES[role]), 1.0, TOLERANCE, "role %d" % role)


func test_every_specialty_tilt_sums_to_zero() -> void:
	for specialty: int in HeroSpec.Specialty.values():
		assert_almost_eq(_sum(HeroSpecData.SPECIALTY_TILT[specialty]), 0.0, TOLERANCE, "specialty %d" % specialty)


func test_every_lane_weight_row_sums_to_one() -> void:
	for lane: int in HeroSpec.Lane.values():
		assert_almost_eq(_sum(HeroSpecData.LANE_WEIGHTS[lane]), 1.0, TOLERANCE, "lane %d" % lane)


func test_every_row_has_one_entry_per_stat() -> void:
	var stat_count: int = HeroSpec.Stat.size()
	for role: int in HeroSpec.Role.values():
		assert_eq(HeroSpecData.ROLE_SHARES[role].size(), stat_count)
	for specialty: int in HeroSpec.Specialty.values():
		assert_eq(HeroSpecData.SPECIALTY_TILT[specialty].size(), stat_count)
	for lane: int in HeroSpec.Lane.values():
		assert_eq(HeroSpecData.LANE_WEIGHTS[lane].size(), stat_count)
	assert_eq(HeroSpecData.STAT_BASE.size(), stat_count)
	assert_eq(HeroSpecData.STAT_PRICE.size(), stat_count)
	assert_eq(HeroSpecData.STAT_MAX.size(), stat_count)


func test_every_role_has_a_default_damage_type_it_allows() -> void:
	for role: int in HeroSpec.Role.values():
		var damage_type: int = HeroSpecData.DEFAULT_DAMAGE_TYPE[role]
		assert_true(HeroSpecData.ALLOWED_DAMAGE_TYPES[role].has(damage_type), "role %d" % role)
