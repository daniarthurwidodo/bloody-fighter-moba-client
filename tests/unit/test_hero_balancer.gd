extends GutTest

const GAMES: int = 1000
const MATCHES: int = 5000
const NEUTRAL_WINS: int = 500
const NEUTRAL_BANS: int = 100
const HIGH_WINS: int = 560
const SLIGHT_HIGH_WINS: int = 528
const WIN_LIMIT_WINS: int = 580
const EMERGENCY_WINS: int = 700
const FIGHTER_COUNT: int = 5
const NERF_STEP: float = -0.05
const BUFF_STEP: float = 0.05
const STEP_REPEATS: int = 20
const POWER_EPSILON: float = 0.001
const SEED_STRIDE: int = 3

var _entries: Array = []
var _evaluate_calls: int = 0


func before_each() -> void:
	Log.reset()
	_entries = []
	_evaluate_calls = 0
	Log.sink = func(level: int, tag: String, message: String) -> void:
		_entries.append([level, tag, message])


func after_each() -> void:
	Log.reset()


func _specs() -> Array[HeroSpec]:
	var specs: Array[HeroSpec] = []
	for index: int in FIGHTER_COUNT:
		var request: HeroSpecRequest = HeroSpecRequest.new(HeroSpec.Role.FIGHTER, HeroSpec.Lane.EXP)
		request.rng_seed = index * SEED_STRIDE
		specs.append(HeroSpecGenerator.generate(request))
	return specs


## Every hero gets `wins`, except the last one, which gets `outlier_wins`.
func _records(specs: Array[HeroSpec], wins: int, outlier_wins: int) -> Array[BalanceRecord]:
	var records: Array[BalanceRecord] = []
	for index: int in specs.size():
		var record: BalanceRecord = BalanceRecord.new(specs[index])
		record.games = GAMES
		record.wins = outlier_wins if index == specs.size() - 1 else wins
		record.bans = NEUTRAL_BANS
		record.matches = MATCHES
		records.append(record)
	return records


func _evaluator(wins: int, outlier_wins: int) -> Callable:
	return func(specs: Array[HeroSpec]) -> Array[BalanceRecord]:
		_evaluate_calls += 1
		return _records(specs, wins, outlier_wins)


func test_nerf_step_lowers_every_stat_amount_by_at_most_five_percent() -> void:
	var spec: HeroSpec = _specs()[0]
	var nerfed: HeroSpec = HeroBalancer.apply_step(spec, NERF_STEP)
	var ratio: float = (nerfed.max_hp - HeroSpecData.STAT_BASE[HeroSpec.Stat.HP]) / (spec.max_hp - HeroSpecData.STAT_BASE[HeroSpec.Stat.HP])
	assert_lt(ratio, 1.0)
	assert_gte(ratio, 1.0 + NERF_STEP)
	assert_gte(nerfed.power(), spec.budget * (1.0 - HeroSpecData.POWER_TOLERANCE))


func test_apply_step_leaves_the_input_spec_unchanged() -> void:
	var spec: HeroSpec = _specs()[0]
	var hp: float = spec.max_hp
	HeroBalancer.apply_step(spec, NERF_STEP)
	assert_eq(spec.max_hp, hp)


func test_buff_step_raises_hp() -> void:
	var spec: HeroSpec = _specs()[0]
	assert_gt(HeroBalancer.apply_step(spec, BUFF_STEP).max_hp, spec.max_hp)


func test_repeated_buffs_never_pass_five_percent_over_budget() -> void:
	var spec: HeroSpec = _specs()[0]
	for repeat: int in STEP_REPEATS:
		spec = HeroBalancer.apply_step(spec, BUFF_STEP)
	assert_lte(spec.power(), spec.budget * (1.0 + HeroSpecData.POWER_TOLERANCE) + POWER_EPSILON)


func test_repeated_nerfs_never_pass_five_percent_under_budget() -> void:
	var spec: HeroSpec = _specs()[0]
	for repeat: int in STEP_REPEATS:
		spec = HeroBalancer.apply_step(spec, NERF_STEP)
	assert_gte(spec.power(), spec.budget * (1.0 - HeroSpecData.POWER_TOLERANCE) - POWER_EPSILON)


