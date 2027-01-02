extends Node3D
## One local match. Owns the sim, runs its ticks, and keeps one view per unit.

const MATCH_SEED: int = 20261229
const MUZZLE_HEIGHT_RATIO: float = 0.9

var _sim: Sim
var _views: Dictionary = {}
var _tick_budget: float = 0.0
var _hud: MatchHud
var _hero: Unit
var _rig: CameraRig
var _hero_model_scene: PackedScene


func _ready() -> void:
	_sim = Sim.new(MATCH_SEED)
	MapBuilder.populate(_sim)
	_hero = MapBuilder.add_hero(_sim, GameData.HUMAN_TEAM)
	_hero_model_scene = _load_hero_model()
	_build_world()
	Log.info("match", "started with %d units" % _sim.units.size())


func _process(delta: float) -> void:
	_run_ticks(delta)
	_sync_views()
	_hud.show_sim(_sim)
	_hud.show_respawn(_hero)
	_update_tower_rings()


func _load_hero_model() -> PackedScene:
	var scene: PackedScene = load(ViewStyle.HERO_MODEL_PATH) as PackedScene
	if scene == null:
		Log.error("match", "hero model failed to load: %s, using placeholder body" % ViewStyle.HERO_MODEL_PATH)
	return scene


func _run_ticks(delta: float) -> void:
	_tick_budget += delta * GameData.TICKS_PER_SECOND
	var ticks_due: int = mini(int(_tick_budget), GameData.MAX_TICKS_PER_FRAME)
	_tick_budget = 0.0 if ticks_due == GameData.MAX_TICKS_PER_FRAME else _tick_budget - ticks_due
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
	view.bind(unit, _hero_model_scene if unit == _hero else null)
	_views[unit] = view
	if unit.stats.kind == UnitStats.Kind.TOWER:
		view.attack_fired.connect(_on_tower_fired.bind(view))
	if unit == _hero:
		_rig.target = view
		_rig.snap_to_target()


func _on_tower_fired(target: Unit, tower_view: UnitView) -> void:
	var bullet: Projectile = Projectile.new()
	add_child(bullet)
	bullet.launch(tower_view.position + Vector3.UP * tower_view.body_height() * MUZZLE_HEIGHT_RATIO, target)


func _update_tower_rings() -> void:
	for unit in _views.keys():
		if unit.stats.kind != UnitStats.Kind.TOWER:
			continue
		var is_danger: bool = TowerWarning.is_targeting(unit, _hero)
		_views[unit].set_range_visible(TowerWarning.is_near(_hero, unit))
		_views[unit].set_range_color(ViewStyle.TOWER_RING_DANGER_COLOR if is_danger else ViewStyle.TOWER_RING_SAFE_COLOR)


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
	_add_pc_input()


func _add_joystick() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	var joystick: MoveStick = MoveStick.new()
	add_child(layer)
	layer.add_child(joystick)
	joystick.direction_changed.connect(_on_move_direction_changed)


func _on_move_direction_changed(direction: Vector2) -> void:
	var world_direction: Vector2 = CameraMath.screen_to_world_direction(direction, _rig.yaw_radians())
	_sim.submit(MoveCommand.new(_hero, world_direction))



func _add_pc_input() -> void:
	var pc_input: PcInput = PcInput.new()
	add_child(pc_input)
	pc_input.direction_changed.connect(_on_move_direction_changed)
	pc_input.attack_clicked.connect(_on_attack_clicked)
	pc_input.skill_pressed.connect(_on_skill_pressed)
	pc_input.range_held_changed.connect(_on_range_held_changed)


func _on_attack_clicked(screen_position: Vector2) -> void:
	var point: Variant = _rig.screen_to_ground(screen_position)
	if point == null:
		return
	var enemy: Unit = PickMath.pick_enemy(point, _sim.units, GameData.HUMAN_TEAM)
	if enemy != null:
		_sim.submit(AttackCommand.new(_hero, enemy))


func _on_range_held_changed(is_held: bool) -> void:
	var hero_view: UnitView = _views.get(_hero)
	if hero_view == null:
		Log.warn("match", "range key changed but the hero has no view yet")
		return
	hero_view.set_range_visible(is_held)


func _on_skill_pressed(slot: int) -> void:
	Log.info("input", "skill %d pressed, skills are not built yet" % slot)
