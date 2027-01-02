extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const EPSILON: float = 0.0001
const DAMAGE: int = 25
const POSITION: Vector2 = Vector2(7.0, -3.0)
const FAR_POSITION: Vector2 = Vector2(20.0, 20.0)
const HALF_OF: float = 0.5
const STEP_WAIT_SECONDS: float = 1.0


func test_blue_and_red_units_use_different_shapes() -> void:
	var blue: UnitView = _view_for(Team.Id.BLUE, UnitStats.Kind.MINION)
	var red: UnitView = _view_for(Team.Id.RED, UnitStats.Kind.MINION)
	var blue_mesh: Mesh = (blue.get_node("Body") as MeshInstance3D).mesh
	var red_mesh: Mesh = (red.get_node("Body") as MeshInstance3D).mesh
	assert_ne(blue_mesh.get_class(), red_mesh.get_class())


func test_blue_and_red_units_use_different_colors() -> void:
	var blue: UnitView = _view_for(Team.Id.BLUE, UnitStats.Kind.MINION)
	var red: UnitView = _view_for(Team.Id.RED, UnitStats.Kind.MINION)
	assert_ne(_body_color(blue), _body_color(red))


func test_view_stands_at_unit_position_on_ground_plane() -> void:
	var unit: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, POSITION)
	var view: UnitView = _bind(unit)
	assert_almost_eq(view.position.x, POSITION.x, EPSILON)
	assert_almost_eq(view.position.z, POSITION.y, EPSILON)


func test_health_bar_shows_full_at_start() -> void:
	var view: UnitView = _view_for(Team.Id.BLUE, UnitStats.Kind.MINION)
	assert_almost_eq(_bar_fill(view).scale.x, 1.0, EPSILON)


func test_health_bar_shows_new_ratio_after_damage() -> void:
	var unit: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, Vector2.ZERO)
	var view: UnitView = _bind(unit)
	unit.take_damage(DAMAGE)
	view.refresh_health_bar()
	var expected: float = float(Factory.DEFAULT_HP - DAMAGE) / Factory.DEFAULT_HP
	assert_almost_eq(_bar_fill(view).scale.x, expected, EPSILON)


func test_structures_are_bigger_than_minions() -> void:
	var minion: UnitView = _view_for(Team.Id.BLUE, UnitStats.Kind.MINION)
	var base: UnitView = _view_for(Team.Id.BLUE, UnitStats.Kind.BASE)
	assert_gt(base.body_height(), minion.body_height())


func test_hero_with_model_scene_shows_the_model_and_no_placeholder_body() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	assert_not_null(view.get_node_or_null("Model"))
	assert_null(view.get_node_or_null("Body"))


func test_model_jogs_while_unit_is_away_from_its_target_and_idles_when_it_arrives() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	var model: HeroModel = view.get_node("Model") as HeroModel
	unit.position = FAR_POSITION
	view.refresh_animation()
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)
	view.position = Vector3(FAR_POSITION.x, 0.0, FAR_POSITION.y)
	view.refresh_animation(UnitView.STOP_DELAY_SECONDS)
	await wait_seconds(STEP_WAIT_SECONDS)
	assert_eq(model.current_clip(), HeroModel.IDLE_CLIP)


func test_model_punches_when_the_unit_attacks() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(1.0, 0.0))
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	view.refresh_animation()
	unit.attack(enemy)
	unit.cooldown_ticks_left = unit.stats.attack_cooldown_ticks
	view.refresh_animation()
	assert_eq((view.get_node("Model") as HeroModel).current_clip(), HeroModel.ATTACK_CLIP)


func test_model_does_not_punch_while_the_cooldown_only_counts_down() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	unit.cooldown_ticks_left = unit.stats.attack_cooldown_ticks
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	view.refresh_animation()
	unit.cooldown_ticks_left -= 1
	view.refresh_animation()
	assert_eq((view.get_node("Model") as HeroModel).current_clip(), HeroModel.IDLE_CLIP)


func test_model_is_idle_before_the_unit_ever_moves() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	view.refresh_animation()
	assert_eq((view.get_node("Model") as HeroModel).current_clip(), HeroModel.IDLE_CLIP)


func test_model_keeps_jogging_through_a_brief_stop_when_direction_reverses() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit, load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	var model: HeroModel = view.get_node("Model") as HeroModel
	unit.position = FAR_POSITION
	view.refresh_animation()
	view.position = Vector3(FAR_POSITION.x, 0.0, FAR_POSITION.y)
	view.refresh_animation(UnitView.STOP_DELAY_SECONDS * HALF_OF)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func _view_for(team: Team.Id, kind: UnitStats.Kind) -> UnitView:
	return _bind(Factory.make(team, kind, Vector2.ZERO))


func _bind(unit: Unit) -> UnitView:
	var view: UnitView = UnitView.new()
	add_child_autofree(view)
	view.bind(unit)
	return view


func _bar_fill(view: UnitView) -> Node3D:
	return view.get_node("HealthBarFill") as Node3D


func _body_color(view: UnitView) -> Color:
	var body: MeshInstance3D = view.get_node("Body") as MeshInstance3D
	return (body.material_override as StandardMaterial3D).albedo_color


func test_every_unit_kind_has_a_body_size() -> void:
	for kind in UnitStats.Kind.values():
		assert_true(ViewStyle.BODY_SIZES.has(kind), "missing size for kind %d" % kind)


func test_dead_unit_view_is_hidden_and_shown_again_after_respawn() -> void:
	var unit: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var view: UnitView = _bind(unit)
	unit.take_damage(unit.hp)
	view.refresh_visibility()
	assert_false(view.visible)
	unit.respawn()
	view.refresh_visibility()
	assert_true(view.visible)