func test_apply_step_keeps_the_attack_type_split() -> void:
	var request: HeroSpecRequest = HeroSpecRequest.new(HeroSpec.Role.FIGHTER, HeroSpec.Lane.EXP)
	request.damage_type = HeroSpec.DamageType.MIXED
	var spec: HeroSpec = HeroSpecGenerator.generate(request)
	var tuned: HeroSpec = HeroBalancer.apply_step(spec, BUFF_STEP)
	assert_almost_eq(tuned.physical_attack / (tuned.physical_attack + tuned.magic_power), HeroSpecData.MIXED_PHYSICAL_SHARE, 0.0001)


func test_round_keeps_a_watch_hero_and_the_rest() -> void:
	var specs: Array[HeroSpec] = _specs()
	var next: Array[HeroSpec] = HeroBalancer.run_round(_records(specs, NEUTRAL_WINS, HIGH_WINS))
	assert_eq(next.size(), specs.size())
	assert_eq(next[0].max_hp, specs[0].max_hp)
	assert_eq(next[specs.size() - 1].max_hp, specs[specs.size() - 1].max_hp, "watch only: pick rate is normal")


func test_round_buffs_the_weak_hero() -> void:
	var specs: Array[HeroSpec] = _specs()
	var last: int = specs.size() - 1
	var next: Array[HeroSpec] = HeroBalancer.run_round(_records(specs, NEUTRAL_WINS, GAMES - HIGH_WINS))
	assert_gt(next[last].max_hp, specs[last].max_hp)


func test_round_nerfs_an_emergency_hero() -> void:
	var specs: Array[HeroSpec] = _specs()
	var last: int = specs.size() - 1
	var next: Array[HeroSpec] = HeroBalancer.run_round(_records(specs, NEUTRAL_WINS, EMERGENCY_WINS))
	assert_lt(next[last].max_hp, specs[last].max_hp)


func test_balanced_when_every_hero_is_near_half() -> void:
	assert_true(HeroBalancer.is_balanced(_records(_specs(), NEUTRAL_WINS, NEUTRAL_WINS)))


func test_not_balanced_when_one_hero_is_far_from_half() -> void:
	assert_false(HeroBalancer.is_balanced(_records(_specs(), NEUTRAL_WINS, WIN_LIMIT_WINS)))


func test_not_balanced_when_the_role_mean_is_off() -> void:
	assert_false(HeroBalancer.is_balanced(_records(_specs(), SLIGHT_HIGH_WINS, SLIGHT_HIGH_WINS)))


func test_balance_stops_after_one_evaluation_when_already_balanced() -> void:
	var specs: Array[HeroSpec] = _specs()
	var result: Array[HeroSpec] = HeroBalancer.balance(specs, _evaluator(NEUTRAL_WINS, NEUTRAL_WINS))
	assert_eq(_evaluate_calls, 1)
	assert_eq(result[0].max_hp, specs[0].max_hp)


func test_balance_stops_after_the_round_limit_and_warns() -> void:
	HeroBalancer.balance(_specs(), _evaluator(NEUTRAL_WINS, WIN_LIMIT_WINS))
	assert_eq(_evaluate_calls, BalanceData.MAX_ROUNDS)
	assert_eq(_entries.filter(func(entry: Array) -> bool: return entry[0] == Log.Level.WARN).size(), 1)


func test_balance_with_a_wrong_record_count_logs_an_error_and_returns_the_specs() -> void:
	var specs: Array[HeroSpec] = _specs()
	var short: Callable = func(_specs: Array[HeroSpec]) -> Array[BalanceRecord]:
		return []
	var result: Array[HeroSpec] = HeroBalancer.balance(specs, short)
	assert_eq(result.size(), specs.size())
	assert_eq(_entries.filter(func(entry: Array) -> bool: return entry[0] == Log.Level.ERROR).size(), 1)
