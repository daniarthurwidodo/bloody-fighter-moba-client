extends GutTest

const GAMES: int = 1000
const MATCHES: int = 5000
const NEUTRAL_WINS: int = 500
const NEUTRAL_BANS: int = 100
const HIGH_WIN_WINS: int = 560
const EMERGENCY_WINS: int = 700
const LOW_WIN_WINS: int = 440
const HIGH_BANS: int = 1000
const DOUBLE_GAMES: int = 2000
const DOUBLE_GAMES_HIGH_WINS: int = 1120
const DOUBLE_GAMES_NEUTRAL_WINS: int = 1000
const NEUTRAL_COUNT: int = 4
const POWER_LOSS: float = 100.0
const SHRINK_WINS: int = 12
const SHRINK_GAMES: int = 20
const SHRINK_EXPECTED: float = 212.0 / 420.0
const LOPSIDED_SHARE: float = 0.81
const EDGE_SHARE: float = 0.8
const DAMAGE_TOTAL: float = 100.0


func _record(wins: int, games: int = GAMES, bans: int = NEUTRAL_BANS) -> BalanceRecord:
	var request: HeroSpecRequest = HeroSpecRequest.new(HeroSpec.Role.FIGHTER, HeroSpec.Lane.EXP)
	var record: BalanceRecord = BalanceRecord.new(HeroSpecGenerator.generate(request))
	record.wins = wins
	record.games = games
	record.bans = bans
	record.matches = MATCHES
	return record


## Four neutral fighters and one outlier, which is the last record.
func _group(outlier: BalanceRecord, neutral_games: int = GAMES, neutral_wins: int = NEUTRAL_WINS) -> Array[BalanceRecord]:
	var records: Array[BalanceRecord] = []
	for index: int in NEUTRAL_COUNT:
		records.append(_record(neutral_wins, neutral_games))
	records.append(outlier)
	return records


func _outlier_verdict(records: Array[BalanceRecord]) -> BalanceRules.Verdict:
	return BalanceRules.verdicts(records)[records.size() - 1]


func test_shrunk_win_rate_pulls_a_small_sample_to_half() -> void:
	assert_almost_eq(BalanceRules.shrunk_win_rate(SHRINK_WINS, SHRINK_GAMES), SHRINK_EXPECTED, 0.0001)


func test_shrunk_win_rate_of_no_games_is_half() -> void:
	assert_eq(BalanceRules.shrunk_win_rate(0, 0), BalanceData.HALF)


func test_step_follows_error_and_is_capped() -> void:
	assert_almost_eq(BalanceRules.step_from_error(0.02), -BalanceData.ETA * 0.02, 0.00001)
	assert_eq(BalanceRules.step_from_error(0.5), -BalanceData.MAX_STEP)
	assert_eq(BalanceRules.step_from_error(-0.5), BalanceData.MAX_STEP)


func test_all_neutral_heroes_are_kept() -> void:
	for verdict: int in BalanceRules.verdicts(_group(_record(NEUTRAL_WINS))):
		assert_eq(verdict, BalanceRules.Verdict.KEEP)


func test_high_win_and_high_pick_is_nerf() -> void:
	var records: Array[BalanceRecord] = _group(_record(DOUBLE_GAMES_HIGH_WINS, DOUBLE_GAMES), GAMES, NEUTRAL_WINS)
	assert_eq(_outlier_verdict(records), BalanceRules.Verdict.NERF)


func test_high_win_with_normal_pick_is_watch() -> void:
	assert_eq(_outlier_verdict(_group(_record(HIGH_WIN_WINS))), BalanceRules.Verdict.WATCH)


func test_win_rate_above_emergency_line_is_emergency() -> void:
	assert_eq(_outlier_verdict(_group(_record(EMERGENCY_WINS))), BalanceRules.Verdict.EMERGENCY)


func test_low_win_with_normal_pick_is_buff() -> void:
	assert_eq(_outlier_verdict(_group(_record(LOW_WIN_WINS))), BalanceRules.Verdict.BUFF)


func test_low_win_and_low_pick_is_kept_when_power_is_at_budget() -> void:
	var records: Array[BalanceRecord] = _group(_record(LOW_WIN_WINS), DOUBLE_GAMES, DOUBLE_GAMES_NEUTRAL_WINS)
	assert_eq(_outlier_verdict(records), BalanceRules.Verdict.KEEP)


func test_low_win_and_low_pick_is_buff_when_power_is_under_budget() -> void:
	var weak: BalanceRecord = _record(LOW_WIN_WINS)
	weak.spec.max_hp -= POWER_LOSS
	var records: Array[BalanceRecord] = _group(weak, DOUBLE_GAMES, DOUBLE_GAMES_NEUTRAL_WINS)
	assert_eq(_outlier_verdict(records), BalanceRules.Verdict.BUFF)


func test_mid_win_with_high_ban_is_light_nerf() -> void:
	assert_eq(_outlier_verdict(_group(_record(NEUTRAL_WINS, GAMES, HIGH_BANS))), BalanceRules.Verdict.NERF_LIGHT)


func test_nerf_buff_and_emergency_steps() -> void:
	assert_lt(BalanceRules.step_for(BalanceRules.Verdict.NERF, 0.03), 0.0)
	assert_gt(BalanceRules.step_for(BalanceRules.Verdict.BUFF, -0.03), 0.0)
	assert_eq(BalanceRules.step_for(BalanceRules.Verdict.EMERGENCY, 0.07), -BalanceData.MAX_STEP)
	assert_eq(BalanceRules.step_for(BalanceRules.Verdict.NERF_LIGHT, 0.0), -BalanceData.MAX_STEP * BalanceData.LIGHT_FACTOR)
	assert_eq(BalanceRules.step_for(BalanceRules.Verdict.WATCH, 0.03), 0.0)
	assert_eq(BalanceRules.step_for(BalanceRules.Verdict.KEEP, 0.0), 0.0)


func test_damage_mix_above_eighty_percent_is_lopsided() -> void:
	assert_true(BalanceRules.is_lopsided(LOPSIDED_SHARE * DAMAGE_TOTAL, (1.0 - LOPSIDED_SHARE) * DAMAGE_TOTAL))
	assert_true(BalanceRules.is_lopsided((1.0 - LOPSIDED_SHARE) * DAMAGE_TOTAL, LOPSIDED_SHARE * DAMAGE_TOTAL))


func test_damage_mix_at_eighty_percent_or_no_damage_is_fine() -> void:
	assert_false(BalanceRules.is_lopsided(EDGE_SHARE * DAMAGE_TOTAL, (1.0 - EDGE_SHARE) * DAMAGE_TOTAL))
	assert_false(BalanceRules.is_lopsided(0.0, 0.0))
