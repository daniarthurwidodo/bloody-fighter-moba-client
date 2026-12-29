extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const EPSILON: float = 0.0001
const DAMAGE: int = 25
const POSITION: Vector2 = Vector2(7.0, -3.0)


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
