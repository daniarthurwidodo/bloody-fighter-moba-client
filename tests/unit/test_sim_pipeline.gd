extends GutTest

const SEED: int = 1

var _calls: Array = []


class RecordingSystem:
	extends SimSystem
	var label: String
	var calls: Array

	func _init(system_label: String, shared_calls: Array) -> void:
		label = system_label
		calls = shared_calls

	func run(_sim: Sim) -> void:
		calls.append(label)


func before_each() -> void:
	_calls = []


func test_sim_runs_injected_systems_in_order_every_tick() -> void:
	var systems: Array[SimSystem] = [RecordingSystem.new("a", _calls), RecordingSystem.new("b", _calls)]
	var sim: Sim = Sim.new(SEED, systems)
	sim.tick()
	sim.tick()
	assert_eq(_calls, ["a", "b", "a", "b"])


func test_sim_does_not_run_systems_after_match_ended() -> void:
	var systems: Array[SimSystem] = [RecordingSystem.new("a", _calls)]
	var sim: Sim = Sim.new(SEED, systems)
	sim.end_match()
	sim.tick()
	assert_eq(_calls, [])


func test_default_pipeline_has_all_systems_in_tick_order() -> void:
	var names: Array = SimPipeline.default_systems().map(func(system: SimSystem) -> String: return system.get_script().get_global_name())
	assert_eq(names, ["BotSystem", "CommandSystem", "SpawnSystem", "MovementSystem", "CombatSystem", "HealSystem", "RespawnSystem", "CleanupSystem", "WinSystem"])
