class_name BalanceRules
extends RefCounted
## Decides which heroes are too strong or too weak, and how far to move them. Pure functions.

enum Verdict { KEEP, WATCH, BUFF, NERF, NERF_LIGHT, EMERGENCY }
enum Level { LOW, MID, HIGH }
## Order of the three measures used to classify a hero.
enum Measure { WIN, PICK, BAN }


static func shrunk_win_rate(wins: int, games: int) -> float:
	var prior_wins: float = BalanceData.HALF * BalanceData.SHRINK_GAMES
	return (wins + prior_wins) / (games + BalanceData.SHRINK_GAMES)


static func step_from_error(error: float) -> float:
	return clampf(-BalanceData.ETA * error, -BalanceData.MAX_STEP, BalanceData.MAX_STEP)


## Stat change for a verdict: below 0 weakens the hero, above 0 strengthens it.
static func step_for(verdict: Verdict, error: float) -> float:
	match verdict:
		Verdict.NERF, Verdict.BUFF:
			return step_from_error(error)
		Verdict.EMERGENCY:
			return -BalanceData.MAX_STEP
		Verdict.NERF_LIGHT:
			return -BalanceData.MAX_STEP * BalanceData.LIGHT_FACTOR
	return 0.0


static func level(value: float, center: float, spread: float) -> Level:
	var limit: float = BalanceData.SIGMA_LIMIT * spread
	if value > center + limit:
		return Level.HIGH
	if value < center - limit:
		return Level.LOW
	return Level.MID


## True when one damage type is above the share limit of the team damage.
static func is_lopsided(physical_damage: float, magic_damage: float) -> bool:
	var total: float = physical_damage + magic_damage
	if total <= 0.0:
		return false
	return maxf(physical_damage, magic_damage) / total > BalanceData.DAMAGE_MIX_LIMIT


## One verdict per record, in the same order. Heroes are compared inside their own role.
static func verdicts(records: Array[BalanceRecord]) -> Array[Verdict]:
	var result: Array[Verdict] = []
	result.resize(records.size())
	for role: int in HeroSpec.Role.values():
		_fill_role(records, _indices_of_role(records, role), result)
	return result


static func mean(values: PackedFloat64Array) -> float:
	if values.is_empty():
		return 0.0
	var total: float = 0.0
	for value: float in values:
		total += value
	return total / values.size()


static func sigma(values: PackedFloat64Array) -> float:
	if values.is_empty():
		return 0.0
	var centre: float = mean(values)
	var squares: float = 0.0
	for value: float in values:
		squares += (value - centre) * (value - centre)
	return sqrt(squares / values.size())


static func _indices_of_role(records: Array[BalanceRecord], role: int) -> Array[int]:
	var indices: Array[int] = []
	for index: int in records.size():
		if records[index].spec.role == role:
			indices.append(index)
	return indices


## Win rate is centred on 50%, not on the role mean, so a whole role that wins too much is still caught.
## Pick and ban rate are centred on the role mean, because roles differ in how often they are picked.
static func _fill_role(records: Array[BalanceRecord], indices: Array[int], result: Array[Verdict]) -> void:
	var wins: PackedFloat64Array = PackedFloat64Array()
	var picks: PackedFloat64Array = PackedFloat64Array()
	var bans: PackedFloat64Array = PackedFloat64Array()
	for index: int in indices:
		wins.append(shrunk_win_rate(records[index].wins, records[index].games))
		picks.append(records[index].pick_rate())
		bans.append(records[index].ban_rate())
	for position: int in indices.size():
		var levels: Array[Level] = [
			level(wins[position], BalanceData.HALF, sigma(wins)),
			level(picks[position], mean(picks), sigma(picks)),
			level(bans[position], mean(bans), sigma(bans)),
		]
		var spec: HeroSpec = records[indices[position]].spec
		result[indices[position]] = _verdict(wins[position], levels, spec.power() < spec.budget)


static func _verdict(win_rate: float, levels: Array[Level], is_under_budget: bool) -> Verdict:
	if win_rate > BalanceData.EMERGENCY_WIN_RATE:
		return Verdict.EMERGENCY
	if levels[Measure.WIN] == Level.HIGH:
		return Verdict.NERF if levels[Measure.PICK] == Level.HIGH else Verdict.WATCH
	if levels[Measure.WIN] == Level.LOW:
		return Verdict.BUFF if levels[Measure.PICK] != Level.LOW or is_under_budget else Verdict.KEEP
	return Verdict.NERF_LIGHT if levels[Measure.BAN] == Level.HIGH else Verdict.KEEP
