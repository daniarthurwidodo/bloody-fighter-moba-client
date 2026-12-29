class_name CameraMath
extends RefCounted
## Pure math for camera follow. Frame-rate independent: two half frames equal one full frame.

const MIN_SENSITIVITY: float = 0.25
const MAX_SENSITIVITY: float = 2.0


## Share of the remaining gap to cover this frame, 0 up to just below 1.
static func follow_weight(delta: float, smoothing: float, sensitivity: float) -> float:
	if delta <= 0.0:
		return 0.0
	return 1.0 - exp(-smoothing * clamp_sensitivity(sensitivity) * delta)


static func clamp_sensitivity(value: float) -> float:
	return clampf(value, MIN_SENSITIVITY, MAX_SENSITIVITY)


## Turns a stick or key direction (screen up is -y) into a world direction on the ground (x, z)
## for a camera turned by `yaw_radians` around the up axis. Strength is kept.
static func screen_to_world_direction(screen_direction: Vector2, yaw_radians: float) -> Vector2:
	return screen_direction.rotated(-yaw_radians)
