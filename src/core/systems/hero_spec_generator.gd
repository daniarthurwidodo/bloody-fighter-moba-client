class_name HeroSpecGenerator
extends RefCounted
## Builds a hero spec from a role, a lane, up to two specialties and a damage type.
## The same request gives the same spec. Steps: tilt the role shares, jitter by seed, convert to stats, validate.

const LOG_TAG: String = "herospec"
const HALF: float = 0.5


## Returns null and logs an error when the request is bad or no seed gives a valid hero.
static func generate(request: HeroSpecRequest) -> HeroSpec:
	var problem: String = _find_request_problem(request)
	if not problem.is_empty():
		Log.error(LOG_TAG, "bad request (role %d, lane %d): %s" % [request.role, request.lane, problem])
		return null
	for attempt: int in HeroSpecData.MAX_ATTEMPTS:
		var spec: HeroSpec = _try_build(request, request.rng_seed + attempt)
		if spec != null:
			return spec
	Log.error(LOG_TAG, "no valid hero after %d tries (role %d, lane %d, seed %d)" % [
		HeroSpecData.MAX_ATTEMPTS, request.role, request.lane, request.rng_seed])
	return null


## Role shares plus the specialty tilts. Sums to 1, no share below 0.
static func tilted_shares(role: HeroSpec.Role, specialties: Array[HeroSpec.Specialty]) -> PackedFloat64Array:
	var shares: PackedFloat64Array = PackedFloat64Array(HeroSpecData.ROLE_SHARES[role])
	for stat: int in shares.size():
		var tilt: float = 0.0
		for specialty: HeroSpec.Specialty in specialties:
			tilt += HeroSpecData.SPECIALTY_TILT[specialty][stat]
		shares[stat] = maxf(shares[stat] + clampf(tilt, -HeroSpecData.MAX_TILT_PER_STAT, HeroSpecData.MAX_TILT_PER_STAT), 0.0)
	return _normalized(shares)


static func _find_request_problem(request: HeroSpecRequest) -> String:
	if request.specialties.size() > HeroSpecData.MAX_SPECIALTIES:
		return "more than %d specialties" % HeroSpecData.MAX_SPECIALTIES
	for specialty: HeroSpec.Specialty in request.specialties:
		if request.specialties.count(specialty) > 1:
			return "specialty %d repeated" % specialty
		if not HeroSpecData.ALLOWED_SPECIALTIES[request.role].has(specialty):
			return "role does not accept specialty %d" % specialty
	if not HeroSpecData.ALLOWED_DAMAGE_TYPES[request.role].has(request.damage_type):
		return "role does not accept damage type %d" % request.damage_type
	return ""


static func _try_build(request: HeroSpecRequest, rng_seed: int) -> HeroSpec:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rng_seed
	var shares: PackedFloat64Array = _jittered(tilted_shares(request.role, request.specialties), rng)
	if _lane_fit(shares, request.lane) < HeroSpecData.MIN_LANE_FIT:
		return null
	var spec: HeroSpec = _spec_from_shares(request, shares, rng_seed)
	if absf(spec.power() - spec.budget) > spec.budget * HeroSpecData.POWER_TOLERANCE:
		return null
	return spec


## ponytail: plain jitter, not a Dirichlet draw. Same effect (heroes differ but stay in role), no gamma sampler.
static func _jittered(shares: PackedFloat64Array, rng: RandomNumberGenerator) -> PackedFloat64Array:
	var jittered: PackedFloat64Array = shares.duplicate()
	for stat: int in jittered.size():
		jittered[stat] *= 1.0 + rng.randf_range(-HeroSpecData.SHARE_JITTER, HeroSpecData.SHARE_JITTER)
	return _normalized(jittered)


static func _normalized(shares: PackedFloat64Array) -> PackedFloat64Array:
	var total: float = 0.0
	for share: float in shares:
		total += share
	var result: PackedFloat64Array = shares.duplicate()
	for stat: int in result.size():
		result[stat] /= total
	return result


## Cosine of the hero shares and the lane weights: 1 is a perfect fit, 0 is none.
static func _lane_fit(shares: PackedFloat64Array, lane: HeroSpec.Lane) -> float:
	var weights: PackedFloat64Array = PackedFloat64Array(HeroSpecData.LANE_WEIGHTS[lane])
	var dot: float = 0.0
	var share_sq: float = 0.0
	var weight_sq: float = 0.0
	for stat: int in shares.size():
		dot += shares[stat] * weights[stat]
		share_sq += shares[stat] * shares[stat]
		weight_sq += weights[stat] * weights[stat]
	return dot / sqrt(share_sq * weight_sq)


static func _stat_value(stat: HeroSpec.Stat, shares: PackedFloat64Array, budget: float) -> float:
	var base: float = HeroSpecData.STAT_BASE[stat]
	var value: float = base + shares[stat] * budget / HeroSpecData.STAT_PRICE[stat]
	return clampf(value, base, HeroSpecData.STAT_MAX[stat])


static func _spec_from_shares(request: HeroSpecRequest, shares: PackedFloat64Array, rng_seed: int) -> HeroSpec:
	var spec: HeroSpec = HeroSpec.new()
	spec.role = request.role
	spec.lane = request.lane
	spec.specialties = request.specialties.duplicate()
	spec.damage_type = request.damage_type
	spec.rng_seed = rng_seed
	spec.budget = HeroSpecData.BASE_BUDGET
	if request.damage_type == HeroSpec.DamageType.MIXED:
		spec.budget *= HeroSpecData.MIXED_BUDGET_FACTOR
	spec.max_hp = _stat_value(HeroSpec.Stat.HP, shares, spec.budget)
	spec.physical_defense = _stat_value(HeroSpec.Stat.DEFENSE, shares, spec.budget) * HALF
	spec.magic_defense = spec.physical_defense
	_set_attack(spec, _stat_value(HeroSpec.Stat.ATTACK, shares, spec.budget))
	spec.attack_speed = _stat_value(HeroSpec.Stat.ATTACK_SPEED, shares, spec.budget)
	spec.attack_range = _stat_value(HeroSpec.Stat.RANGE, shares, spec.budget)
	spec.move_speed = _stat_value(HeroSpec.Stat.MOVE_SPEED, shares, spec.budget)
	spec.utility = _stat_value(HeroSpec.Stat.UTILITY, shares, spec.budget)
	return spec


static func _set_attack(spec: HeroSpec, total_attack: float) -> void:
	match spec.damage_type:
		HeroSpec.DamageType.PHYSICAL:
			spec.physical_attack = total_attack
		HeroSpec.DamageType.MAGIC:
			spec.magic_power = total_attack
		HeroSpec.DamageType.MIXED:
			spec.physical_attack = total_attack * HeroSpecData.MIXED_PHYSICAL_SHARE
			spec.magic_power = total_attack - spec.physical_attack
