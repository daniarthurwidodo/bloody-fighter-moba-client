extends GutTest
## Guard for the 60 FPS target. The sim must leave room for rendering in a 60 FPS frame.

const SEED: int = 1
const HEROES_PER_TEAM: int = 5
const TICKS_TO_MEASURE: int = 1500
const FRAME_BUDGET_USEC: float = 1000000.0 / 60.0
const SIM_SHARE_OF_FRAME: float = 0.6


func test_average_tick_cost_fits_the_60_fps_budget() -> void:
	var sim: Sim = Sim.new(SEED)
	MapBuilder.populate(sim)
	for i in HEROES_PER_TEAM:
		MapBuilder.add_hero(sim, Team.Id.BLUE)
		MapBuilder.add_hero(sim, Team.Id.RED)
	var started: int = Time.get_ticks_usec()
	for i in TICKS_TO_MEASURE:
		sim.tick()
	var average_usec: float = float(Time.get_ticks_usec() - started) / TICKS_TO_MEASURE
	# Worst case the match catches up with MAX_TICKS_PER_FRAME ticks in one frame.
	var allowed_usec: float = FRAME_BUDGET_USEC * SIM_SHARE_OF_FRAME / GameData.MAX_TICKS_PER_FRAME
	assert_lt(average_usec, allowed_usec, "average tick %d usec, allowed %d usec" % [average_usec, allowed_usec])
