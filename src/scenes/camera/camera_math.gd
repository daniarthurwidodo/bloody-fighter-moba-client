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
