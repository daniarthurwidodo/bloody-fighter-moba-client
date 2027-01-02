extends GutTest

const EPSILON: float = 0.0001
const FACE_DIRECTION: Vector3 = Vector3(1.0, 0.0, 0.0)
const FACE_STEP_SECONDS: float = 10.0
const HERO_SPEED: float = 9.0
const STEP_WAIT_SECONDS: float = 1.0
const ATTACK_SECONDS: float = 0.75
const LONG_COOLDOWN_SECONDS: float = 5.0
const FAST_FACTOR: float = 2.0


func test_model_starts_idle() -> void:
	var model: HeroModel = _make_model()
	assert_eq(model.current_clip(), HeroModel.IDLE_CLIP)


func test_model_plays_jog_while_moving() -> void:
	var model: HeroModel = _make_model()
	model.set_moving(true)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func test_model_returns_to_idle_after_it_finishes_the_step() -> void:
	var model: HeroModel = _make_model()
	model.set_moving(true)
	model.set_moving(false)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP, "a stop must not cut the step")
	await wait_seconds(STEP_WAIT_SECONDS)
	assert_eq(model.current_clip(), HeroModel.IDLE_CLIP)


func test_step_in_progress_is_not_restarted_by_a_new_move() -> void:
	var model: HeroModel = _make_model()
	model.set_moving(true)
	model.set_moving(false)
	model.set_moving(true)
	await wait_seconds(STEP_WAIT_SECONDS)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func test_asset_has_both_clips_and_they_loop() -> void:
	var player: AnimationPlayer = _make_model().animation_player()
	for clip in [HeroModel.IDLE_CLIP, HeroModel.JOG_CLIP]:
		assert_true(player.has_animation(clip), "missing clip %s" % clip)
		assert_eq(player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR)


func test_model_turns_to_face_move_direction() -> void:
	var model: HeroModel = _make_model()
	model.face(FACE_DIRECTION, FACE_STEP_SECONDS)
	var facing: Vector3 = model.global_transform.basis * HeroModel.MODEL_FORWARD
	assert_almost_eq(facing.x, FACE_DIRECTION.x, EPSILON)
	assert_almost_eq(facing.z, FACE_DIRECTION.z, EPSILON)


func test_model_keeps_facing_when_direction_is_zero() -> void:
	var model: HeroModel = _make_model()
	var before: float = model.rotation.y
	model.face(Vector3.ZERO, FACE_STEP_SECONDS)
	assert_almost_eq(model.rotation.y, before, EPSILON)


func test_clips_blend_instead_of_cutting() -> void:
	var player: AnimationPlayer = _make_model().animation_player()
	assert_almost_eq(player.playback_default_blend_time, HeroModel.BLEND_SECONDS, EPSILON)
	assert_gt(HeroModel.BLEND_SECONDS, 0.0)


func test_jog_speed_scale_matches_move_speed() -> void:
	var model: HeroModel = _make_model()
	model.set_move_speed(HERO_SPEED)
	model.set_moving(true)
	var expected: float = HERO_SPEED / (HeroModel.JOG_STRIDE_SPEED * HeroModel.MODEL_SCALE)
	assert_almost_eq(model.animation_player().speed_scale, expected, EPSILON)


func test_idle_plays_at_normal_speed() -> void:
	var model: HeroModel = _make_model()
	model.set_move_speed(HERO_SPEED)
	model.set_moving(true)
	model.set_moving(false)
	await wait_seconds(STEP_WAIT_SECONDS)
	assert_almost_eq(model.animation_player().speed_scale, 1.0, EPSILON)


func test_jog_clip_stays_in_place() -> void:
	var clip: Animation = _make_model().animation_player().get_animation(HeroModel.JOG_CLIP)
	var has_pelvis_track: bool = false
	for track in clip.get_track_count():
		if clip.track_get_type(track) != Animation.TYPE_POSITION_3D:
			continue
		var bone_path: String = str(clip.track_get_path(track))
		has_pelvis_track = has_pelvis_track or bone_path.ends_with(":pelvis")
		# Godot drops constant tracks on import, so an in-place root has no track at all.
		assert_false(bone_path.ends_with(":root"), "root moves during the loop")
	assert_true(has_pelvis_track, "no pelvis position track found, the check cannot see the clip")


