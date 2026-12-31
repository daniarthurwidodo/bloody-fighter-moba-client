class_name HeroBalancer
extends RefCounted
## Moves hero stats a small step toward a 50% win rate. The match results come from outside.
## A step shifts stats by their role share, then keeps power within the budget band, so buffs cannot creep up.

const LOG_TAG: String = "balance"


## One round: a new spec for every record, in the same order. The input specs are not changed.
static func run_round(records: Array[BalanceRecord]) -> Array[HeroSpec]:
	var verdicts: Array[BalanceRules.Verdict] = BalanceRules.verdicts(records)
	var next: Array[HeroSpec] = []
	var changed: int = 0
	for index: int in records.size():
		var error: float = BalanceRules.shrunk_win_rate(records[index].wins, records[index].games) - BalanceData.HALF
		var step: float = BalanceRules.step_for(verdicts[index], error)
		next.append(apply_step(records[index].spec, step))
		changed += 1 if step != 0.0 else 0
	Log.info(LOG_TAG, "round done: %d of %d heroes changed" % [changed, records.size()])
	return next


## True when every hero is near 50% and every role mean is near 50%.
static func is_balanced(records: Array[BalanceRecord]) -> bool:
	var sums: PackedFloat64Array = PackedFloat64Array()
	sums.resize(HeroSpec.Role.size())
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(HeroSpec.Role.size())
	for record: BalanceRecord in records:
		var win_rate: float = BalanceRules.shrunk_win_rate(record.wins, record.games)
		if absf(win_rate - BalanceData.HALF) >= BalanceData.STOP_WIN_GAP:
			return false
		sums[record.spec.role] += win_rate
		counts[record.spec.role] += 1
	for role: int in sums.size():
		if counts[role] > 0 and absf(sums[role] / counts[role] - BalanceData.HALF) >= BalanceData.STOP_ROLE_MEAN_GAP:
			return false
	return true


## Runs rounds until balanced or out of rounds. `evaluate` takes the specs and returns one record per spec.
static func balance(specs: Array[HeroSpec], evaluate: Callable) -> Array[HeroSpec]:
	var current: Array[HeroSpec] = specs
	for round_number: int in BalanceData.MAX_ROUNDS:
		var records: Array[BalanceRecord] = evaluate.call(current)
		if records.size() != current.size():
			Log.error(LOG_TAG, "evaluate gave %d records for %d specs" % [records.size(), current.size()])
			return current
		if is_balanced(records):
			Log.info(LOG_TAG, "balanced after %d rounds" % round_number)
			return current
		current = run_round(records)
	Log.warn(LOG_TAG, "not balanced after %d rounds" % BalanceData.MAX_ROUNDS)
	return current


## Scales each stat above its free base by `1 + step * role share`, then pulls power back into the budget band.
static func apply_step(spec: HeroSpec, step: float) -> HeroSpec:
	var tuned: HeroSpec = spec.copy()
	var factors: PackedFloat64Array = PackedFloat64Array()
	for share: float in HeroSpecGenerator.tilted_shares(spec.role, spec.specialties):
		factors.append(1.0 + step * share)
	_scale_amounts(tuned, factors)
	var power: float = tuned.power()
	var target: float = clampf(power, spec.budget * (1.0 - HeroSpecData.POWER_TOLERANCE), spec.budget * (1.0 + HeroSpecData.POWER_TOLERANCE))
	if power > 0.0 and not is_equal_approx(power, target):
		var uniform: PackedFloat64Array = factors.duplicate()
		uniform.fill(target / power)
		_scale_amounts(tuned, uniform)
	return tuned


static func _scale_amounts(spec: HeroSpec, factors: PackedFloat64Array) -> void:
	spec.max_hp = _scaled(spec.max_hp, HeroSpec.Stat.HP, factors)
	var defense_ratio: float = _pair_ratio(spec.physical_defense + spec.magic_defense, HeroSpec.Stat.DEFENSE, factors)
	spec.physical_defense *= defense_ratio
	spec.magic_defense *= defense_ratio
	var attack_ratio: float = _pair_ratio(spec.physical_attack + spec.magic_power, HeroSpec.Stat.ATTACK, factors)
	spec.physical_attack *= attack_ratio
	spec.magic_power *= attack_ratio
	spec.attack_speed = _scaled(spec.attack_speed, HeroSpec.Stat.ATTACK_SPEED, factors)
	spec.attack_range = _scaled(spec.attack_range, HeroSpec.Stat.RANGE, factors)
	spec.move_speed = _scaled(spec.move_speed, HeroSpec.Stat.MOVE_SPEED, factors)
	spec.utility = _scaled(spec.utility, HeroSpec.Stat.UTILITY, factors)


static func _scaled(value: float, stat: HeroSpec.Stat, factors: PackedFloat64Array) -> float:
	var base: float = HeroSpecData.STAT_BASE[stat]
	return base + (value - base) * factors[stat]


## Factor for a stat that is split in two parts (attack, defense): both parts keep their ratio.
static func _pair_ratio(total: float, stat: HeroSpec.Stat, factors: PackedFloat64Array) -> float:
	if total <= 0.0:
		return 1.0
	return _scaled(total, stat, factors) / total
