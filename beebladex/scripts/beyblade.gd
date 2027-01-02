extends RigidBody3D
## Beyblade body on real Jolt rigid-body physics. The solver owns motion and
## blade-to-blade contacts (bounce, separation); this script models the top's
## game state on top of those real contacts: spin as an energy pool, tip
## friction against the bowl, burst meter and zone finishes.

const Rules = preload("res://scripts/rules.gd")

signal bursted(bey: Node)
signal knocked_out(bey: Node)
signal xtreme_dashed(bey: Node)
signal trick_performed(bey: Node, trick_name: String, trick_kind: String)
## Impacto real medido antes del solver (lo usa el audio de batalla).
signal hit_landed(bey: Node, impact_speed: float)
## R41: la peonza toca el cuenco tras el lanzamiento (golpe seco + polvo).
signal bey_landed(bey: Node)
## R44: choque contra el muro del estadio (plastico, no metal).
signal wall_hit(bey: Node, speed: float)
signal boosted(bey: Node)

@export_file("*.glb") var model_path: String = "res://assets/models/beyblade_x_-_sol_eclipse_d_5-70_tk.glb"
@export var model_scale: float = 1.0
## Algunos GLB vienen de pie (disco en el plano XY): se tumban al cargarlos.
@export var model_tilt_degrees: Vector3 = Vector3.ZERO
@export_group("Motion")
@export var launch_speed_per_power := 0.9
## Giro visible por debajo de 30 Hz: a 60 fps un valor mayor parece girar al
## revés por aliasing (34 Hz se ve como 26 Hz hacia atrás).
@export var visible_spin_hz := 28.0
## Ultimo giro visible aplicado (Hz). Solo lectura, para tests y diagnos.
var visible_hz := 0.0
var _fx_trail_mats: Array[StandardMaterial3D] = []
## R41
var _shadow_disc: MeshInstance3D = null
var _shadow_mat: StandardMaterial3D = null
var _blur_ring: MeshInstance3D = null
var _blur_mat: StandardMaterial3D = null
var _sparks: CPUParticles3D = null
var _dust: MeshInstance3D = null
var _dust_mat: StandardMaterial3D = null
var _dust_t: float = -1.0
var _last_wall_hit_time: float = -10.0
var _fx_trail_base: Array[float] = []
var _fx_trail_glow: Array[float] = []
## Suelo visible del giro: con el giro casi agotado la estela no se apaga del todo.
@export_range(0.0, 1.0) var spin_visual_floor := 0.30
## Precesion fisica de la punta (empuje tangencial). No cambiar para acelerar
## el giro visual: mueve el rumbo del trompo y rompe la logica de combate.
@export var precession_hz := 2.4
## Bamboleo solo visual, desacoplado de la fisica.
@export var visual_precession_hz := 1.6
@export_range(0, 30) var wobble_degrees := 15.0
## Tip friction: tangential acceleration the spinning tip applies on the bowl
## (m/s^2 at full spin). Bits with a grippier tip push harder.
@export var tip_friction_accel: float = 2.0
## Precession wobble of the tip push (degrees): the contact patch sweeps in
## and out instead of a pure tangent, giving the flower-pattern rosette and
## de-phasing equal tops so they meet again.
@export_range(0.0, 60.0, 1.0) var orbit_wobble_degrees: float = 38.0
## Terminal orbital speed the tip friction drives the bey toward (scaled by
## spin ratio). Friction stops pushing once the bey slides that fast, so the
## radial flower oscillation is not pumped away into a circular rim orbit.
@export var orbit_speed: float = 4.8
## Spin bled by the tip friction torque (rad/s^2).
@export var tip_spin_torque: float = 5.0
## Rolling/contact drag while the bey is on the bowl surface (1/s).
@export var rolling_drag: float = 0.35
## Spin exchanged per real blade contact (fraction of the spin difference).
@export var contact_spin_transfer: float = 0.06
@export var bey_contact_cooldown: float = 0.20
## Recoil of the metal blade (0 = absorbs/deflects, 1 = bounces hard). It sets
## the body's restitution and how much of its own strike it eats back.
@export_range(0.0, 1.0, 0.05) var recoil: float = 0.4
## Ratchet teeth: more teeth hold the blade together better (harder to burst).
@export var ratchet_teeth: int = 4
## Opposite-spin (left vs right) contact: share of the smaller spin drained
## per hit and share of that drained spin the faster top steals back.
@export var opposite_spin_drain: float = 0.25
@export var opposite_spin_steal: float = 0.40
@export_group("Xtreme Line")
## X-Dash: the bit's gear (pinion) meshes with the Xtreme Line rack. Dash
## speed is the pinion pitch speed; the spin reservoir pays ½ m v² for it.
@export var xtreme_dash_speed: float = 3.6
## Reference pinion tooth count (standard 12T Flat).
@export var xtreme_ref_teeth: float = 12.0
@export_range(0.0, 1.0, 0.05) var xtreme_min_spin: float = 0.30
@export var xtreme_min_tangential_speed: float = 1.5
@export var xtreme_cooldown: float = 1.2
## Share of the dash speed sent toward the centre after riding the rail.
@export_range(0.0, 1.0, 0.05) var xtreme_redirect: float = 0.45
@export var xtreme_max_dash_speed: float = 6.0
## Effective spin inertia: converts the dash kinetic energy into spin loss.
@export var spin_inertia: float = 4.5e-6
@export_group("")
@export var spin_speed: float = 900.0
@export var spin_decay: float = 6.0
## Arena pacing, applied after the blade's stamina modifier.
@export_range(0.1, 5.0, 0.1) var spin_wear_multiplier: float = 1.2
@export var air_drag: float = 0.005
@export var spin_direction: float = 1.0
@export var burst_resistance: float = 100.0
@export var burst_sensitivity: float = 10.0
@export var bey_mass: float = 0.045
@export var battle_radius: float = 2.56
@export var zone_settle_time: float = 1.2
@export var contact_damage_scale: float = 3.2
@export var launch_speed_mult: float = 1.0
## Launcher type spin multiplier (1.0 = standard launcher).
@export var launcher_spin_mult: float = 1.0
## Suerte (0..100) y factor aleatorio de la ronda (0.80..1.20). Afecta al
## crítico y a la probabilidad de ejecutar el truco del blade.
@export var luck_stat: float = 50.0
@export var luck_factor: float = 1.0
## Truco propio del blade: se dispara en choques reales (no en el primer toque).
@export var trick_name: String = ""
@export var trick_kind: String = "smash"
@export var trick_chance: float = 0.13
## Modificadores del estadio activo.
@export var stadium_grip: float = 1.0
@export var stadium_wear: float = 1.0
@export var stadium_dash: float = 1.0
@export var stadium_bounce: float = 1.0
@export var contact_damage_cooldown: float = 0.25
@export var bey_type: String = "EQUILIBRIO"
## Bit family in use ("FLAT", "TAPER", "NEEDLE", "GEAR").
@export var bit_type: String = "TAPER"
## Velocidad de orbita segun la punta: ataca mas lejos, defensa mas cerca.
@export var orbit_factor: float = 0.92
## Xtreme Line gear teeth of the bit in use (0 = no dash).
@export var gear_teeth: int = 0
@export var burst_pieces: bool = true
## Release height in world units (1 unit = 10 cm). The X rule allows 20 cm.
@export var launch_height: float = 2.0

## Piece colors per type, used by the burst effect.
const BURST_COLORS := {
	"ATAQUE": Color(1.0, 0.55, 0.22),
	"DEFENSA": Color(0.36, 0.62, 1.0),
	"RESISTENCIA": Color(0.40, 1.0, 0.52),
	"EQUILIBRIO": Color(1.0, 0.80, 0.22),
	"LEGADO": Color(0.70, 0.70, 0.74),
}

## Bit (tip) families: real Beyblade X bits decide how the top moves. A flat
## attack tip grips the bowl and rides the flower pattern; a needle/ball tip
## barely travels and keeps its spin; gear bits hunt the Xtreme Line.
const BIT_PROFILES := {
	"FLAT": {"friction": 3.4, "torque": 12.0, "drag": 0.05, "orbit": 1.10, "label": "Flat (ataque)"},
	"TAPER": {"friction": 2.4, "torque": 5.0, "drag": 0.06, "orbit": 0.92, "label": "Taper (equilibrio)"},
	"NEEDLE": {"friction": 1.3, "torque": 2.0, "drag": 0.10, "orbit": 0.72, "label": "Needle/Ball (defensa)"},
	"GEAR": {"friction": 3.0, "torque": 9.0, "drag": 0.05, "orbit": 1.02, "label": "Gear (Xtreme)"},
}
const BIT_CODES := {
	"I": "FLAT", "F": "FLAT", "LF": "FLAT", "R": "FLAT", "LR": "FLAT",
	"T": "TAPER", "TK": "TAPER",
	"B": "NEEDLE", "N": "NEEDLE", "HN": "NEEDLE",
	"GU": "GEAR", "A": "GEAR",
	"GF": "FLAT",
}
## Xtreme Line gear teeth per bit: bigger pinion = faster dash but a v² spin
## tax (16T Accel/Ignition, 12T Flat/Gear Unite, 10T Rush/Trans Kick).
## Taper and needle bits have no Xtreme gear.
const BIT_GEAR_TEETH := {
	"I": 16, "A": 16,
	"F": 12, "LF": 12, "GU": 12, "GF": 12,
	"R": 10, "LR": 10, "TK": 10,
}