func test_attack_plays_the_punch_clip() -> void:
	var model: HeroModel = _make_model()
	model.play_attack(ATTACK_SECONDS)
	assert_eq(model.current_clip(), HeroModel.ATTACK_CLIP)


func test_punch_clip_exists_and_plays_once() -> void:
	var clip: Animation = _make_model().animation_player().get_animation(HeroModel.ATTACK_CLIP)
	assert_eq(clip.loop_mode, Animation.LOOP_NONE)


func test_punch_speeds_up_to_fit_a_short_cooldown() -> void:
	var model: HeroModel = _make_model()
	var clip_length: float = model.animation_player().get_animation(HeroModel.ATTACK_CLIP).length
	model.play_attack(clip_length / FAST_FACTOR)
	assert_almost_eq(model.animation_player().speed_scale, FAST_FACTOR, EPSILON)


func test_punch_is_not_slowed_down_for_a_long_cooldown() -> void:
	var model: HeroModel = _make_model()
	model.play_attack(LONG_COOLDOWN_SECONDS)
	assert_almost_eq(model.animation_player().speed_scale, 1.0, EPSILON)


func test_model_returns_to_idle_after_the_punch() -> void:
	var model: HeroModel = _make_model()
	model.play_attack(ATTACK_SECONDS)
	model.set_moving(false)
	assert_eq(model.current_clip(), HeroModel.ATTACK_CLIP, "standing still must not cut the punch")
	await wait_seconds(STEP_WAIT_SECONDS * 2.0)
	assert_eq(model.current_clip(), HeroModel.IDLE_CLIP)


func test_moving_cancels_the_punch() -> void:
	var model: HeroModel = _make_model()
	model.play_attack(ATTACK_SECONDS)
	model.set_moving(true)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func test_running_hero_keeps_jogging_when_an_attack_lands() -> void:
	var model: HeroModel = _make_model()
	model.set_moving(true)
	model.play_attack(ATTACK_SECONDS)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func test_stopping_finishes_the_step_faster_than_jogging() -> void:
	var model: HeroModel = _make_model()
	model.set_move_speed(HERO_SPEED)
	model.set_moving(true)
	var jog_scale: float = model.animation_player().speed_scale
	model.set_moving(false)
	assert_almost_eq(model.animation_player().speed_scale, jog_scale * HeroModel.STOP_SPEED_MULTIPLIER, EPSILON)


func test_death_plays_the_death_clip_once() -> void:
	var model: HeroModel = _make_model()
	model.play_death()
	assert_eq(model.current_clip(), HeroModel.DEATH_CLIP)
	assert_eq(model.animation_player().get_animation(HeroModel.DEATH_CLIP).loop_mode, Animation.LOOP_NONE)


func test_dead_model_holds_the_death_pose() -> void:
	var model: HeroModel = _make_model()
	model.play_death()
	await wait_seconds(model.death_seconds() + STEP_WAIT_SECONDS)
	assert_eq(model.animation_player().assigned_animation, HeroModel.DEATH_CLIP)


func test_dead_model_ignores_move_and_attack() -> void:
	var model: HeroModel = _make_model()
	model.play_death()
	model.set_moving(true)
	model.play_attack(ATTACK_SECONDS)
	assert_eq(model.current_clip(), HeroModel.DEATH_CLIP)


func test_revived_model_is_idle_and_can_move_again() -> void:
	var model: HeroModel = _make_model()
	model.play_death()
	model.revive()
	assert_eq(model.current_clip(), HeroModel.IDLE_CLIP)
	model.set_moving(true)
	assert_eq(model.current_clip(), HeroModel.JOG_CLIP)


func test_death_clip_has_a_length() -> void:
	assert_gt(_make_model().death_seconds(), 0.0)


func _make_model() -> HeroModel:
	var model: HeroModel = HeroModel.new()
	add_child_autofree(model)
	model.bind(load(ViewStyle.HERO_MODEL_PATH) as PackedScene)
	return model
