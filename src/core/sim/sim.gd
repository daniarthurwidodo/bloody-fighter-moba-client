class_name Sim
extends RefCounted
## Fixed-step match simulation. One `tick()` is one step. No real time, no nodes.

enum MatchState { RUNNING, ENDED }

const LOG_TAG: String = "sim"

var tick_count: int = 0
var state: MatchState = MatchState.RUNNING
var units: Array[Unit] = []
var is_map_loaded: bool = false
var winner: Team.Id = Team.Id.NONE
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _systems: Array[SimSystem]


func _init(seed_value: int, systems: Array[SimSystem] = SimPipeline.default_systems()) -> void:
	_rng.seed = seed_value
	_systems = systems


func tick() -> void:
	if state == MatchState.ENDED:
		return
	tick_count += 1
	for system in _systems:
		system.run(self)


func add_unit(unit: Unit) -> void:
	units.append(unit)


func end_match(winning_team: Team.Id = Team.Id.NONE) -> void:
	if state == MatchState.ENDED:
		return
	state = MatchState.ENDED
	winner = winning_team
	Log.info(LOG_TAG, "match ended at tick %d, winner %s" % [tick_count, Team.Id.keys()[winning_team]])


func snapshot() -> Dictionary:
	return {
		"tick_count": tick_count,
		"state": state,
		"winner": winner,
		"unit_hps": units.map(func(unit: Unit) -> int: return unit.hp),
		"rng_state": _rng.state,
	}