## Neutral values used when a blade has no X stats (legacy models).
const BASE_SPIN_DECAY := 10.0
const BASE_BURST_RESISTANCE := 100.0
const BASE_CONTACT_DAMAGE := 3.2
const CONTACT_DAMAGE_GAIN := 0.08
const MAX_DAMAGE_HIT := 2.4
const MAX_DAMAGE_HIT_SLOW := 3.0
const CONTACT_DEADZONE := 0.5
## El primer toque de la ronda es un "toque": sin daño ni transferencia
## de giro salvo que el cierre sea realmente fuerte (X-Dash o lanzamiento
## muy potente). Así un choque normal no acaba la ronda.
const FIRST_HIT_STRONG_SPEED := 6.0
## Share of its own strike a blade eats back through recoil.
const RECOIL_SELF_SHARE := 0.30
## Base burst resistance by defense stat (0..100).
## R28: escala global de la resistencia a BURST. Medido con
## tests/diag_mix_sweep.gd sobre 24 blades x 13 pistas: con 1,00 la ronda
## acababa en SPIN el 88 % de las veces (BURST 8 %); con 0,85 baja a ~63 %
## (BURST 23 %, salidas 13 %).
const BURST_RESIST_SCALE := 0.85
const BURST_RESIST_LOW := 60.0
const BURST_RESIST_HIGH := 140.0

var launched: bool = false
var is_out: bool = false
var eliminated: bool = false
var out_of_play: bool = false
var is_burst: bool = false
var burst_meter: float = 0.0
var finish_type: String = "NONE"
var finish_time: float = 0.0
var zone_type: String = "NONE"
var zone_enter_time: float = 0.0
var contacted: bool = false
## Number of real blade-to-blade contacts in the current battle.
var contacts: int = 0
var battle_time: float = 0.0
var guard_until: float = -1.0
var last_spin_speed: float = 0.0
var last_spin_signed: float = 0.0
var desired_spin: float = 0.0
var launch_power: float = 2.0
## X-Dash bookkeeping: last boost time (battle seconds) and total boosts.
var xtreme_dashes: int = 0
var boost_uses: int = 0
var _xtreme_boost_time: float = -100.0
var _boost_flash_time: float = -100.0
var _stadium_node: Node = null
var _last_damage_time: float = -10.0
## Real bey-bey contact recorded in _integrate_forces and resolved here.
var _pending_hit: RigidBody3D = null
var _pending_impact: float = 0.0
var _pending_contact_time: float = 0.0
var _last_bey_contact_time: float = -10.0
## Closing speed between the two beys while they approach (updated each tick
## from pre-step velocities; the solver already separates them by the time
## the contact is reported).
var _approach_speed: float = 0.0
## Real launches drop the bey from up to 20 cm. The bey falls straight down
## and only starts running when it touches the stadium, like a real launcher.
var _drop_pending: bool = false
var _drop_velocity: Vector3 = Vector3.ZERO
var _low_spin_time: float = 0.0
var _topple_axis: Vector3 = Vector3.ZERO

## Trucos ejecutados en la ronda y RNG propio (no altera el azar de la física).
var tricks_done: int = 0
var _luck_rng := RandomNumberGenerator.new()
var _spin_phase := 0.0
var _wobble_phase := 0.0
var _precess_phase := 0.0
var _orbit_phase := 0.0
var _spawn_pos: Vector3 = Vector3.ZERO
var _fx_ring: Node3D = null
## R23: aura del color del jugador (shell translúcido + aro de suelo + luz),
## visual y sin colisión, para que la blade del jugador se reconozca a un vistazo.
var _aura: Node3D = null
var _aura_shell: MeshInstance3D = null
var _aura_ring: MeshInstance3D = null
var _aura_light: OmniLight3D = null
var _aura_color: Color = Color(0.20, 0.85, 1.0)
## R22: marcador de jugador (aro en el suelo + etiqueta P1/P2 flotante) para
## distinguir de un vistazo qué peonza es de cada uno en 2P.
var _player_marker: Node3D = null
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var collision_radius: float = (collider.shape as SphereShape3D).radius
# R23: el colisionador es una esfera apoyada en el suelo; si el radio crece, la
# esfera tiene que subir con el para que el origen siga en el punto de apoyo
# (con el desfase fijo de 0,16 el bey quedaba enterrado 5 cm y perdia la orbita).
@onready var _col_y_fix: float = _sync_collider_height()

func _sync_collider_height() -> float:
	if collider != null and absf(collider.position.y - collision_radius) > 0.0001:
		collider.position.y = collision_radius
	return collision_radius
@onready var _model_root: Node3D = $Model

func _ready() -> void:
	contact_monitor = true
	# Give each bey its own material instance so per-blade recoil is safe.
	if physics_material_override != null:
		physics_material_override = physics_material_override.duplicate()
	max_contacts_reported = 8
	mass = bey_mass
	continuous_cd = true
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3.UP * collision_radius * 0.8
	add_to_group("bey")
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	_luck_rng.seed = int(absf(float(hash(name)))) + 17
	if name.contains("P1"):
		collision_layer = 2
		collision_mask = 1 | 4
	else:
		collision_layer = 4
		collision_mask = 1 | 2
	_sync_arena()
	_build_spin_ring()
	_build_spin_blur()
	_build_contact_shadow()
	_build_sparks()
	_build_dust()
	_build_player_marker()
	_build_aura()
	load_model(model_path, model_scale)
	reset_to(position)

## Aro de chispas que gira con el trompo: da una pista clara de la velocidad
## de giro (los modelos son pequenos y la rotacion sola no se aprecia).
## R31: fuerza del efecto de giro (0..1). Modula estela y halo.
func _set_fx_strength(k: float) -> void:
	var kc := clampf(k, 0.0, 1.0)
	for i in _fx_trail_mats.size():
		var m: StandardMaterial3D = _fx_trail_mats[i]
		if m != null:
			m.albedo_color = Color(m.albedo_color.r, m.albedo_color.g, m.albedo_color.b, clampf(_fx_trail_base[i] * (0.16 + 0.95 * kc), 0.0, 1.0))
			m.emission_energy_multiplier = _fx_trail_glow[i] * (0.35 + 0.85 * kc)


func _build_spin_ring() -> void:
	if _fx_ring != null:
		return
	_fx_ring = Node3D.new()
	_fx_ring.name = "SpinRing"
	var col := Color(0.35, 0.95, 1.0, 0.55) if collision_layer == 2 else Color(1.0, 0.62, 0.25, 0.55)
	# Patron asimetrico: una estela principal y tres rezagos. Cuatro segmentos
	# identicos tenian simetria de orden 4 y a 18 Hz parecian girar mas despacio
	# (efecto estroboscopico a 60 fps). La cola unica si se lee rapido.
	# R29 (V3): cola mas opaca y ancha. Con las alfas antiguas la estela se
	# leia como un roce y no como un giro; ahora el arco barre casi media
	# vuelta y se distingue la direccion del trompo de un vistazo.
	# R32: estela discreta. La version R29/R31 barria media vuelta con 10
	# segmentos muy brillantes y tapaba la blade: no se veia el trompo.
	# Ahora son 6 segmentos cortos y suaves; la blade se lee siempre.
	var trail := [
		{"a": 0.0, "len": 0.62, "alpha": 0.50, "glow": 2.0},
		{"a": -0.30, "len": 0.40, "alpha": 0.30, "glow": 1.2},
		{"a": -0.64, "len": 0.26, "alpha": 0.18, "glow": 0.8},
		{"a": -0.98, "len": 0.17, "alpha": 0.11, "glow": 0.5},
		{"a": -1.32, "len": 0.11, "alpha": 0.07, "glow": 0.35},
		{"a": -1.66, "len": 0.07, "alpha": 0.04, "glow": 0.22},
	]
	var rad := collision_radius * 2.1
	for t in trail:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(col.r, col.g, col.b, float(t["alpha"]))
		mat.emission_enabled = true
		mat.emission = Color(col.r, col.g, col.b)
		mat.emission_energy_multiplier = float(t["glow"])
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var a := float(t["a"])
		var seg := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(rad * float(t["len"]), 0.006, rad * 0.12)
		seg.mesh = box
		seg.position = Vector3(cos(a) * rad, 0.012, sin(a) * rad)
		seg.rotation.y = -a + 0.35
		seg.material_override = mat
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fx_ring.add_child(seg)
		_fx_trail_mats.append(mat)
		_fx_trail_base.append(float(t["alpha"]))
		_fx_trail_glow.append(float(t["glow"]))
	add_child(_fx_ring)

## --- R41: realismo de giro, contacto y aterrizaje -------------------------

