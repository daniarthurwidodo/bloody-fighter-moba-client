class_name WinSystem
extends SimSystem
## The team whose base is gone loses. Runs after dead units are removed.


func run(sim: Sim) -> void:
	if not sim.is_map_loaded or sim.state == Sim.MatchState.ENDED:
		return
	for team in MapBuilder.TEAMS:
		if not _has_base(sim.units, team):
			sim.end_match(_other_team(team))
			return


func _has_base(units: Array[Unit], team: Team.Id) -> bool:
	for unit in units:
		if unit.team == team and unit.stats.kind == UnitStats.Kind.BASE:
			return true
	return false


func _other_team(team: Team.Id) -> Team.Id:
	return Team.Id.RED if team == Team.Id.BLUE else Team.Id.BLUE
