extends GutTest

const SEED: int = 1
const SETTLE_TICKS: int = 40
const MAX_RECOVERY_TICKS: int = 2000
const LOW_HP_DAMAGE: int = 640
const MID_LANE: Vector2 = Vector2(-30.0, 0.0)
const RESUME_RATIO: float = 0.7


func test_bot_hero_walks_toward_the_enemy_base() -> void:
	var sim: Sim = _map_sim()
	var bot: Unit = MapBuilder.add_hero(sim, Team.Id.BLUE, true)
	var start_x: float = bot.position.x
	for i in SETTLE_TICKS:
		sim.tick()
	assert_gt(bot.position.x, start_x)


func test_human_hero_stays_put_without_commands() -> void:
	var sim: Sim = _map_sim()
	var human: Unit = MapBuilder.add_hero(sim, Team.Id.BLUE)
	var start: Vector2 = human.position
	for i in SETTLE_TICKS:
		sim.tick()
	assert_eq(human.position, start)


func test_hurt_bot_retreats_heals_then_pushes_again() -> void:
	var sim: Sim = _map_sim()
	var bot: Unit = MapBuilder.add_hero(sim, Team.Id.BLUE, true)
	bot.position = MID_LANE
	bot.take_damage(LOW_HP_DAMAGE)
	var base_x: float = LaneData.base_position(Team.Id.BLUE).x
	var ticks: int = 0
	while bot.hp < bot.stats.max_hp * RESUME_RATIO and ticks < MAX_RECOVERY_TICKS:
		sim.tick()
		ticks += 1
	assert_lt(ticks, MAX_RECOVERY_TICKS, "bot healed")
	assert_lt(absf(bot.position.x - base_x), GameData.BASE_HEAL_RADIUS, "healed at its base")
	var x_after_heal: float = bot.position.x
	for i in SETTLE_TICKS:
		sim.tick()
	assert_gt(bot.position.x, x_after_heal, "pushes again")


func test_bots_do_not_get_stuck_two_teams() -> void:
	var sim: Sim = _map_sim()
	var blue: Unit = MapBuilder.add_hero(sim, Team.Id.BLUE, true)
	var red: Unit = MapBuilder.add_hero(sim, Team.Id.RED, true)
	for i in SETTLE_TICKS:
		sim.tick()
	assert_gt(blue.position.x, LaneData.base_position(Team.Id.BLUE).x)
	assert_lt(red.position.x, LaneData.base_position(Team.Id.RED).x)


func _map_sim() -> Sim:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	return sim
