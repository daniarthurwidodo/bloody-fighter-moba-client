class_name MapBuilder
extends RefCounted
## Puts the bases and towers of the lane into a sim.

const TEAMS: Array[Team.Id] = [Team.Id.BLUE, Team.Id.RED]
const TOWER_RANKS: Array[int] = [0, 1]


static func populate(sim: Sim) -> void:
	for team in TEAMS:
		sim.add_unit(Unit.new(team, LaneData.base_position(team), GameData.base_stats()))
		for rank in TOWER_RANKS:
			var position: Vector2 = LaneData.tower_position(team, rank)
			sim.add_unit(Unit.new(team, position, GameData.tower_stats(rank)))
	sim.is_map_loaded = true


static func add_hero(sim: Sim, team: Team.Id, is_bot: bool = false) -> Unit:
	var hero: Unit = Unit.new(team, LaneData.base_position(team), GameData.hero_stats())
	hero.is_bot = is_bot
	sim.add_unit(hero)
	return hero