## Textura radial de 128 px a partir de una lista [offset, Color].
func _make_radial_texture(stops: Array) -> GradientTexture2D:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for st in stops:
		offs.append(float(st[0]))
		cols.append(st[1] as Color)
	g.offsets = offs
	g.colors = cols
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t

## Textura de desenfoque: 3 brazos espirales en un anillo (fuera de la blade).
func _make_blur_texture() -> ImageTexture:
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dx := (float(x) + 0.5) / size * 2.0 - 1.0
			var dy := (float(y) + 0.5) / size * 2.0 - 1.0
			var r := sqrt(dx * dx + dy * dy)
			var a := 0.0
			if r < 1.0:
				var ang := atan2(dy, dx)
				var sw := 0.5 + 0.5 * sin(ang * 3.0 + r * 9.0)
				sw = pow(sw, 2.2)
				var ring := smoothstep(0.50, 0.66, r) * (1.0 - smoothstep(0.86, 1.0, r))
				a = clampf(ring * sw, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)

## R41: anillo de desenfoque que gira con el trompo (se lee como velocidad).
func _build_spin_blur() -> void:
	if _blur_ring != null:
		return
	_blur_ring = MeshInstance3D.new()
	_blur_ring.name = "SpinBlur"
	var quad := PlaneMesh.new()
	quad.size = Vector2(collision_radius * 4.2, collision_radius * 4.2)
	_blur_ring.mesh = quad
	_blur_mat = StandardMaterial3D.new()
	var col := Color(0.42, 0.92, 1.0) if collision_layer == 2 else Color(1.0, 0.62, 0.28)
	_blur_mat.albedo_color = Color(col.r, col.g, col.b, 0.0)
	_blur_mat.albedo_texture = _make_blur_texture()
	_blur_mat.emission_enabled = true
	_blur_mat.emission = col
	_blur_mat.emission_energy_multiplier = 0.5
	_blur_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_blur_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_blur_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_blur_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_blur_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_blur_ring.material_override = _blur_mat
	_blur_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blur_ring.position = Vector3(0.0, 0.014, 0.0)
	_blur_ring.visible = false
	add_child(_blur_ring)

## R41: sombra blanda bajo el trompo (da mucha profundidad al cuenco).
func _build_contact_shadow() -> void:
	if _shadow_disc != null:
		return
	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.name = "ContactShadow"
	_shadow_disc.top_level = true
	var quad := PlaneMesh.new()
	quad.size = Vector2(collision_radius * 4.4, collision_radius * 4.4)
	_shadow_disc.mesh = quad
	_shadow_mat = StandardMaterial3D.new()
	_shadow_mat.albedo_color = Color(0.0, 0.0, 0.0, 0.55)
	_shadow_mat.albedo_texture = _make_radial_texture([
		[0.0, Color(1, 1, 1, 1.0)],
		[0.42, Color(1, 1, 1, 0.85)],
		[0.75, Color(1, 1, 1, 0.30)],
		[1.0, Color(1, 1, 1, 0.0)],
	])
	_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shadow_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_shadow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_shadow_disc.material_override = _shadow_mat
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow_disc)

## R41: chispas de los choques de metal (una sola emisión reutilizable).
func _build_sparks() -> void:
	if _sparks != null:
		return
	_sparks = CPUParticles3D.new()
	_sparks.name = "ImpactSparks"
	_sparks.top_level = true
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.amount = 16
	_sparks.lifetime = 0.26
	_sparks.explosiveness = 0.95
	_sparks.randomness = 0.45
	_sparks.direction = Vector3.UP
	_sparks.spread = 85.0
	_sparks.gravity = Vector3(0.0, -9.0, 0.0)
	_sparks.initial_velocity_min = 1.2
	_sparks.initial_velocity_max = 3.4
	_sparks.scale_amount_min = 0.6
	_sparks.scale_amount_max = 1.4
	var q := QuadMesh.new()
	q.size = Vector2(0.022, 0.022)
	_sparks.mesh = q
	var m := StandardMaterial3D.new()
	var col := Color(1.0, 0.86, 0.45) if collision_layer == 2 else Color(1.0, 0.72, 0.36)
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 5.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_sparks.material_override = m
	add_child(_sparks)

## R41: anillo de polvo al aterrizar el lanzamiento.
func _build_dust() -> void:
	if _dust != null:
		return
	_dust = MeshInstance3D.new()
	_dust.name = "LandDust"
	_dust.top_level = true
	var quad := PlaneMesh.new()
	quad.size = Vector2(collision_radius * 3.2, collision_radius * 3.2)
	_dust.mesh = quad
	_dust_mat = StandardMaterial3D.new()
	_dust_mat.albedo_color = Color(0.80, 0.84, 0.92, 0.0)
	_dust_mat.albedo_texture = _make_radial_texture([
		[0.0, Color(1, 1, 1, 0.0)],
		[0.55, Color(1, 1, 1, 0.0)],
		[0.78, Color(1, 1, 1, 0.85)],
		[0.90, Color(1, 1, 1, 0.35)],
		[1.0, Color(1, 1, 1, 0.0)],
	])
	_dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dust_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_dust_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_dust.material_override = _dust_mat
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dust.visible = false
	add_child(_dust)

## R44: cualquier cuerpo que no sea otra peonza es pared, suelo o raíl.
func _on_body_entered(body: Node) -> void:
	if body == null or body.is_in_group("bey") or body.is_in_group("bey_ignored"):
		return
	var speed := Vector2(linear_velocity.x, linear_velocity.z).length()
	if speed < 1.0 or battle_time - _last_wall_hit_time < 0.14:
		return
	_last_wall_hit_time = battle_time
	emit_signal("wall_hit", self, speed)
	spark_burst(Vector3(global_position.x, global_position.y + collision_radius * 0.75, global_position.z), clampf(speed / 6.0, 0.45, 1.5))

## Dispara una ráfaga de chispas en un punto (la llaman los choques).
func spark_burst(point: Vector3, strength: float = 1.0) -> void:
	if _sparks == null:
		return
	var s := clampf(strength, 0.25, 2.2)
	_sparks.global_position = point
	_sparks.initial_velocity_min = 1.0 * s
	_sparks.initial_velocity_max = 3.4 * s
	_sparks.restart()
	_sparks.emitting = true

func _spawn_dust() -> void:
	if _dust == null:
		return
	var p := global_position
	_dust.global_position = Vector3(p.x, _surface_y() + 0.010, p.z)
	_dust.visible = true
	_dust_t = 0.0

func _update_shadow() -> void:
	if _shadow_disc == null:
		return
	var p := global_position
	var sy := _surface_y()
	_shadow_disc.global_position = Vector3(p.x, sy + 0.006, p.z)
	var h := maxf(p.y - sy, 0.0)
	var k := clampf(1.0 - h * 3.0, 0.30, 1.0)
	var sc := 0.80 + 0.26 * k
	_shadow_disc.scale = Vector3(sc, 1.0, sc)
	_shadow_mat.albedo_color = Color(0.0, 0.0, 0.0, 0.55 * k)

func _update_blur(ratio_c: float, fx_k: float) -> void:
	if _blur_ring == null:
		return
	_blur_ring.rotation.y = -_spin_phase
	_blur_ring.visible = ratio_c > 0.02
	var a := clampf(fx_k, 0.0, 1.0)
	_blur_mat.albedo_color = Color(_blur_mat.albedo_color.r, _blur_mat.albedo_color.g, _blur_mat.albedo_color.b, 0.06 + 0.22 * a)
	_blur_mat.emission_energy_multiplier = 0.25 + 0.85 * a

func _update_dust(delta: float) -> void:
	if _dust == null or _dust_t < 0.0:
		return
	_dust_t += delta / 0.42
	if _dust_t >= 1.0:
		_dust_t = -1.0
		_dust.visible = false
		return
	var sc := lerpf(0.55, 2.4, _dust_t)
	_dust.scale = Vector3(sc, 1.0, sc)
	_dust_mat.albedo_color = Color(0.80, 0.84, 0.92, 0.55 * (1.0 - _dust_t))

## Marcador de jugador: un aro fino y una etiqueta «P1»/«P2» siempre de pie
## (top_level) sobre la peonza. Cian para P1, naranja para P2; solo visible
## mientras la peonza está en juego.
func _build_player_marker() -> void:
	if _player_marker != null:
		return
	var col := Color(0.20, 0.85, 1.0) if collision_layer == 2 else Color(1.0, 0.62, 0.25)
	var marker := Node3D.new()
	marker.name = "PlayerMarker"
	marker.top_level = true
	marker.visible = false
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.92)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.6
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var ring := MeshInstance3D.new()
	ring.name = "MarkerRing"
	var torus := TorusMesh.new()
	torus.inner_radius = collision_radius * 1.28
	torus.outer_radius = collision_radius * 1.46
	torus.rings = 24
	torus.ring_segments = 6
	ring.mesh = torus
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = Vector3(0.0, 0.022, 0.0)
	marker.add_child(ring)
	var tag := Label3D.new()
	tag.name = "MarkerTag"
	tag.text = "P1" if collision_layer == 2 else "P2"
	tag.font_size = 64
	tag.pixel_size = 0.0032
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.modulate = col
	tag.outline_size = 14
	tag.outline_modulate = Color(0.01, 0.02, 0.04, 0.95)
	tag.position = Vector3(0.0, 0.46, 0.0)
	marker.add_child(tag)
	add_child(marker)
	_player_marker = marker

