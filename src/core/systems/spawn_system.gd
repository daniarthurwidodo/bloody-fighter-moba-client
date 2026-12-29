class_name SpawnSystem
extends SimSystem
## Spawns a minion wave for each team on the wave ticks.


func run(sim: Sim) -> void:
	if not sim.is_map_loaded or not _is_wave_tick(sim.tick_count):
		return
	for team in MapBuilder.TEAMS:
		_spawn_wave(sim, team)


func _is_wave_tick(tick: int) -> bool:
	if tick < GameData.FIRST_WAVE_TICK:
		return false
	return (tick - GameData.FIRST_WAVE_TICK) % GameData.WAVE_INTERVAL_TICKS == 0


func _spawn_wave(sim: Sim, team: Team.Id) -> void:
	for i in GameData.WAVE_MELEE_COUNT:
		sim.add_unit(_make_minion(team, GameData.melee_minion_stats()))
	for i in GameData.WAVE_RANGED_COUNT:
		sim.add_unit(_make_minion(team, GameData.ranged_minion_stats()))


func _make_minion(team: Team.Id, stats: UnitStats) -> Unit:
	var minion: Unit = Unit.new(team, LaneData.base_position(team), stats)
	minion.path = LaneData.path_for(team)
	minion.path_index = 1
	return minion
