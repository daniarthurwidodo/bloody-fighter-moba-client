extends Node3D
## One local match. Owns the sim, runs its ticks, and keeps one view per unit.

const MATCH_SEED: int = 20261229
const MAX_TICKS_PER_FRAME: int = 5

var _sim: Sim
var _views: Dictionary = {}
var _tick_budget: float = 0.0
var _hud: MatchHud
var _hero: Unit
var _rig: CameraRig


func _ready() -> void:
	_sim = Sim.new(MATCH_SEED)
	MapBuilder.populate(_sim)
	_hero = MapBuilder.add_hero(_sim, GameData.HUMAN_TEAM)
	_build_world()
	Log.info("match", "started with %d units" % _sim.units.size())


func _process(delta: float) -> void:
	_run_ticks(delta)
	_sync_views()
	_hud.show_sim(_sim)
	_follow_hero(delta)


func _run_ticks(delta: float) -> void:
	_tick_budget += delta * GameData.TICKS_PER_SECOND
	var ticks_due: int = mini(int(_tick_budget), MAX_TICKS_PER_FRAME)
	_tick_budget = 0.0 if ticks_due == MAX_TICKS_PER_FRAME else _tick_budget - ticks_due
	for i in ticks_due:
		_sim.tick()


func _sync_views() -> void:
	for unit in _sim.units:
		if not _views.has(unit):
			_add_view(unit)
	for unit in _views.keys():
		if not _sim.units.has(unit):
			_views[unit].queue_free()
			_views.erase(unit)


func _add_view(unit: Unit) -> void:
	var view: UnitView = UnitView.new()
	add_child(view)
	view.bind(unit)
	_views[unit] = view


func _build_world() -> void:
	var first_x: float = LaneData.WAYPOINTS[0].x
	var last_x: float = LaneData.WAYPOINTS[LaneData.WAYPOINTS.size() - 1].x
	WorldBuilder.build(self, first_x, last_x)
	_rig = CameraRig.new()
	add_child(_rig)
	_rig.set_follow_range(first_x, last_x)
	_hud = MatchHud.new()
	add_child(_hud)
	_add_joystick()


func _add_joystick() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	var joystick: MoveStick = MoveStick.new()
	add_child(layer)
	layer.add_child(joystick)
	joystick.direction_changed.connect(_on_move_direction_changed)


func _on_move_direction_changed(direction: Vector2) -> void:
	_sim.submit(MoveCommand.new(_hero, direction))


func _follow_hero(delta: float) -> void:
	if _views.has(_hero):
		_rig.follow(_views[_hero].position, delta)