## El marcador se pega a la posicion de la peonza pero nunca hereda su
## inclinacion: el aro queda plano y la etiqueta mira a camara.
func _update_player_marker() -> void:
	if _player_marker == null:
		return
	var show_marker: bool = launched and not is_burst and not out_of_play
	_player_marker.visible = show_marker
	if not show_marker:
		return
	_player_marker.global_transform = Transform3D(Basis.IDENTITY, Vector3(global_position.x, 0.0, global_position.z))

func _build_aura() -> void:
	if _aura != null:
		return
	_aura_color = Color(0.20, 0.85, 1.0) if collision_layer == 2 else Color(1.0, 0.62, 0.25)
	_aura = Node3D.new()
	_aura.name = "Aura"
	_aura.top_level = true
	_aura.visible = false
	add_child(_aura)
	_aura_shell = MeshInstance3D.new()
	_aura_shell.name = "AuraShell"
	var sphere := SphereMesh.new()
	sphere.radius = collision_radius * 1.75
	sphere.height = collision_radius * 3.1
	sphere.radial_segments = 24
	sphere.rings = 12
	_aura_shell.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(_aura_color.r, _aura_color.g, _aura_color.b, 0.028)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = true
	mat.emission = _aura_color
	mat.emission_energy_multiplier = 0.35
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_aura_shell.material_override = mat
	_aura_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aura.add_child(_aura_shell)
	_aura_ring = MeshInstance3D.new()
	_aura_ring.name = "AuraRing"
	var torus := TorusMesh.new()
	torus.inner_radius = collision_radius * 1.50
	torus.outer_radius = collision_radius * 1.90
	torus.rings = 32
	torus.ring_segments = 8
	_aura_ring.mesh = torus
	_aura_ring.rotation.x = PI * 0.5
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(_aura_color.r, _aura_color.g, _aura_color.b, 0.16)
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.emission_enabled = true
	ring_mat.emission = _aura_color
	ring_mat.emission_energy_multiplier = 0.8
	_aura_ring.material_override = ring_mat
	_aura_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aura.add_child(_aura_ring)
	_aura_light = OmniLight3D.new()
	_aura_light.name = "AuraLight"
	_aura_light.light_color = _aura_color
	_aura_light.light_energy = 0.0
	_aura_light.omni_range = 2.2
	_aura_light.shadow_enabled = false
	_aura_light.visible = false
	_aura.add_child(_aura_light)

func _update_aura() -> void:
	if _aura == null:
		return
	var show_aura: bool = launched and not is_burst and not out_of_play and get_spin_speed() > 1.0
	_aura.visible = show_aura
	if not show_aura:
		if _aura_light != null:
			_aura_light.visible = false
		return
	_aura.global_transform = Transform3D(Basis.IDENTITY, global_position)
	if _aura_ring != null:
		_aura_ring.position = Vector3(0.0, -global_position.y + 0.02, 0.0)
	if _aura_light != null:
		_aura_light.position = Vector3(0.0, global_position.y * 0.35, 0.0)
		_aura_light.visible = true
	var ratio := get_spin_ratio()
	var pulse := 0.94 + 0.06 * sin(battle_time * 9.0) + 0.04 * ratio
	if _aura_shell != null:
		_aura_shell.scale = Vector3.ONE * pulse
	if _aura_light != null:
		_aura_light.light_energy = 0.35 + 0.35 * ratio

func load_model(path: String, scale: float = -1.0) -> void:
	model_path = path
	for c in _model_root.get_children():
		c.queue_free()
	var inst: Node3D = null
	if path != "" and ResourceLoader.exists(path):
		var ps := load(path)
		if ps != null:
			inst = ps.instantiate() as Node3D
	if inst == null:
		return
	inst.rotation_degrees = model_tilt_degrees
	_model_root.add_child(inst)
	var target := collision_radius * 2.0 * maxf(scale, 0.001)
	var aabb := _calc_aabb(inst)
	var footprint: float = maxf(aabb.size.x, aabb.size.z)
	if footprint < 0.001:
		footprint = maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	if footprint > 0.001:
		var s := target / footprint
		inst.scale = Vector3.ONE * s
		aabb = inst.transform * aabb
		var center := aabb.position + aabb.size * 0.5
		inst.position = Vector3(-center.x, -aabb.position.y + 0.01, -center.z)
	# El renderer dummy de --headless no tiene shaders: pulir materiales ahi
	# solo genera ruido en los tests, asi que se aplica cuando hay ventana.
	if DisplayServer.get_name() != "headless":
		_polish_model_materials(inst)

## Realismo de la blade (R20): luz de borde y algo mas de especular sobre los
## materiales del GLB, sin tocar su albedo ni sus texturas originales.
func _polish_model_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in mi.mesh.get_surface_count():
				# Se ajusta el material del propio recurso (compartido): duplicarlo
				# y meterlo como override dejaba materiales huérfanos que el pase
				# de sombras leía como nulos.
				var mat := mi.mesh.surface_get_material(i)
				if mat is BaseMaterial3D:
					var bm := mat as BaseMaterial3D
					bm.rim_enabled = true
					bm.rim = 0.34
					bm.rim_tint = 0.35
					bm.metallic_specular = maxf(bm.metallic_specular, 0.5)
					if bm.roughness > 0.55:
						bm.roughness = 0.55
	for c in node.get_children():
		_polish_model_materials(c)

func _calc_aabb(node: Node) -> AABB:
	var found := false
	var result := AABB()
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		result = mi.get_aabb()
		found = true
	for c in node.get_children():
		var child_aabb := _calc_aabb(c)
		if child_aabb.size != Vector3.ZERO:
			if c is Node3D:
				child_aabb = (c as Node3D).transform * child_aabb
			if not found:
				result = child_aabb
				found = true
			else:
				result = result.merge(child_aabb)
	return result

## Apply the official blade stats (0..100 scale) to the physics.
## Attack = harder hits and a faster launch; defense = more burst
## resistance; stamina = slower spin decay. Stats at 50 give the base setup.
func apply_stats(atk: float, def: float, sta: float, ratchet: int = 4) -> void:
	var a := clampf(atk, 0.0, 100.0) / 100.0
	var d := clampf(def, 0.0, 100.0) / 100.0
	var s := clampf(sta, 0.0, 100.0) / 100.0
	contact_damage_scale = lerpf(2.8, 4.2, a)
	launch_speed_mult = lerpf(0.90, 1.10, a)
	# Defense now matters: a full 60..140 burst resistance range.
	burst_resistance = lerpf(BURST_RESIST_LOW, BURST_RESIST_HIGH, d) * BURST_RESIST_SCALE
	spin_decay = lerpf(18.0, 4.0, s)
	apply_ratchet(ratchet)

## More ratchet teeth hold the blade together better (3T .. 7T).
func apply_ratchet(teeth: int) -> void:
	ratchet_teeth = clampi(teeth, 1, 9)
	var k := clampf((float(ratchet_teeth) - 3.0) / 4.0, 0.0, 1.0)
	burst_resistance *= lerpf(0.85, 1.15, k)

## Blade recoil sets the physical restitution and the self-damage share.
func apply_recoil(r: float) -> void:
	recoil = clampf(r, 0.0, 1.0)
	if physics_material_override != null:
		physics_material_override.bounce = clampf(lerpf(0.05, 0.40, recoil) * stadium_bounce, 0.0, 0.8)

## Modificadores del estadio activo (agarre, desgaste, X-Dash y rebote).
func apply_stadium(grip: float, wear: float, dash: float, bounce: float) -> void:
	stadium_grip = clampf(grip, 0.5, 1.6)
	stadium_wear = clampf(wear, 0.5, 1.6)
	stadium_dash = clampf(dash, 0.5, 1.6)
	stadium_bounce = clampf(bounce, 0.5, 1.8)
	apply_recoil(recoil)

func reset_stats() -> void:
	contact_damage_scale = BASE_CONTACT_DAMAGE
	launch_speed_mult = 1.0
	burst_resistance = BASE_BURST_RESISTANCE * BURST_RESIST_SCALE
	spin_decay = BASE_SPIN_DECAY
	ratchet_teeth = 4
	spin_direction = 1.0
	apply_recoil(0.4)
	set_mass_grams(45.0)
	apply_bit("T")

## Spin direction: +1 right spin, -1 left spin. Left-spin tops orbit the
## bowl the other way and clash head-on with right-spin tops.
func set_spin_direction(dir: float) -> void:
	spin_direction = 1.0 if dir >= 0.0 else -1.0

## Apply a Beyblade X bit code (I, T, N, GU, ...) to the tip physics.
func apply_bit(code: String) -> void:
	var c := code.to_upper()
	var key := str(BIT_CODES.get(c, "TAPER"))
	bit_type = key
	var profile: Dictionary = BIT_PROFILES[key]
	tip_friction_accel = float(profile["friction"])
	tip_spin_torque = float(profile["torque"])
	rolling_drag = float(profile["drag"])
	orbit_factor = float(profile.get("orbit", 1.0))
	gear_teeth = int(BIT_GEAR_TEETH.get(c, 0))

