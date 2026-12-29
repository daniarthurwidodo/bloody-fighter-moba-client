class_name SimPipeline
extends RefCounted
## The tick order: bots, commands, spawn, move, combat, heal, respawn, cleanup, win check.


static func default_systems() -> Array[SimSystem]:
	return [
		BotSystem.new(),
		CommandSystem.new(),
		SpawnSystem.new(),
		MovementSystem.new(),
		CombatSystem.new(),
		HealSystem.new(),
		RespawnSystem.new(),
		CleanupSystem.new(),
		WinSystem.new(),
	]
