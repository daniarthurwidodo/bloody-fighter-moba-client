class_name Sim
extends RefCounted
## Fixed-step match simulation. One `tick()` is one step. No real time, no nodes.

enum MatchState { RUNNING, ENDED }

const LOG_TAG: String = "sim"

var tick_count: int = 0
var state: MatchState = MatchState.RUNNING
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int) -> void:
	_rng.seed = seed_value


func tick() -> void:
	if state == MatchState.ENDED:
		return
	tick_count += 1


func end_match() -> void:
	if state == MatchState.ENDED:
		return
	state = MatchState.ENDED
	Log.info(LOG_TAG, "match ended at tick %d" % tick_count)


func snapshot() -> Dictionary:
	return {
		"tick_count": tick_count,
		"state": state,
		"rng_state": _rng.state,
	}