## Real blade weights (Sol Eclipse 32 g, Drake Brave 53 g, Unicorn 37,4 g...).
func set_mass_grams(grams: float) -> void:
	if grams <= 0.0:
		return
	bey_mass = grams / 1000.0
	mass = bey_mass

func _freeze_at(pos: Vector3) -> void:
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_position = pos
	rotation = Vector3.ZERO
	_spawn_pos = pos

func reset_to(pos: Vector3) -> void:
	is_out = false
	eliminated = false
	out_of_play = false
	is_burst = false
	burst_meter = 0.0
	launched = false
	finish_type = "NONE"
	finish_time = 0.0
	zone_type = "NONE"
	zone_enter_time = 0.0
	contacted = false
	contacts = 0
	battle_time = 0.0
	guard_until = -1.0
	_last_damage_time = -10.0
	xtreme_dashes = 0
	boost_uses = 0
	_xtreme_boost_time = -100.0
	_boost_flash_time = -100.0
	_pending_hit = null
	_pending_impact = 0.0
	_last_bey_contact_time = -10.0
	_approach_speed = 0.0
	_drop_pending = false
	_drop_velocity = Vector3.ZERO
	_low_spin_time = 0.0
	_topple_axis = Vector3.ZERO
	_spin_phase = 0.0
	_wobble_phase = 0.0
	_precess_phase = 0.0
	_model_root.basis = Basis.IDENTITY
	_model_root.visible = true
	_freeze_at(pos)

func launch(direction: Vector3, power: float) -> void:
	var dir := direction
	dir.y = 0.0
	if dir.length() < 0.001:
		dir = Vector3.FORWARD
	dir = dir.normalized()
	reset_to(global_position)
	launch_power = power
	# Cada trompo respira su orbita con fase propia: si ambos lo hicieran igual
	# se quedaban en carriles paralelos y no se volvian a tocar.
	_orbit_phase = randf() * TAU
	var drop_from := global_position
	# Launch height (max 20 cm rule) is measured above the bowl surface.
	drop_from.y = maxf(drop_from.y, _surface_y() + launch_height)
	global_position = drop_from
	freeze = false
	can_sleep = false
	launched = true
	# Real launches are never perfect mirrors: a tiny yaw and pull jitter
	# breaks symmetric orbits so the tops meet again during the round.
	dir = dir.rotated(Vector3.UP, deg_to_rad(randf_range(-1.5, 1.5)))
	var pr := clampf(power / 4.0, 0.0, 1.0)
	var speed := power * launch_speed_per_power * lerpf(0.80, 1.10, pr) * launch_speed_mult * randf_range(0.97, 1.03)
	# A real launch leaves the launcher at up to 20 cm with forward speed;
	# gravity and the bowl shape do the rest.
	_drop_velocity = dir * speed
	linear_velocity = _drop_velocity
	angular_velocity = Vector3.ZERO
	_drop_pending = true
	# Spin energy: Jolt cannot carry 900 rad/s stably, so the spin is a body
	# state (decay, transfer, visual rotation) instead of angular_velocity.
	# A real launcher converts pull strength into spin rate: weak launches spin
	# much less (0.45x at the bottom of the power range, 1.05x at the top).
	var power_ratio := clampf(power / 4.0, 0.0, 1.0)
	# La potencia deja huella real: un lanzamiento debil gira mucho menos y
	# se queda corto de energia; uno fuerte aguanta toda la ronda.
	desired_spin = spin_direction * spin_speed * lerpf(0.35, 1.25, power_ratio) * launcher_spin_mult
	last_spin_signed = desired_spin
	# Factor suerte de la ronda: 0,80..1,20 (la suerte del blade y un azar
	# independiente del RNG global para no tocar la física ya ajustada).
	luck_factor = clampf(1.0 + (luck_stat - 50.0) / 250.0 + _luck_rng.randf_range(-0.10, 0.10), 0.80, 1.20)
	tricks_done = 0

func _process(delta: float) -> void:
	if not launched or is_burst:
		if _player_marker != null:
			_player_marker.visible = false
		return
	# Keep the body's tilt, but display spin at a rate resolvable on screen.
	var ratio := get_spin_ratio()
	var turn := signf(last_spin_signed) * TAU * delta
	# El giro visible se mantiene rapido casi toda la ronda (antes caia con
	# sqrt(ratio) y en la segunda mitad parecia que el trompo se dormia).
	var ratio_c := clampf(ratio, 0.0, 1.0)
	# R31b: el trompo se mantiene rapido casi toda la ronda y solo pierde
	# claramente al final, pero sin llegar nunca a arrastrarse. Antes (R31)
	# caia con pow(ratio,1.85) y al 20 % de reserva iba a 1,4 Hz: parecia
	# parado. Ahora al 20 % sigue a ~16 Hz y al 5 % a ~12 Hz; el agotamiento
	# se lee por el cabeceo (tilt) y la estela, no por quedarse quieto.
	var visual := spin_visual_floor + (1.0 - spin_visual_floor) * pow(ratio_c, 0.6)
	if ratio_c < 0.035:
		visual = 0.0
	# R21: más vueltas sobre sí mismas. Durante el X-Dash (y el X-Impulso) el
	# giro visible pega un tirón durante medio segundo, solo estético.
	var dash_k: float = 0.0
	if battle_time - _xtreme_boost_time < 1.2:
		dash_k = exp(-maxf(battle_time - _xtreme_boost_time, 0.0) / 0.16)
	var boost_k: float = 0.0
	if battle_time - _boost_flash_time < 1.0:
		boost_k = exp(-maxf(battle_time - _boost_flash_time, 0.0) / 0.14)
	var spin_kick: float = 1.0 + 0.36 * dash_k + 0.28 * boost_k
	# Mantener incluso el impulso por debajo del límite de 30 Hz a 60 fps.
	var hz := minf(visible_spin_hz * visual * spin_kick, GameConfig.VISUAL_SPIN_MAX_HZ)
	visible_hz = hz
	# Incluso si baja la tasa de fotogramas, la fase avanza menos de media vuelta.
	var cycles := minf(delta * hz, GameConfig.VISUAL_SPIN_MAX_HZ / 60.0)
	_spin_phase = wrapf(_spin_phase + signf(last_spin_signed) * TAU * cycles, -PI, PI)
	# R41: al final de la ronda el cabeceo se acelera (la «danza» del trompo
	# antes de caer) en vez de mantenerse a la misma cadencia.
	var wobble_rate := 1.0 + 0.5 * dash_k + 1.8 * (1.0 - ratio_c)
	_wobble_phase = wrapf(_wobble_phase + turn * visual_precession_hz * visual * wobble_rate, -PI, PI)
	var fx_k := clampf(pow(ratio_c, 0.85), 0.0, 1.0)
	if _fx_ring != null:
		_fx_ring.rotation.y = -_spin_phase
		_fx_ring.visible = ratio > 0.01
		# R31: la estela y el halo acompasan el giro. Arriba barre media vuelta
		# y se ve un borron de disco; abajo queda un hilo fino.
		# R31b: el borron aguanta hasta bien entrada la ronda (al 20 % de
		# reserva todavia se ve el halo), asi que el trompo no parece
		# apagarse aunque le quede poco giro.
		_set_fx_strength(fx_k)
	_update_player_marker()
	_update_aura()
	# R41: sombra de contacto, anillo de desenfoque y polvo de aterrizaje.
	_update_shadow()
	_update_blur(ratio_c, fx_k)
	_update_dust(delta)
	var tilt := deg_to_rad(wobble_degrees) * (1.0 - 0.88 * ratio) * smoothstep(0.0, 0.06, ratio) * (1.0 + 0.4 * dash_k)
	var axis := Vector3(cos(_wobble_phase), 0.0, sin(_wobble_phase))
	var body_tilt := Basis(Quaternion(Vector3.UP, global_basis.y.normalized()))
	_model_root.global_basis = body_tilt * Basis(axis, tilt) * Basis(Vector3.UP, _spin_phase)

