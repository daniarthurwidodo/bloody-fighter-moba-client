class_name JoystickMath
extends RefCounted
## Pure math for the move stick. Screen y grows down, and so does world z, so a screen
## offset is already the world direction (the camera does not turn).

const DEAD_ZONE_RATIO: float = 0.15


## Strength is 0 to 1. A drag past `radius` counts as full strength.
static func direction_from_offset(offset: Vector2, radius: float) -> Vector2:
	if radius <= 0.0 or offset.length() < radius * DEAD_ZONE_RATIO:
		return Vector2.ZERO
	return (offset / radius).limit_length(1.0)


## Bottom-left of the safe area, `margin` away from the edges.
static func center_in_safe_area(safe_area: Rect2, radius: float, margin: float) -> Vector2:
	return Vector2(safe_area.position.x + margin + radius, safe_area.end.y - margin - radius)
