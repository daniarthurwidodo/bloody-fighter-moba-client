class_name UnitStats
extends RefCounted
## Fixed numbers for one kind of unit. Real values live in `src/core/data/`.

## Order is the target priority: lower kinds are hit first.
enum Kind { MINION, TOWER, BASE, HERO }

var kind: Kind = Kind.MINION
## Towers only: 0 is the outer tower, higher is further inside. Lower ranks protect higher ones.
var tower_rank: int = 0
var max_hp: int = 0
var attack_damage: int = 0
var attack_range: float = 0.0
var attack_cooldown_ticks: int = 0
var move_speed: float = 0.0
## Heroes only: ticks a dead hero waits before it comes back. 0 means the unit does not respawn.
var respawn_ticks: int = 0
## HP gained each tick while standing at the own base. 0 means no base healing.
var base_heal_per_tick: int = 0
