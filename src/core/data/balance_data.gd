class_name BalanceData
extends RefCounted
## Tunable numbers for the hero balancer. Starting values from `docs/gdd/09-hero-research.md`, tune with real matches.

const HALF: float = 0.5
## Win-rate shrinkage: a hero counts as K extra games at 50%, so a small sample cannot move it far.
const SHRINK_GAMES: float = 400.0
## How hard a win-rate error moves the stats, and the cap for one round.
const ETA: float = 0.5
const MAX_STEP: float = 0.05
## A light nerf moves this fraction of the cap.
const LIGHT_FACTOR: float = 0.5
## A level is high or low when it is further than this many sigmas from the centre.
const SIGMA_LIMIT: float = 0.3
## Above this shrunk win rate a hero is an emergency (Riot hotfix line).
const EMERGENCY_WIN_RATE: float = 0.56
## Stop when every hero is closer to 50% than this, and every role mean closer than the second number.
const STOP_WIN_GAP: float = 0.03
const STOP_ROLE_MEAN_GAP: float = 0.01
const MAX_ROUNDS: int = 20
## A team deals too much of one damage type above this share.
const DAMAGE_MIX_LIMIT: float = 0.8