func _physics_process(delta: float) -> void:
	if not launched:
		return
	battle_time += delta
	# Sample the spin in the physics step so it does not depend on FPS.
	last_spin_speed = get_spin_speed()
	last_spin_signed = desired_spin
	if is_burst or out_of_play:
		return
	if _drop_pending and global_position.y <= _surface_y() + 0.05:
		_drop_pending = false
		# R41: golpe seco del aterrizaje + polvo.
		emit_signal("bey_landed", self)
		_spawn_dust()
		spark_burst(Vector3(global_position.x, _surface_y() + 0.03, global_position.z), 0.55)
	_decay_spin(delta)
	var spin_sign := signf(desired_spin) if absf(desired_spin) > 0.01 else signf(spin_direction)
	_precess_phase = wrapf(_precess_phase + TAU * precession_hz * spin_sign * get_spin_ratio() * delta, -PI, PI)
	_apply_tip_friction()
	_apply_rival_pull()
	_apply_floor_drag()
	_apply_surface_hold()
	_update_approach_speed()
	_update_zone_and_finish()
	_process_contact()

	var spin_now := get_spin_speed()
	if spin_now < 1.0:
		# Low spin: stop forcing the gyroscopic axis and let the body topple.
		_low_spin_time += delta
		if _low_spin_time >= 0.35 and _topple_axis == Vector3.ZERO:
			_topple_axis = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0.0, TAU))
		if _topple_axis != Vector3.ZERO:
			apply_torque_impulse(_topple_axis * 0.6 * mass)
	else:
		_low_spin_time = 0.0
		_topple_axis = Vector3.ZERO

	# Gyroscopic self-righting only while the bey still has real spin.
	if spin_now > 1.0:
		var up := global_transform.basis.y
		if up.dot(Vector3.UP) < 0.98:
			var spin_ratio := clampf(spin_now / maxf(spin_speed, 1.0), 0.0, 1.0)
			# Real gyroscopic righting: the spinning flywheel refuses to lie down.
			apply_torque_impulse(up.cross(Vector3.UP) * (4.0 * spin_ratio) * mass)
			angular_velocity.x *= 0.94
			angular_velocity.z *= 0.94

func _decay_spin(delta: float) -> void:
	var w := desired_spin
	if absf(w) < 0.05:
		desired_spin = 0.0
		return
	# Tip friction against the bowl bleeds spin (friction torque), on top of
	# the blade's own stamina modifier and air drag.
	var step := (spin_decay * spin_wear_multiplier * stadium_wear + tip_spin_torque) * delta + air_drag * delta * w * w / maxf(spin_speed, 1.0)
	# Only a bey already lying almost flat (LAD) scrapes and bleeds spin fast.
	# The old 0.9 threshold punished a normal clash wobble and left tops dead.
	if global_transform.basis.y.dot(Vector3.UP) < 0.6:
		step *= 2.0
	desired_spin = move_toward(w, 0.0, step)

## Height of the bowl surface under the bey.
func _surface_y() -> float:
	return _surface_y_at(global_position)

## Bowl height at any point (used by the landing marker, R29).
func _surface_y_at(pos: Vector3) -> float:
	var stadium := _stadium()
	if stadium != null and stadium.has_method("surface_height_at"):
		return float(stadium.surface_height_at(pos.x, pos.z))
	return 0.0

## R29 (J1): donde caera el trompo si se lanza asi. Repite el vuelo real
## (misma altura, velocidad y gravedad que launch()) para que el jugador vea
## el punto de caida antes de soltar. Sin el azar de +-3 % ni el giro de 1,5.
func predict_landing(direction: Vector3, power: float, from: Vector3) -> Vector3:
	var dir := direction
	dir.y = 0.0
	if dir.length() < 0.001:
		dir = Vector3.FORWARD
	dir = dir.normalized()
	var pr := clampf(power / 4.0, 0.0, 1.0)
	var speed := power * launch_speed_per_power * lerpf(0.80, 1.10, pr) * launch_speed_mult
	var pos := from
	pos.y = maxf(pos.y, _surface_y_at(pos) + launch_height)
	var vel := dir * speed
	var g := float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	var dt := 1.0 / 60.0
	for i in 300:
		vel.y -= g * dt
		pos += vel * dt
		if pos.y <= _surface_y_at(pos) + 0.05:
			break
	return Vector3(pos.x, _surface_y_at(pos), pos.z)

## Tip friction: the spinning tip grips the bowl and pushes the bey along
## the tangent of the bowl (precession drift). It is a real force applied to
## the rigid body, so the solver resolves it against walls and other beys.
func _apply_tip_friction() -> void:
	if _drop_pending:
		return
	var ratio := get_spin_ratio()
	if ratio <= 0.01:
		return
	var flat := Vector2(global_position.x, global_position.z)
	var r := flat.length()
	if r < 0.01:
		return
	var inward := Vector3(-flat.x, 0.0, -flat.y) / r
	var tangent := inward.cross(Vector3.UP) * signf(spin_direction)
	# Tip friction drives the slide up to the orbital speed for the current
	# spin, then stops pushing: the bey keeps its eccentric flower orbit
	# (crossing the centre) instead of spiralling out into a rim circle.
	var along := linear_velocity.dot(tangent)
	# El parche de contacto de la punta migra despacio: el radio de orbita
	# respira y los trompos se alcanzan en vez de quedarse en carriles fijos.
	var breath := 1.0 + 0.75 * sin(TAU * 0.18 * battle_time + _orbit_phase)
	# Suelo de velocidad: aunque la energia de giro baje, el trompo sigue
	# recorriendo pista (antes se arrastraba a 1 u/s en la segunda mitad).
	var drive := (0.68 + 0.32 * ratio) * orbit_factor * lerpf(0.65, 1.15, clampf(launch_power / 4.0, 0.0, 1.0)) * stadium_grip
	var grip := clampf(1.0 - along / maxf(orbit_speed * drive * breath, 0.05), 0.0, 1.0)
	if grip <= 0.0:
		return
	# Precession wobble (physics phase): the tip push swings around the
	# tangent, producing the petal/flower path instead of a plain circle.
	var push := tangent.rotated(Vector3.UP, deg_to_rad(orbit_wobble_degrees) * sin(_precess_phase))
	apply_central_force(push * (bey_mass * tip_friction_accel * grip))

## En el estadio real las orbitas de los dos trompos se cortan; con dos
## carriles estables el solver los deja girar sin verse nunca. Una atraccion
## debil (anulada al contacto) los devuelve al choque sin pegarlos.
func _apply_rival_pull() -> void:
	var other := _other_bey()
	if other == null or not other.launched or other.out_of_play:
		return
	var delta: Vector3 = other.global_position - global_position
	var dist := delta.length()
	if dist < 0.28 or dist > 4.0:
		return
	delta.y = 0.0
	if delta.length() < 0.001:
		return
	var strength := GameConfig.RIVAL_PULL_ACCEL * clampf((dist - 0.28) / 1.5, 0.0, 1.0)
	apply_central_force(delta.normalized() * (bey_mass * strength))

## A real conical tip never jumps: damp the sphere-bounce that the solver
## produces on blade contacts so the bey stays glued to the bowl surface.
func _apply_surface_hold() -> void:
	if _drop_pending or is_burst:
		return
	var excess := global_position.y - (_surface_y() + 0.05)
	if excess <= 0.0:
		return
	apply_central_force(Vector3.DOWN * (bey_mass * 60.0 * minf(excess, 1.0)))
	if linear_velocity.y > 0.0:
		linear_velocity.y *= 0.80

## Rolling drag while the bey slides on the bowl surface.
func _apply_floor_drag() -> void:
	if _drop_pending:
		return
	if global_position.y > _surface_y() + 0.10:
		return
	apply_central_force(-linear_velocity * (bey_mass * rolling_drag))

## The stadium owns the arena dimensions; copy its battle radius once so the
## bowl logic and the zone checks agree with the real floor.
func _sync_arena() -> void:
	var stadium := _stadium()
	if stadium == null:
		return
	var r = stadium.get("battle_radius")
	if r != null:
		battle_radius = float(r)

func _stadium() -> Node:
	if _stadium_node != null and is_instance_valid(_stadium_node):
		return _stadium_node
	if not is_inside_tree():
		return null
	_stadium_node = get_tree().get_first_node_in_group("stadium")
	return _stadium_node

