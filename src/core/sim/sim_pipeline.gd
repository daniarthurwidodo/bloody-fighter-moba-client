class_name SimPipeline
extends RefCounted
## The tick order: spawn, move, combat, respawn, cleanup, win check.


static func default_systems() -> Array[SimSystem]:
	return [
		SpawnSystem.new(),
		MovementSystem.new(),
		CombatSystem.new(),
		RespawnSystem.new(),
		CleanupSystem.new(),
		WinSystem.new(),
	]
