class_name HeroModel
extends Node3D
## Draws a rigged hero model. Plays the jog clip while moving and the idle clip when still.

const IDLE_CLIP: StringName = &"Idle"
const JOG_CLIP: StringName = &"Jog_Fwd"
const ATTACK_CLIP: StringName = &"Punch_Cross"
const DEATH_CLIP: StringName = &"Death01"
const MODEL_FORWARD: Vector3 = Vector3(0.0, 0.0, 1.0)
const MODEL_SCALE: float = 1.3
const TURN_SPEED: float = 10.0
const BLEND_SECONDS: float = 0.15
## Ground speed of one jog cycle in model units per second. Measured from the root motion of the UAL `Jog_Fwd` clip.
const JOG_STRIDE_SPEED: float = 5.4
const MIN_FACE_LENGTH: float = 0.001
## A stop plays the rest of the current step this many times faster, so the hero does not keep jogging on the spot.
const STOP_SPEED_MULTIPLIER: float = 2.0
## The jog loop is two mirrored steps. The pose at half the loop is the pose at the start with the legs swapped.
const STEPS_PER_JOG_LOOP: int = 2

var _player: AnimationPlayer
var _jog_speed_scale: float = 1.0
var _is_stopping: bool = false
var _is_attacking: bool = false
var _is_dead: bool = false
var _stopping_step: int = 0


func bind(scene: PackedScene) -> void:
	var instance: Node3D = scene.instantiate() as Node3D
	if instance == null:
		Log.error("hero_model", "scene root is not a Node3D")
		return
	instance.scale = Vector3.ONE * MODEL_SCALE
	add_child(instance)
	_player = _find_player(instance)
	if _player == null:
		Log.error("hero_model", "no AnimationPlayer in model scene")
		return
	_player.playback_default_blend_time = BLEND_SECONDS
	_player.animation_finished.connect(_on_animation_finished)
	set_moving(false)


func set_move_speed(speed: float) -> void:
	_jog_speed_scale = speed / (JOG_STRIDE_SPEED * MODEL_SCALE)


func set_moving(is_moving: bool) -> void:
	if _player == null or _is_dead:
		return
	if _is_attacking and not is_moving:
		return
	_is_attacking = false
	if not is_moving and _player.current_animation == JOG_CLIP:
		_request_stop()
		return
	_is_stopping = false
	_play(JOG_CLIP if is_moving else IDLE_CLIP)


## Plays one punch. `max_seconds` is the time to the next attack, so the punch never outlasts it.
func play_attack(max_seconds: float) -> void:
	if _player == null or _is_dead or not _player.has_animation(ATTACK_CLIP):
		return
	var is_jogging: bool = _player.current_animation == JOG_CLIP and not _is_stopping
	if is_jogging:
		return
	_is_stopping = false
	_is_attacking = true
	_player.speed_scale = maxf(1.0, _player.get_animation(ATTACK_CLIP).length / max_seconds)
	_player.stop()
	_player.play(ATTACK_CLIP)


func _process(_delta: float) -> void:
	if _is_stopping and _current_step() != _stopping_step:
		_is_stopping = false
		_play(IDLE_CLIP)


## Plays the fall once and holds the last pose until `revive`.
func play_death() -> void:
	if _player == null or _is_dead or not _player.has_animation(DEATH_CLIP):
		return
	_is_dead = true
	_is_stopping = false
	_is_attacking = false
	_player.speed_scale = 1.0
	_player.play(DEATH_CLIP)


func revive() -> void:
	if _player == null or not _is_dead:
		return
	_is_dead = false
	_play(IDLE_CLIP)


func death_seconds() -> float:
	if _player == null or not _player.has_animation(DEATH_CLIP):
		return 0.0
	return _player.get_animation(DEATH_CLIP).length


func face(direction: Vector3, delta: float) -> void:
	if direction.length() < MIN_FACE_LENGTH:
		return
	var target_yaw: float = atan2(direction.x, direction.z) - atan2(MODEL_FORWARD.x, MODEL_FORWARD.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-TURN_SPEED * delta))


func current_clip() -> StringName:
	return StringName(_player.current_animation) if _player != null else &""


func animation_player() -> AnimationPlayer:
	return _player


func _play(clip: StringName) -> void:
	if not _player.has_animation(clip):
		Log.error("hero_model", "missing clip %s" % clip)
		return
	_player.speed_scale = _jog_speed_scale if clip == JOG_CLIP else 1.0
	if _player.current_animation != clip:
		_player.play(clip)


func _request_stop() -> void:
	if _is_stopping:
		return
	_is_stopping = true
	_stopping_step = _current_step()
	_player.speed_scale *= STOP_SPEED_MULTIPLIER


func _on_animation_finished(clip: StringName) -> void:
	if clip != ATTACK_CLIP:
		return
	_is_attacking = false
	_play(IDLE_CLIP)


func _current_step() -> int:
	var loop_length: float = _player.current_animation_length
	return int(_player.current_animation_position / loop_length * STEPS_PER_JOG_LOOP)


func _find_player(root: Node) -> AnimationPlayer:
	var found: Array[Node] = root.find_children("*", "AnimationPlayer", true, false)
	return found[0] as AnimationPlayer if not found.is_empty() else null