## X-Dash: the bit's gear meshes with the Xtreme Line teeth. A tangential
## entry with enough spin engages; the rail then drives the top at the pinion
## pitch speed v = w * r (more teeth = bigger pinion = faster dash) paid out
## of the spin energy (1/2 m v^2), and throws it back toward the centre.
## Frontal hits, no-gear bits (taper/needle) and low spin do not engage.
func xtreme_boost() -> bool:
	var dbg := OS.has_environment("BEY_DEBUG_XDASH")
	if not launched or is_burst or out_of_play:
		return false
	if gear_teeth <= 0:
		if dbg: print("XD reject gear=0")
		return false
	if battle_time - _xtreme_boost_time < xtreme_cooldown:
		if dbg: print("XD reject cooldown t=%.2f" % battle_time)
		return false
	var ratio := clampf(absf(desired_spin) / maxf(1.0, spin_speed), 0.0, 1.0)
	if ratio < xtreme_min_spin:
		if dbg: print("XD reject spin ratio=%.2f" % ratio)
		return false
	var flat := Vector2(global_position.x, global_position.z)
	if flat.length() < 0.01:
		return false
	var radial := flat.normalized()
	var tangent := Vector2(-radial.y, radial.x)
	var vel := Vector2(linear_velocity.x, linear_velocity.z)
	var tangential_speed := vel.dot(tangent)
	if absf(tangential_speed) < xtreme_min_tangential_speed:
		if dbg: print("XD reject tan=%.2f" % tangential_speed)
		return false
	if absf(tangential_speed) < absf(vel.dot(radial)):
		if dbg: print("XD reject radial-dominant tan=%.2f rad=%.2f" % [tangential_speed, vel.dot(radial)])
		return false
	if dbg: print("XD ENGAGE t=%.2f tan=%.2f r=%.2f gear=%d" % [battle_time, tangential_speed, flat.length(), gear_teeth])
	# Pinion pitch speed for this bit's tooth count and current spin.
	var v_dash := minf(xtreme_dash_speed * (float(gear_teeth) / maxf(xtreme_ref_teeth, 1.0)) * ratio * stadium_dash, xtreme_max_dash_speed)
	# Energy bill: the dash kinetic energy comes out of the spin reservoir.
	var spin_mag := absf(desired_spin)
	var cost_sq := (bey_mass * v_dash * v_dash) / maxf(spin_inertia, 0.000001)
	spin_mag = sqrt(maxf(spin_mag * spin_mag - cost_sq, 0.0))
	desired_spin = signf(desired_spin) * spin_mag
	# Rack and pinion: match the pinion speed along the rail (keeping a faster
	# incoming slide) and redirect the top inward, back into the arena.
	var along := signf(tangential_speed) * maxf(absf(tangential_speed), v_dash)
	var tangent3 := Vector3(tangent.x, 0.0, tangent.y)
	var inward3 := Vector3(-radial.x, 0.0, -radial.y)
	var inward_speed := maxf(linear_velocity.dot(inward3), v_dash * xtreme_redirect)
	linear_velocity = tangent3 * along + inward3 * inward_speed + Vector3.UP * linear_velocity.y
	_xtreme_boost_time = battle_time
	xtreme_dashes += 1
	emit_signal("xtreme_dashed", self)
	return true

## X-Impulso manual (R21): tirón hacia el rival (o al centro) pagado con giro.
## Devuelve true si se aplicó. No regala nada: cuesta una fracción del giro.
func boost_impulse(direction: Vector3, impulse: float, spin_cost_frac: float) -> bool:
	if not launched or is_burst or out_of_play:
		return false
	if get_spin_ratio() <= spin_cost_frac + 0.04:
		return false
	var dir := Vector3(direction.x, 0.0, direction.z)
	if dir.length() < 0.001:
		return false
	dir = dir.normalized()
	desired_spin *= (1.0 - spin_cost_frac)
	var v := linear_velocity
	v.x += dir.x * impulse
	v.z += dir.z * impulse
	var flat := Vector2(v.x, v.z)
	var cap := 5.6
	if flat.length() > cap:
		flat = flat.normalized() * cap
		v.x = flat.x
		v.z = flat.y
	linear_velocity = v
	_boost_flash_time = battle_time
	boost_uses += 1
	emit_signal("boosted", self)
	return true

func activate_guard() -> bool:
	if not launched or is_burst or out_of_play or get_spin_ratio() <= GameConfig.GUARD_SPIN_COST + 0.04:
		return false
	desired_spin *= 1.0 - GameConfig.GUARD_SPIN_COST
	guard_until = battle_time + GameConfig.GUARD_DURATION
	return true

func _perfect_guard_active() -> bool:
	return battle_time < guard_until and battle_time >= guard_until - GameConfig.GUARD_DURATION and battle_time - (guard_until - GameConfig.GUARD_DURATION) <= GameConfig.PERFECT_GUARD_WINDOW

func _perfect_guard_counter(opponent: RigidBody3D) -> void:
	var direction := opponent.global_position - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.0001:
		opponent.linear_velocity += direction.normalized() * GameConfig.PERFECT_GUARD_COUNTER_SPEED
	emit_signal("trick_performed", self, "Defensa perfecta", "guard")

func _update_zone_and_finish() -> void:
	var z: int = 0
	var stadium := _stadium()
	if stadium != null and stadium.has_method("get_zone_at"):
		z = stadium.get_zone_at(global_position.x, global_position.z)
	if z == 3:
		out_of_play = true
		if finish_type == "NONE":
			finish_type = "OVER"
			finish_time = battle_time
		return
	if z == 1 or z == 2:
		var label := "OVER" if z == 1 else "XTREEME"
		if zone_type != label:
			zone_type = label
			zone_enter_time = battle_time
			if finish_type == "NONE":
				finish_type = label
				finish_time = battle_time
		if get_spin_speed() < 0.5 and linear_velocity.length() < 0.10:
			out_of_play = true
		elif battle_time - zone_enter_time >= zone_settle_time:
			out_of_play = true
		return
	# Back in the battle zone.
	if zone_type != "NONE":
		if get_spin_speed() > 2.0:
			zone_type = "NONE"
			finish_type = "NONE"
			finish_time = 0.0
			zone_enter_time = 0.0
		else:
			out_of_play = true
	if finish_type == "NONE" and get_spin_speed() < 0.5:
		finish_type = "SPIN"
		finish_time = battle_time

## Real contact detection: the Jolt solver resolves the collision (bounce,
## separation); here we only read who was hit and the closing speed so the
## game layer (spin transfer, burst meter) reacts to the real impact.
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if not launched or is_burst or out_of_play:
		return
	var count := state.get_contact_count()
	if count <= 0:
		return
	for i in count:
		var other := state.get_contact_collider_object(i) as RigidBody3D
		if other == null or other == self or not other.is_in_group("bey"):
			continue
		if not bool(other.get("launched")):
			continue
		# Only the lower instance id reports the pair, so each hit is applied
		# once; the cooldown stops a sustained contact from spamming.
		if get_instance_id() > other.get_instance_id():
			continue
		if battle_time - _last_bey_contact_time < bey_contact_cooldown:
			continue
		_pending_hit = other
		_pending_impact = _approach_speed
		_pending_contact_time = battle_time
		return

## Track how fast the two beys are closing while they approach so the hit is
## measured before the solver pushes them apart.
func _update_approach_speed() -> void:
	var other := _other_bey()
	if other == null or not other.launched or other.out_of_play:
		_approach_speed *= 0.85
		return
	var delta: Vector3 = other.global_position - global_position
	var dist := delta.length()
	if dist < 0.0001 or dist > (collision_radius + other.collision_radius) * 3.5:
		_approach_speed *= 0.85
		return
	var closing := (linear_velocity - other.linear_velocity).dot(delta / dist)
	_approach_speed = maxf(closing, _approach_speed * 0.8)

