class_name HeroSpecRequest
extends RefCounted
## What to build. Role and lane are required. The rest has defaults.

var role: HeroSpec.Role
var lane: HeroSpec.Lane
var specialties: Array[HeroSpec.Specialty] = []
var damage_type: HeroSpec.DamageType
var rng_seed: int = 0


func _init(p_role: HeroSpec.Role, p_lane: HeroSpec.Lane) -> void:
	role = p_role
	lane = p_lane
	damage_type = HeroSpecData.DEFAULT_DAMAGE_TYPE[p_role]
