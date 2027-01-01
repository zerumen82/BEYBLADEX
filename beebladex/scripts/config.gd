class_name GameConfig
const SUDDEN_DEATH_MAX := 3
const SUDDEN_DEATH_SPIN_EPS := 0.02
const SUDDEN_DEATH_DELAY := 1.4
const GUARD_DURATION := 0.9
const GUARD_SPIN_COST := 0.08
const GUARD_DAMAGE_FACTOR := 0.5
const PERFECT_GUARD_WINDOW := 0.18
const PERFECT_GUARD_DAMAGE_FACTOR := 0.25
const PERFECT_GUARD_COUNTER_SPEED := 0.45
const LOW_SPIN_WARNING := 0.20
const BURST_WARNING := 0.75
const IMPACT_GRAZE_THRESHOLD := 6.0
const IMPACT_HEAVY_THRESHOLD := 8.5
const IMPACT_NOTICE_DURATION := 0.55
const VISUAL_SPIN_MAX_HZ := 29.0
const STADIUM_TRIM_WIDTH := 0.045
const BATTLE_CAMERA_DISTANCE_FACTOR := 0.76
const RIVAL_PULL_ACCEL := 4.0
## R23: escala global del estadio (laterales y alturas) y por tanto del muro,
## del carril y de las zonas. Antes la peonza medía 0,26 m en una zona de
## 5,12 m (BEY/BATTLE = 0,051); con 0,84 y el colisionador a 0,21 el ratio
## queda en ~0,079, más cerca del Beyblade X real (~0,12).
const ARENA_SCALE := 0.84