func _process_contact() -> void:
	if _pending_hit == null:
		return
	var other := _pending_hit
	_pending_hit = null
	if not is_instance_valid(other):
		return
	var impact_speed := _pending_impact
	_pending_impact = 0.0
	emit_signal("hit_landed", self, impact_speed)
	# R41: chispas de metal en el punto de contacto.
	spark_burst(Vector3(
		(global_position.x + other.global_position.x) * 0.5,
		maxf(global_position.y, other.global_position.y) + collision_radius * 0.7,
		(global_position.z + other.global_position.z) * 0.5), clampf(impact_speed / 7.0, 0.35, 1.8))
	var first_touch := contacts == 0
	# Metal-on-metal hits must not launch a top out of the bowl.
	if linear_velocity.y > 0.8:
		linear_velocity.y = 0.8
	if other.linear_velocity.y > 0.8:
		other.linear_velocity.y = 0.8
	# El choque de metal no debe convertir el trompo en un peon: se corta
	# parte del giro parásito alrededor de ejes horizontales.
	angular_velocity.x *= 0.6
	angular_velocity.z *= 0.6
	other.angular_velocity.x *= 0.6
	other.angular_velocity.z *= 0.6
	_last_bey_contact_time = _pending_contact_time
	contacted = true
	other.set("contacted", true)
	contacts += 1
	other.set("contacts", int(other.get("contacts")) + 1)
	if first_touch and impact_speed < FIRST_HIT_STRONG_SPEED:
		# Toque inicial: se cuenta y se marca contacto, pero no hace daño ni
		# roba giro. El siguiente choque ya es una pelea real.
		if OS.has_environment("BEY_DEBUG_HITS"):
			print("FIRST TAP t=%.2f rel=%.1f" % [battle_time, impact_speed])
		return
	# Spin exchange through the metal blade contact (stronger on fast hits).
	var w1 := desired_spin
	var w2: float = float(other.get("desired_spin"))
	var contact_gain := clampf(impact_speed / 3.0, 0.25, 1.5)
	if signf(w1) != signf(w2) and absf(w1) > 1.0 and absf(w2) > 1.0:
		# Opposite spins (left vs right): the contact scrubs spin from both at
		# the combined surface speed; the faster top steals part of the loss.
		var s1 := absf(w1)
		var s2 := absf(w2)
		var drain := opposite_spin_drain * contact_gain * minf(s1, s2)
		var n1 := maxf(s1 - drain, 0.0)
		var n2 := maxf(s2 - drain, 0.0)
		if s1 >= s2:
			n1 += drain * opposite_spin_steal
		else:
			n2 += drain * opposite_spin_steal
		desired_spin = n1 * signf(w1)
		other.set("desired_spin", n2 * signf(w2))
	else:
		var transfer := clampf(contact_spin_transfer * contact_gain, 0.0, 0.5)
		var new_w1 := w1 + transfer * (w2 - w1)
		var new_w2 := w2 + transfer * (w1 - w2)
		desired_spin = new_w1
		other.set("desired_spin", new_w2)
	var spin_factor := clampf(last_spin_speed / maxf(1.0, spin_speed), 0.2, 1.5)
	# Damage follows the real impact speed: a slow graze does nothing and a
	# fast head-on hit does a lot.
	var impact := maxf(impact_speed - CONTACT_DEADZONE, 0.0) * spin_factor
	var hit_cap := MAX_DAMAGE_HIT_SLOW if maxf(float(launch_power), float(other.get("launch_power"))) < 3.0 else MAX_DAMAGE_HIT
	var other_type := str(other.get("bey_type"))
	# Each bey attacks with its own attack stat and takes the hit of the
	# rival; the official type chart scales the damage both ways.
	var base_other := impact * CONTACT_DAMAGE_GAIN * contact_damage_scale * Rules.type_multiplier(bey_type, other_type) * power_factor()
	var base_self: float = impact * CONTACT_DAMAGE_GAIN * float(other.get("contact_damage_scale")) * Rules.type_multiplier(other_type, bey_type) * float(other.power_factor())
	# A low-recoil blade (defense) absorbs part of the incoming hit; a
	# high-recoil blade passes more of it on.
	var other_recoil: float = float(other.get("recoil"))
	var dmg_to_other := clampf(base_other * lerpf(0.80, 1.20, other_recoil), 0.0, hit_cap)
	var dmg_to_self := clampf(base_self * lerpf(0.80, 1.20, recoil), 0.0, hit_cap)
	# Own recoil: each blade also eats a share of the strike it threw.
	var recoil_to_self := clampf(base_other * recoil * RECOIL_SELF_SHARE, 0.0, hit_cap)
	var recoil_to_other := clampf(base_self * other_recoil * RECOIL_SELF_SHARE, 0.0, hit_cap)
	var final_other := dmg_to_other + recoil_to_other
	var final_self := dmg_to_self + recoil_to_self
	if battle_time < guard_until:
		if impact_speed >= GameConfig.IMPACT_GRAZE_THRESHOLD and _perfect_guard_active():
			final_self *= GameConfig.PERFECT_GUARD_DAMAGE_FACTOR
			_perfect_guard_counter(other)
		else:
			final_self *= GameConfig.GUARD_DAMAGE_FACTOR
	if float(other.get("battle_time")) < float(other.get("guard_until")):
		if impact_speed >= GameConfig.IMPACT_GRAZE_THRESHOLD and bool(other._perfect_guard_active()):
			final_other *= GameConfig.PERFECT_GUARD_DAMAGE_FACTOR
			other._perfect_guard_counter(self)
		else:
			final_other *= GameConfig.GUARD_DAMAGE_FACTOR
	# Trucos propios y del rival (solo tras el primer contacto real).
	var self_trick := ""
	var other_trick := ""
	if contacts >= 2:
		if trick_name != "":
			self_trick = _roll_trick(other)
		if other.has_method("_roll_trick"):
			other_trick = str(other.call("_roll_trick", self))
	if self_trick == "smash":
		final_other *= 1.30
	elif self_trick == "guard":
		final_self *= 0.50
	elif self_trick == "ghost":
		final_self *= 0.65
	if other_trick == "smash":
		final_self *= 1.30
	elif other_trick == "guard":
		final_other *= 0.50
	elif other_trick == "ghost":
		final_other *= 0.65
	# Golpe de suerte: probabilidad baja que sube con el factor suerte.
	if _luck_rng.randf() < 0.045 * luck_factor:
		final_other *= 1.25
		emit_signal("trick_performed", self, "Golpe de Suerte", "luck")
	if OS.has_environment("BEY_DEBUG_HITS"):
		print("HIT t=%.2f rel=%.1f dmg_other=%.2f dmg_self=%.2f meter=%.0f" % [battle_time, impact_speed, final_other, final_self, burst_meter])
	_damage(final_self)
	other.call("_damage", final_other)

## Tira el truco propio del blade (una vez por choque como mucho).
## Devuelve el tipo de truco si se ejecuta, o "" si no sale.
func _roll_trick(opponent: Node) -> String:
	if trick_name == "" or opponent == null:
		return ""
	var chance := clampf(trick_chance * (0.75 + luck_stat / 250.0) * luck_factor, 0.02, 0.40)
	if _luck_rng.randf() >= chance:
		return ""
	tricks_done += 1
	match trick_kind:
		"drain":
			var other_spin: float = float(opponent.get("desired_spin"))
			var take := absf(other_spin) * 0.06
			opponent.set("desired_spin", other_spin - signf(other_spin) * take)
			desired_spin += signf(spin_direction) * take * 0.8
		"dash":
			var flat := Vector3(global_position.x, 0.0, global_position.z)
			if flat.length() > 0.05:
				linear_velocity += (-flat.normalized()) * 1.5
		"ghost":
			var side := Vector3(-linear_velocity.z, 0.0, linear_velocity.x)
			if side.length() < 0.1:
				side = Vector3.RIGHT
			linear_velocity += side.normalized() * 1.1
		_:
			pass
	emit_signal("trick_performed", self, trick_name, trick_kind)
	return trick_kind

func _other_bey() -> RigidBody3D:
	for candidate in get_tree().get_nodes_in_group("bey"):
		if candidate != self and candidate is RigidBody3D:
			return candidate
	return null

func _damage(impact: float) -> void:
	if is_burst:
		return
	# One hit per short window: a pressed contact must not break the bey in
	# a couple of frames.
	if battle_time - _last_damage_time < contact_damage_cooldown:
		return
	_last_damage_time = battle_time
	burst_meter = minf(burst_resistance, burst_meter + impact * burst_sensitivity)
	if burst_meter >= burst_resistance:
		_burst()

func _burst() -> void:
	if is_burst:
		return
	is_burst = true
	out_of_play = true
	finish_type = "BURST"
	finish_time = battle_time
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	if _model_root != null:
		_model_root.visible = false
	_spawn_burst_effect()
	emit_signal("bursted", self)
	emit_signal("knocked_out", self)

## Burst visual: the blade, the ratchet and the bit fly apart from the bey.
## The pieces are decorative (no physics), so they never affect the result.
func _spawn_burst_effect() -> void:
	if not burst_pieces:
		return
	var parent := get_parent()
	if parent == null:
		return
	var color: Color = BURST_COLORS.get(bey_type, Color(0.8, 0.8, 0.8))
	var holder := Node3D.new()
	holder.name = "BurstEffect"
	parent.add_child(holder)
	holder.global_position = global_position
	var specs := [
		{"r": 0.25, "h": 0.05, "y": 0.14, "v": Vector3(0.70, 0.30, 0.20), "spin": 540.0},
		{"r": 0.17, "h": 0.06, "y": 0.07, "v": Vector3(-0.60, 0.40, -0.45), "spin": -620.0},
		{"r": 0.09, "h": 0.10, "y": 0.03, "v": Vector3(0.15, 0.55, 0.30), "spin": 720.0},
	]
	for spec in specs:
		var mesh := CylinderMesh.new()
		mesh.top_radius = float(spec["r"])
		mesh.bottom_radius = float(spec["r"])
		mesh.height = float(spec["h"])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.6
		mat.metallic = 0.4
		mat.roughness = 0.35
		mesh.material = mat
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.position = Vector3(0.0, float(spec["y"]), 0.0)
		piece.rotation = Vector3(deg_to_rad(18.0), 0.0, deg_to_rad(-14.0))
		holder.add_child(piece)
		var dest: Vector3 = piece.position + (spec["v"] as Vector3)
		var t := piece.create_tween()
		t.set_parallel(true)
		t.tween_property(piece, "position", dest, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(piece, "rotation", Vector3(deg_to_rad(float(spec["spin"])), deg_to_rad(float(spec["spin"]) * 0.5), 0.0), 0.7)
	# Short light flash so the burst reads from the side camera.
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.6
	light.omni_range = 1.2
	light.position = Vector3(0.0, 0.12, 0.0)
	holder.add_child(light)
	var fade := holder.create_tween()
	fade.tween_interval(0.8)
	fade.tween_property(light, "light_energy", 0.0, 0.4)
	fade.parallel().tween_property(holder, "scale", Vector3.ONE * 0.05, 0.4)
	fade.tween_callback(holder.queue_free)

func power_factor() -> float:
	return lerpf(0.75, 1.35, clampf(launch_power / 4.0, 0.0, 1.0))

func get_spin_speed() -> float:
	if not launched or is_burst:
		return 0.0
	# The spin is the top's energy state; the collider is a sphere whose
	# orientation is not meaningful, so tilt never zeroes the spin reading.
	# A toppled bey scrapes and loses spin faster (see _decay_spin).
	return absf(desired_spin)

func get_spin_ratio() -> float:
	if not launched or is_burst:
		return 0.0
	return clampf(get_spin_speed() / maxf(1.0, spin_speed), 0.0, 1.0)

func is_alive() -> bool:
	return launched and not out_of_play and not is_burst and get_spin_speed() > 2.0
