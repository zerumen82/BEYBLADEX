extends Node3D
## Procedural BX-10-inspired stadium. 1 unit = 10 cm.
## Real BX-10 reference: 43x44 cm outer, 36.5 cm battle zone, 21 cm tornado ridge,
## 12 cm Over zones and 19 cm Xtreme zone, with three exits on one side.
## Gameplay uses a 1.4x scale (outer 6.16x6.02, battle zone 5.12 diameter).

enum Zone { NONE, OVER, XTREEME, OUT }

const TORNADO_RADIUS := 1.47
const OVER_ZONE_LENGTH := 1.68
const XTREEME_ZONE_LENGTH := 2.66
const WALL_LIP_HEIGHT := 0.06

## Catálogo de estadios: cada uno tiene forma, geometría, paleta y rasgos
## físicos propios. El índice se guarda en `theme` (compatibilidad).
const THEMES := [
	# 0 · Estadio oficial Beyblade X (Xtreme Stadium): squircle, cuenco central,
	# anillo exterior, doble Xtreme Line y salidas Over laterales.
	{"name": "BX-10 Xtreme (oficial)", "shape": "squircle", "shape_power": 2.8,
	 "battle_x": 2.56, "battle_z": 2.56, "outer_x": 3.08, "outer_z": 3.01,
	 "wall_height": 0.42, "wall_thickness": 0.19, "bowl_depth": 0.07,
	 "rim_edge_height": 0.51, "lane_inner_radius": 1.60, "asymmetry": 0.05,
	 # R34: colores reales del BX-10 Xtreme Stadium: cuerpo BLANCO y linea
	 # Xtreme (X-Line) verde fluorescente. Antes era azul marino con dorado,
	 # que no se parece al estadio oficial de Beyblade X.
	 "floor": Color(0.42,0.45,0.48), "wall": Color(0.72,0.74,0.77),
	 "rim": Color(0.82,0.84,0.86), "outer": Color(0.30,0.32,0.35), "gold": Color(0.30,0.32,0.35),
	 "x": Color(0.26,1.0,0.30), "over": Color(0.14,0.74,0.24), "ring": Color(0.46,0.49,0.52),
	 "base": Color(0.36,0.38,0.41), "warm": Color(1.0,0.96,0.90), "cool": Color(0.72,0.86,1.0),
	 "over_zone_cm": 12.0, "xtreme_zone_cm": 19.0, "over_angle": 0.80,
	 "trait": "Pista oficial", "desc": "Equilibrada: la pista de torneo Beyblade X.",
	 "grip": 1.03, "wear": 1.0, "dash": 1.06, "bounce": 1.0, "official": true},
	{"name": "BX-10 Clásico", "shape": "circle",
	 "battle_x": 2.56, "battle_z": 2.56, "outer_x": 3.08, "outer_z": 3.01,
	 "wall_height": 0.40, "wall_thickness": 0.19, "bowl_depth": 0.06,
	 "rim_edge_height": 0.51, "lane_inner_radius": 1.60, "asymmetry": 0.06,
	 "floor": Color(0.46,0.50,0.56), "wall": Color(0.62,0.66,0.74),
	 "rim": Color(0.68,0.71,0.76), "outer": Color(0.14,0.16,0.21), "gold": Color(0.95,0.72,0.22),
	 "x": Color(0.08,0.42,1.0), "over": Color(1.0,0.45,0.12), "ring": Color(0.20,0.24,0.32),
	 "base": Color(0.10,0.11,0.14), "warm": Color(1.0,0.86,0.70), "cool": Color(0.45,0.70,1.0),
	 "trait": "Pista clásica", "desc": "Sin modificadores: pura habilidad.",
	 "grip": 1.0, "wear": 1.0, "dash": 1.0, "bounce": 1.0},
	{"name": "Óvalo Coliseo", "shape": "ellipse",
	 "battle_x": 2.30, "battle_z": 2.86, "outer_x": 2.88, "outer_z": 3.42,
	 "wall_height": 0.40, "wall_thickness": 0.19, "bowl_depth": 0.07,
	 "rim_edge_height": 0.48, "lane_inner_radius": 1.72, "asymmetry": 0.04,
	 "floor": Color(0.42,0.36,0.25), "wall": Color(0.74,0.62,0.40),
	 "rim": Color(0.86,0.78,0.58), "outer": Color(0.16,0.12,0.07), "gold": Color(1.0,0.80,0.30),
	 "x": Color(0.10,0.72,0.78), "over": Color(1.0,0.42,0.16), "ring": Color(0.26,0.21,0.13),
	 "base": Color(0.07,0.05,0.03), "warm": Color(1.0,0.82,0.55), "cool": Color(0.50,0.85,0.90),
	 "trait": "Pista oval", "desc": "Agarre +12 %: órbitas largas y salidas anchas.",
	 "grip": 1.12, "wear": 1.0, "dash": 1.0, "bounce": 1.08},
	{"name": "Octágono Fortaleza", "shape": "octagon",
	 "battle_x": 2.56, "battle_z": 2.56, "outer_x": 3.04, "outer_z": 3.04,
	 "wall_height": 0.52, "wall_thickness": 0.20, "bowl_depth": 0.05,
	 "rim_edge_height": 0.58, "lane_inner_radius": 1.62, "asymmetry": 0.08,
	 "floor": Color(0.24,0.25,0.33), "wall": Color(0.56,0.58,0.72),
	 "rim": Color(0.72,0.74,0.88), "outer": Color(0.08,0.08,0.13), "gold": Color(0.90,0.74,0.30),
	 "x": Color(0.55,0.35,1.0), "over": Color(1.0,0.36,0.55), "ring": Color(0.18,0.18,0.26),
	 "base": Color(0.04,0.04,0.07), "warm": Color(0.90,0.84,1.0), "cool": Color(0.55,0.60,1.0),
	 "trait": "Pista fortaleza", "desc": "Muros altos y esquinas: rebote -22 %.",
	 "grip": 0.96, "wear": 1.05, "dash": 1.0, "bounce": 0.78},
	{"name": "Velódromo", "shape": "oval",
	 "battle_x": 2.86, "battle_z": 2.62, "outer_x": 3.36, "outer_z": 3.12,
	 "wall_height": 0.30, "wall_thickness": 0.18, "bowl_depth": 0.05,
	 "rim_edge_height": 0.44, "lane_inner_radius": 1.82, "asymmetry": 0.03,
	 "floor": Color(0.14,0.26,0.22), "wall": Color(0.36,0.62,0.52),
	 "rim": Color(0.62,0.86,0.76), "outer": Color(0.05,0.10,0.08), "gold": Color(0.92,0.84,0.36),
	 "x": Color(0.20,1.0,0.78), "over": Color(1.0,0.65,0.20), "ring": Color(0.10,0.20,0.17),
	 "base": Color(0.03,0.06,0.05), "warm": Color(0.85,1.0,0.88), "cool": Color(0.45,0.95,0.80),
	 "trait": "Pista rápida", "desc": "Agarre +20 % y X-Dash +10 %: órbitas muy veloces.",
	 "grip": 1.20, "wear": 0.95, "dash": 1.10, "bounce": 1.10},
	{"name": "Diamante Solar", "shape": "diamond",
	 "battle_x": 2.62, "battle_z": 2.62, "outer_x": 2.92, "outer_z": 2.92,
	 "wall_height": 0.40, "wall_thickness": 0.19, "bowl_depth": 0.08,
	 "rim_edge_height": 0.50, "lane_inner_radius": 1.60, "asymmetry": 0.05,
	 "floor": Color(0.10,0.26,0.30), "wall": Color(0.70,0.90,0.92),
	 "rim": Color(0.86,0.97,0.98), "outer": Color(0.04,0.11,0.13), "gold": Color(1.0,0.82,0.30),
	 "x": Color(0.20,0.95,0.85), "over": Color(1.0,0.52,0.22), "ring": Color(0.09,0.20,0.23),
	 "base": Color(0.03,0.06,0.07), "warm": Color(1.0,0.88,0.66), "cool": Color(0.45,0.92,0.95),
	 "trait": "Pista diamante", "desc": "Aristas rectas: rebote +12 % y carril corto.",
	 "grip": 1.06, "wear": 1.0, "dash": 1.0, "bounce": 1.12},
		{"name": "Búnker", "shape": "circle",
	 "battle_x": 2.42, "battle_z": 2.42, "outer_x": 2.86, "outer_z": 2.86,
	 "wall_height": 0.55, "wall_thickness": 0.21, "bowl_depth": 0.09,
	 "rim_edge_height": 0.62, "lane_inner_radius": 1.46, "asymmetry": 0.07,
	 "floor": Color(0.26,0.18,0.16), "wall": Color(0.56,0.38,0.32),
	 "rim": Color(0.76,0.60,0.52), "outer": Color(0.10,0.06,0.05), "gold": Color(1.0,0.68,0.26),
	 "x": Color(1.0,0.46,0.18), "over": Color(1.0,0.26,0.20), "ring": Color(0.20,0.12,0.11),
	 "base": Color(0.05,0.03,0.03), "warm": Color(1.0,0.72,0.52), "cool": Color(1.0,0.55,0.40),
	 "trait": "Pista búnker", "desc": "Cuenco profundo: desgaste +18 % y X-Dash -10 %.",
	 "grip": 1.05, "wear": 1.18, "dash": 0.90, "bounce": 0.88},
	{"name": "Estadio Hyperion 95", "shape": "ellipse",
	 "battle_x": 3.10, "battle_z": 3.20, "outer_x": 4.75, "outer_z": 4.60,
	 "wall_height": 0.55, "wall_thickness": 0.22, "bowl_depth": 0.10,
	 "rim_edge_height": 0.62, "lane_inner_radius": 2.25, "asymmetry": 0.035,
	 # R34: plastico claro con linea X cian, como los estadios reales de
	 # Beyblade X (blanco/gris claro), no azul marino con dorado.
	 "floor": Color(0.44,0.47,0.50), "wall": Color(0.74,0.76,0.79),
	 "rim": Color(0.84,0.86,0.88), "outer": Color(0.31,0.33,0.36), "gold": Color(0.32,0.34,0.37),
	 "x": Color(0.22,0.92,0.98), "over": Color(0.16,0.62,0.90), "ring": Color(0.47,0.50,0.53),
	 "base": Color(0.37,0.39,0.42), "warm": Color(1.0,0.95,0.88), "cool": Color(0.72,0.86,1.0),
	 "trait": "Pista Hyperion", "desc": "Huella 95×92 cm, base elevada, carriles peraltados y anillo de aceleración.",
	 "grip": 1.03, "wear": 1.0, "dash": 1.04, "bounce": 1.0, "hyperion": true},
	# 8 · Pentagono: cinco lados que devuelven el golpe en angulo raro.
	{"name": "Pentagono Sello", "shape": "pentagon",
	 "battle_x": 2.10, "battle_z": 2.10, "outer_x": 2.98, "outer_z": 2.98,
	 "wall_height": 0.44, "wall_thickness": 0.19, "bowl_depth": 0.07,
	 "rim_edge_height": 0.52, "lane_inner_radius": 1.24, "asymmetry": 0.03,
	 "floor": Color(0.16,0.20,0.16), "wall": Color(0.62,0.78,0.58),
	 "rim": Color(0.82,0.90,0.76), "outer": Color(0.06,0.09,0.06), "gold": Color(0.96,0.82,0.28),
	 "x": Color(0.24,0.86,0.42), "over": Color(1.0,0.42,0.22), "ring": Color(0.14,0.20,0.14),
	 "base": Color(0.03,0.05,0.03), "warm": Color(0.96,0.95,0.72), "cool": Color(0.45,0.80,0.60),
	 "trait": "Pista pentagonal", "desc": "Cinco esquinas: los ataques salen despedidos de lado.",
	 "grip": 1.06, "wear": 0.98, "dash": 1.02, "bounce": 1.06},
	# 9 · Hexagono: seis lados suaves, mucha linea de dash.
	{"name": "Hexagono Prisma", "shape": "hexagon",
	 "battle_x": 2.16, "battle_z": 2.16, "outer_x": 2.88, "outer_z": 2.88,
	 "wall_height": 0.40, "wall_thickness": 0.18, "bowl_depth": 0.06,
	 "rim_edge_height": 0.48, "lane_inner_radius": 1.52, "asymmetry": 0.05,
	 "floor": Color(0.20,0.18,0.30), "wall": Color(0.70,0.66,0.90),
	 "rim": Color(0.86,0.84,0.98), "outer": Color(0.07,0.06,0.12), "gold": Color(1.0,0.78,0.32),
	 "x": Color(0.62,0.42,1.0), "over": Color(1.0,0.34,0.48), "ring": Color(0.16,0.14,0.24),
	 "base": Color(0.03,0.03,0.06), "warm": Color(0.92,0.88,1.0), "cool": Color(0.58,0.56,1.0),
	 "trait": "Pista hexagonal", "desc": "Seis lados: rebotes cortos y X-Dash frecuente.",
	 "grip": 1.0, "wear": 1.0, "dash": 1.10, "bounce": 0.94},
	# 10 · Caja: rectangulo estrecho con paredes planas.
	{"name": "Caja Fuerte", "shape": "box",
	 "battle_x": 2.72, "battle_z": 2.24, "outer_x": 3.08, "outer_z": 2.60,
	 "wall_height": 0.50, "wall_thickness": 0.21, "bowl_depth": 0.06,
	 "rim_edge_height": 0.56, "lane_inner_radius": 1.50, "asymmetry": 0.02,
	 "floor": Color(0.24,0.22,0.20), "wall": Color(0.66,0.64,0.60),
	 "rim": Color(0.84,0.82,0.78), "outer": Color(0.08,0.07,0.06), "gold": Color(0.98,0.74,0.24),
	 "x": Color(0.30,0.70,1.0), "over": Color(1.0,0.46,0.20), "ring": Color(0.18,0.17,0.15),
	 "base": Color(0.04,0.04,0.03), "warm": Color(1.0,0.92,0.78), "cool": Color(0.50,0.70,1.0),
	 "trait": "Pista caja", "desc": "Paredes planas: rebote -14 % y poco perdon al borde.",
	 "grip": 1.04, "wear": 1.02, "dash": 0.98, "bounce": 0.86},
	# 11 · Estrella: picos y valles que aceleran de lado a lado.
	{"name": "Estrella Nova", "shape": "star", "shape_power": 0.42,
	 "battle_x": 2.72, "battle_z": 2.72, "outer_x": 3.12, "outer_z": 3.12,
	 "wall_height": 0.42, "wall_thickness": 0.18, "bowl_depth": 0.08,
	 "rim_edge_height": 0.50, "lane_inner_radius": 1.46, "asymmetry": 0.06,
	 "floor": Color(0.22,0.15,0.26), "wall": Color(0.86,0.66,0.90),
	 "rim": Color(0.96,0.84,0.96), "outer": Color(0.09,0.05,0.11), "gold": Color(1.0,0.84,0.34),
	 "x": Color(1.0,0.42,0.86), "over": Color(1.0,0.30,0.30), "ring": Color(0.18,0.12,0.22),
	 "base": Color(0.04,0.02,0.05), "warm": Color(1.0,0.90,0.96), "cool": Color(0.70,0.58,1.0),
	 "trait": "Pista estrella", "desc": "Cinco picos: elegir el pico decide el choque.",
	 "grip": 0.94, "wear": 1.04, "dash": 1.14, "bounce": 1.04},
	# 12 · Cruz: cuatro brazos con bolsillos profundos.
	{"name": "Cruz Grieta", "shape": "cross", "shape_power": 0.46,
	 "battle_x": 2.64, "battle_z": 2.64, "outer_x": 3.02, "outer_z": 3.02,
	 "wall_height": 0.46, "wall_thickness": 0.19, "bowl_depth": 0.09,
	 "rim_edge_height": 0.54, "lane_inner_radius": 1.44, "asymmetry": 0.05,
	 "floor": Color(0.26,0.16,0.14), "wall": Color(0.80,0.52,0.46),
	 "rim": Color(0.94,0.76,0.70), "outer": Color(0.10,0.06,0.05), "gold": Color(1.0,0.70,0.26),
	 "x": Color(1.0,0.52,0.18), "over": Color(1.0,0.26,0.22), "ring": Color(0.20,0.12,0.11),
	 "base": Color(0.05,0.03,0.03), "warm": Color(1.0,0.86,0.74), "cool": Color(0.95,0.62,0.50),
	 "trait": "Pista cruz", "desc": "Cuatro brazos: el giro aguanta mas y el borde rebota.",
	 "grip": 1.02, "wear": 1.06, "dash": 1.0, "bounce": 1.10},
	# R35 - dos estadios REALES mas, con sus medidas de fabrica
	# (beyblade.fandom.com/wiki/Beystadium_(X_Series) y BX-32 Wide Xtreme).
	# 13 - Beystadium de Hasbro (el "bucket"): cubo mas pequeno, zona de
	# combate de solo 28 cm con el tornado ridge de 21 cm casi pegado al muro
	# y una CUARTA salida en el lado opuesto.
	{"name": "Beystadium (Hasbro)", "shape": "squircle", "shape_power": 3.6,
	 "battle_x": 1.96, "battle_z": 1.96, "outer_x": 2.70, "outer_z": 2.70,
	 "wall_height": 0.46, "wall_thickness": 0.20, "bowl_depth": 0.05,
	 "rim_edge_height": 0.52, "lane_inner_radius": 1.47, "asymmetry": 0.03,
	 "over_zone_cm": 9.0, "xtreme_zone_cm": 10.0, "over_angle": 0.78,
	 "back_exit": true,
	 "floor": Color(0.40,0.43,0.46), "wall": Color(0.70,0.72,0.75),
	 "rim": Color(0.82,0.84,0.86), "outer": Color(0.28,0.30,0.33), "gold": Color(0.30,0.32,0.35),
	 "x": Color(0.28,0.96,0.32), "over": Color(0.92,0.24,0.20), "ring": Color(0.45,0.48,0.51),
	 "base": Color(0.34,0.36,0.39), "warm": Color(1.0,0.95,0.88), "cool": Color(0.72,0.86,1.0),
	 "trait": "Cubo Hasbro", "desc": "Cuenco pequeno y cuatro salidas: los ataques sacan solos.",
	 "grip": 1.05, "wear": 1.02, "dash": 1.10, "bounce": 1.08},
	# 14 - BX-32 Wide Xtreme: 60x46 cm, el estadio mas grande de la linea.
	{"name": "Wide Xtreme (BX-32)", "shape": "ellipse",
	 "battle_x": 3.64, "battle_z": 2.66, "outer_x": 4.20, "outer_z": 3.22,
	 "wall_height": 0.44, "wall_thickness": 0.20, "bowl_depth": 0.09,
	 "rim_edge_height": 0.54, "lane_inner_radius": 1.47, "asymmetry": 0.05,
	 "over_zone_cm": 12.0, "xtreme_zone_cm": 19.0, "over_angle": 0.82,
	 "floor": Color(0.42,0.45,0.48), "wall": Color(0.72,0.74,0.77),
	 "rim": Color(0.84,0.86,0.88), "outer": Color(0.30,0.32,0.35), "gold": Color(0.30,0.32,0.35),
	 "x": Color(0.26,1.0,0.30), "over": Color(0.14,0.74,0.24), "ring": Color(0.46,0.49,0.52),
	 "base": Color(0.36,0.38,0.41), "warm": Color(1.0,0.96,0.90), "cool": Color(0.72,0.86,1.0),
	 "trait": "Pista ancha", "desc": "Suelo largo de 60 cm: caben tres y el giro dura mas.",
	 "grip": 1.01, "wear": 0.96, "dash": 1.03, "bounce": 1.0},
]

@export var theme: int = 0

@export var battle_radius: float = 2.56
@export var outer_x: float = 3.08
@export var outer_z: float = 3.01
@export var wall_height: float = 0.40
@export var outer_guard_height: float = 2.0
@export var wall_thickness: float = 0.19
@export var segments: int = 128
## Real Xtreme bowl: a shallow centre bowl with a low tornado ridge and a
## banked outer lane (about 0.3 slope) where orbiting tops ride the Xtreme
## Line. Slow tops drop over the ridge into the centre.
@export var bowl_depth: float = 0.06
@export var bowl_power: float = 2.0
## The real stadium is not a perfect circle: a tilt term makes the exit side
## slightly different from the back so opposite tops drift in phase.
@export var asymmetry: float = 0.06
@export var ridge_bump: float = 0.0
@export var ridge_half_width: float = 0.12
## Banked outer lane: a steady inner slope carries orbiting tops in a shared
## lane near the Xtreme Line. Faster tops lap slower ones and clash; slow
## tops roll over the low ridge into the centre bowl.
@export var rim_edge_height: float = 0.51
@export var lane_inner_radius: float = 1.60
@export var ring_height: float = 0.16
@export var bowl_edge_radius: float = 3.35

var wall_radius: float = 2.715
var shape_kind: String = "circle"
var battle_half_x: float = 2.56
var battle_half_z: float = 2.56
var shape_power: float = 2.0
var is_official: bool = false
var is_hyperion: bool = false
var xtreme_half_angle: float = 0.49
var over_half_angle: float = 0.31
const OVER_CENTER_ANGLE := 0.95
var xtreme_gap: Array = []
var over_right_gap: Array = []
var over_left_gap: Array = []
var back_gap: Array = []
## R35: largo real de las salidas y angulo de las Over (por tema).
var over_zone_len: float = OVER_ZONE_LENGTH
var xtreme_zone_len: float = XTREEME_ZONE_LENGTH
var over_center_angle: float = OVER_CENTER_ANGLE

## Tema activo (paleta + rasgos fisicos del estadio).
func get_theme() -> Dictionary:
	return THEMES[clampi(theme, 0, THEMES.size() - 1)]

func _ready() -> void:
	add_to_group("stadium")
	_apply_preset()
	wall_radius = battle_radius + wall_thickness * 0.5
	var zone_k := GameConfig.ARENA_SCALE
	# R35: medidas reales de cada estadio (cm) -> unidades del juego.
	var th := get_theme()
	over_zone_len = float(th.get("over_zone_cm", 12.0)) * zone_k / 10.0
	xtreme_zone_len = float(th.get("xtreme_zone_cm", 19.0)) * zone_k / 10.0
	over_center_angle = float(th.get("over_angle", OVER_CENTER_ANGLE))
	xtreme_half_angle = 0.5 * xtreme_zone_len / wall_radius
	over_half_angle = 0.5 * over_zone_len / wall_radius
	xtreme_gap = [-xtreme_half_angle, xtreme_half_angle]
	over_right_gap = [over_center_angle - over_half_angle, over_center_angle + over_half_angle]
	over_left_gap = [-over_center_angle - over_half_angle, -over_center_angle + over_half_angle]
	# Cuarta salida (Beystadium de Hasbro): zona de knockout al otro lado.
	back_gap = [PI - over_half_angle, -PI + over_half_angle] if bool(th.get("back_exit", false)) else []

	_build_base()
	_build_center_mark()
	_build_walls()
	_build_outer_walls()
	_build_xtreme_lines()
	_build_pocket_markers()
	_build_floor_details()
	# The imported BX-10 GLB stays hidden: the playable arena is procedural
	# (the collision shapes are procedural too).
	var imported := get_node_or_null("ImportedModel") as Node3D
	if imported != null:
		imported.visible = false

## Aplica forma y geometría del estadio seleccionado (antes de construir mallas).
func _apply_preset() -> void:
	var p := get_theme()
	shape_kind = str(p.get("shape", "circle"))
	# R23: todas las cotas del estadio pasan por GameConfig.ARENA_SCALE para
	# que la peonza llene más cuenco sin tocar la forma de cada pista.
	var k := GameConfig.ARENA_SCALE
	battle_half_x = float(p.get("battle_x", 2.56)) * k
	battle_half_z = float(p.get("battle_z", 2.56)) * k
	shape_power = float(p.get("shape_power", 2.0))
	is_official = bool(p.get("official", false))
	is_hyperion = bool(p.get("hyperion", false))
	outer_x = float(p.get("outer_x", 3.08)) * k
	outer_z = float(p.get("outer_z", 3.01)) * k
	wall_height = float(p.get("wall_height", 0.40)) * k
	wall_thickness = float(p.get("wall_thickness", 0.19)) * k
	bowl_depth = float(p.get("bowl_depth", 0.06)) * k
	rim_edge_height = float(p.get("rim_edge_height", 0.51)) * k
	lane_inner_radius = float(p.get("lane_inner_radius", 1.60)) * k
	ring_height = 0.16 * k
	bowl_edge_radius = 3.35 * k
	asymmetry = float(p.get("asymmetry", 0.06))
	# Radio de referencia del cuenco (2.56 en el estadio oficial).
	battle_radius = 0.5 * (battle_half_x + battle_half_z)

## Radio del borde interior del cuenco para un ángulo dado (forma real).
func boundary_radius(theta: float) -> float:
	var c := cos(theta)
	var s := sin(theta)
	match shape_kind:
		"squircle":
			var n := maxf(shape_power, 2.0)
			var v := pow(absf(c) / maxf(battle_half_x, 0.1), n) + pow(absf(s) / maxf(battle_half_z, 0.1), n)
			return pow(maxf(v, 0.000001), -1.0 / n)
		"ellipse", "oval":
			var e := pow(c / maxf(battle_half_x, 0.1), 2.0) + pow(s / maxf(battle_half_z, 0.1), 2.0)
			return 1.0 / sqrt(maxf(e, 0.000001))
		"diamond":
			# Rombo: |x|/a + |z|/b = 1. Cuatro aristas rectas y picos en los ejes.
			var k := absf(c) / maxf(battle_half_x, 0.1) + absf(s) / maxf(battle_half_z, 0.1)
			return 1.0 / maxf(k, 0.000001)
		"octagon":
			var sector := TAU / 8.0
			var rel := fposmod(theta + sector * 0.5, sector) - sector * 0.5
			return battle_half_x / maxf(cos(rel), 0.25)
		"pentagon":
			# Pentagono regular con lado plano en theta = 0 (apotema =
			# battle_half_x); el vertice queda a 1,24 veces el apotema.
			var pent := TAU / 5.0
			var rel_p := fposmod(theta + pent * 0.5, pent) - pent * 0.5
			return battle_half_x / maxf(cos(rel_p), 0.25)
		"hexagon":
			var hex := TAU / 6.0
			var rel_h := fposmod(theta + hex * 0.5, hex) - hex * 0.5
			return battle_half_x / maxf(cos(rel_h), 0.25)
		"box":
			# Rectangulo: se toca el lado mas cercano (paredes rectas).
			var kb := maxf(absf(c) / maxf(battle_half_x, 0.1), absf(s) / maxf(battle_half_z, 0.1))
			return 1.0 / maxf(kb, 0.000001)
		"star":
			# Estrella de 5 puntas: 5 maximos y 5 valles; shape_power es la
			# profundidad de los valles (0 = circulo, 1 = picos a cero).
			var lobe := absf(cos(2.5 * theta))
			var core := 1.0 - clampf(shape_power, 0.1, 0.9)
			return battle_half_x * (core + (1.0 - core) * pow(lobe, 1.35))
		"cross":
			# Cruz de 4 brazos: |cos(2 theta)| da los 4 maximos.
			var arm := absf(cos(2.0 * theta))
			var core2 := 1.0 - clampf(shape_power, 0.1, 0.9)
			return battle_half_x * (core2 + (1.0 - core2) * pow(arm, 1.5))
		_:
			if absf(battle_half_x - battle_half_z) > 0.001:
				var e2 := pow(c / maxf(battle_half_x, 0.1), 2.0) + pow(s / maxf(battle_half_z, 0.1), 2.0)
				return 1.0 / sqrt(maxf(e2, 0.000001))
			return battle_half_x

## Centro del muro interior en un ángulo (borde del cuenco + medio muro).
func wall_center_radius(theta: float) -> float:
	return boundary_radius(theta) + wall_thickness * 0.5

func _boundary_point(theta: float) -> Vector2:
	var r := boundary_radius(theta)
	return Vector2(cos(theta) * r, sin(theta) * r)

## Orientación (yaw) de la tangente del muro en un ángulo.
func _tangent_yaw(theta: float) -> float:
	var eps := 0.02
	var a := _boundary_point(theta - eps)
	var b := _boundary_point(theta + eps)
	var t := b - a
	if t.length() < 0.0001:
		return -theta
	return atan2(t.x, t.y)

## Zona de salida del jugador: el borde del cuenco menos el radio del bey.
func launch_spawn_z() -> float:
	# R23: margen = diámetro de la peonza nueva (0,34) más holgura.
	return maxf(0.8, boundary_radius(PI * 0.5) - 0.36)

## Radio de huella exterior para encuadrar la cámara por estadio.
func footprint_radius() -> float:
	return sqrt(outer_x * outer_x + outer_z * outer_z)

func _mat_bounce(friction: float, bounce: float) -> PhysicsMaterial:
	var m := PhysicsMaterial.new()
	m.friction = friction
	m.bounce = bounce
	return m

func _asym(cos_t: float, sin_t: float) -> float:
	var theta := atan2(sin_t, cos_t)
	return cos(theta) + 0.35 * cos(2.0 * theta)

func rim_height(cos_theta_x: float = 1.0, sin_theta_z: float = 0.0) -> float:
	return rim_edge_height + asymmetry * _asym(cos_theta_x, sin_theta_z)

func floor_height(r: float, cos_theta_x: float = 1.0, sin_theta_z: float = 0.0) -> float:
	var theta := atan2(sin_theta_z, cos_theta_x)
	var br := maxf(boundary_radius(theta), 0.2)
	if r > br:
		var t := clampf((r - br) / 0.24, 0.0, 1.0)
		return lerpf(bowl_depth * pow(battle_radius / TORNADO_RADIUS, 2.0), ring_height, smoothstep(0.0, 1.0, t))
	var k := r / br
	return bowl_depth * pow(k * battle_radius / TORNADO_RADIUS, 2.0)

func surface_height_at(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	if r < 0.0001:
		return floor_height(0.0)
	return floor_height(r, x / r, z / r)

func _build_base() -> void:
	var base := MeshInstance3D.new()
	base.name = "BaseVisual"
	var box := BoxMesh.new()
	box.size = Vector3(outer_x * 2.0, 0.08, outer_z * 2.0)
	base.mesh = box
	base.position = Vector3(0.0, -0.04, 0.0)
	base.material_override = _mat_dark()
	add_child(base)
	if is_hyperion:
		var platform := MeshInstance3D.new()
		platform.name = "HyperionBase"
		var pbox := BoxMesh.new()
		pbox.size = Vector3(outer_x * 2.0 + 0.6, 0.22, outer_z * 2.0 + 0.6)
		platform.mesh = pbox
		platform.position = Vector3(0.0, -0.16, 0.0)
		var pm := StandardMaterial3D.new()
		pm.albedo_color = _palette()["base"]
		pm.roughness = 0.82
		platform.material_override = pm
		platform.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(platform)
		var trim := Node3D.new()
		trim.name = "HyperionTrim"
		var tm := StandardMaterial3D.new()
		tm.albedo_color = _palette()["gold"]
		tm.metallic = 0.5
		tm.roughness = 0.45
		for side in [-1.0, 1.0]:
			for horizontal in [true, false]:
				var part := MeshInstance3D.new()
				var tbox := BoxMesh.new()
				var width := GameConfig.STADIUM_TRIM_WIDTH
				tbox.size = Vector3(outer_x * 2.0 + 0.62, 0.035, width) if horizontal else Vector3(width, 0.035, outer_z * 2.0 + 0.62)
				part.mesh = tbox
				part.position = Vector3(0.0, 0.005, side * (outer_z + 0.29)) if horizontal else Vector3(side * (outer_x + 0.29), 0.005, 0.0)
				part.material_override = tm
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				trim.add_child(part)
		add_child(trim)
	_build_bowl()

	# Flat lower floor as a safety net under the bowl and for the outer corners.
	var floor_body := StaticBody3D.new()
	floor_body.name = "FloorCollider"
	var floor_cs := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(outer_x * 2.0, 0.06, outer_z * 2.0)
	floor_cs.shape = floor_box
	floor_body.position = Vector3(0.0, -0.03, 0.0)
	floor_body.physics_material_override = _mat_bounce(0.0, 0.05)
	floor_body.add_child(floor_cs)
	add_child(floor_body)

func _bowl_radii() -> Array:
	# Fracciones del radio de borde (1.0 = borde del cuenco). Así la misma
	# malla sirve para círculo, squircle, óvalo y octágono.
	var out: Array = []
	var r := 0.0
	out.append(0.0)
	var br := maxf(battle_radius, 0.001)
	var steps := [
		{"to": (TORNADO_RADIUS - 0.30) / br, "step": 0.12 / br},
		{"to": lane_inner_radius / br, "step": 0.04 / br},
		{"to": 1.0, "step": 0.08 / br},
		{"to": (wall_radius + 0.16) / br, "step": 0.10 / br},
	]
	for s in steps:
		var target := float(s["to"])
		var step := float(s["step"])
		while r + 0.0001 < target:
			r = minf(r + step, target)
			out.append(snappedf(r, 0.0001))
	return out

func _add_bowl_tri(tris: PackedVector3Array, st: SurfaceTool, p: Vector3, q: Vector3, r: Vector3) -> void:
	# Godot's front faces are clockwise seen from the front, so the right-hand
	# normal of a front-facing floor triangle points DOWN (negative y). Flip
	# any triangle whose right-hand normal points up: its front would face
	# down and the bowl would be culled from above.
	if (q - p).cross(r - p).y > 0.0:
		var tmp := q
		q = r
		r = tmp
	for v in [p, q, r]:
		tris.append(v)
		st.add_vertex(v)

## Real bowl surface: visual mesh + concave collision shape.
func _build_bowl() -> void:
	var radii := _bowl_radii()
	var seg := segments
	var tris := PackedVector3Array()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i in radii.size():
		var frac := float(radii[i])
		var pts: Array = []
		for j in seg:
			var a := TAU * float(j) / float(seg)
			var rr := frac * boundary_radius(a)
			var y := floor_height(rr, cos(a), sin(a))
			pts.append(Vector3(cos(a) * rr, y, sin(a) * rr))
		rings.append(pts)

	var center := Vector3(0.0, floor_height(0.0), 0.0)
	for j in seg:
		var p0: Vector3 = rings[0][j]
		var p1: Vector3 = rings[0][(j + 1) % seg]
		_add_bowl_tri(tris, st, center, p0, p1)
	for i in range(rings.size() - 1):
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		for j in seg:
			var j2 := (j + 1) % seg
			var a0: Vector3 = ra[j]
			var a1: Vector3 = ra[j2]
			var b0: Vector3 = rb[j]
			var b1: Vector3 = rb[j2]
			_add_bowl_tri(tris, st, a0, b0, b1)
			_add_bowl_tri(tris, st, a0, b1, a1)
	st.generate_normals()

	var mi := MeshInstance3D.new()
	mi.name = "BowlVisual"
	mi.mesh = st.commit()
	mi.material_override = _mat_floor()
	add_child(mi)

	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(tris)
	shape.backface_collision = true
	var body := StaticBody3D.new()
	body.name = "BowlCollider"
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	body.physics_material_override = _mat_bounce(0.0, 0.05)
	add_child(body)

func _build_center_mark() -> void:
	# Dark centre medallion; the gold boss is a flat disc at floor level,
	# not a raised cylinder. The centre must not read as an elevated platform.
	var plate := MeshInstance3D.new()
	plate.name = "CenterPlate"
	var disc := CylinderMesh.new()
	disc.top_radius = 0.62
	disc.bottom_radius = 0.62
	disc.height = 0.008
	disc.radial_segments = 64
	plate.mesh = disc
	# El centro queda plano: la placa se integra en el suelo, no sobresale.
	plate.position = Vector3(0.0, floor_height(0.0) - 0.006, 0.0)
	plate.material_override = _mat_ring()
	add_child(plate)

	# Gold centre, restored but flush with the floor (2 mm thick, sunk 1 mm).
	var mark := MeshInstance3D.new()
	mark.name = "CenterMark"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.22
	cyl.height = 0.006
	cyl.radial_segments = 48
	mark.mesh = cyl
	mark.position = Vector3(0.0, floor_height(0.0), 0.0)
	mark.material_override = _mat_gold()
	add_child(mark)


func _build_walls() -> void:
	var walls := Node3D.new()
	walls.name = "Walls"
	add_child(walls)
	var mat := _mat_wall()
	var arc := TAU / float(segments)
	for i in segments:
		var a := TAU * float(i) / float(segments)
		var p0 := _boundary_point(a - arc * 0.5)
		var p1 := _boundary_point(a + arc * 0.5)
		var dir := Vector2(cos(a), sin(a))
		var mid := (p0 + p1) * 0.5 + dir * (wall_thickness * 0.5)
		var t := p1 - p0
		var length := maxf(t.length(), 0.04)
		var yaw := atan2(t.x, t.y)
		var gap := _in_gap(a, xtreme_gap) or _in_gap(a, over_right_gap) or _in_gap(a, over_left_gap) or _in_gap(a, back_gap)
		var rim := rim_height(cos(a), sin(a))
		var h := 0.04 if gap else wall_height
		var base_y := (rim - 0.02) if gap else (rim - 0.12)
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(wall_thickness, h, length + 0.03)
		cs.shape = box
		body.position = Vector3(mid.x, base_y + h * 0.5, mid.y)
		body.rotation.y = yaw
		body.physics_material_override = _mat_bounce(0.0, 0.45)
		body.add_child(cs)
		walls.add_child(body)

		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = box.size
		mi.mesh = mesh
		mi.position = body.position
		mi.rotation = body.rotation
		mi.material_override = mat
		walls.add_child(mi)

func _build_outer_walls() -> void:
	var walls := Node3D.new()
	walls.name = "OuterWalls"
	add_child(walls)
	var mat := _mat_outer()
	var guard_mat := StandardMaterial3D.new()
	guard_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	guard_mat.albedo_color = Color(0.65, 0.82, 0.98, 0.018)
	guard_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var t := wall_thickness
	var h := wall_height
	var specs := [
		{"pos": Vector3(0.0, h * 0.5, outer_z + t * 0.5), "size": Vector3(outer_x * 2.0 + t * 2.0, h, t)},
		{"pos": Vector3(0.0, h * 0.5, -outer_z - t * 0.5), "size": Vector3(outer_x * 2.0 + t * 2.0, h, t)},
		{"pos": Vector3(outer_x + t * 0.5, h * 0.5, 0.0), "size": Vector3(t, h, outer_z * 2.0)},
		{"pos": Vector3(-outer_x - t * 0.5, h * 0.5, 0.0), "size": Vector3(t, h, outer_z * 2.0)},
	]
	for spec in specs:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(spec.size.x, maxf(outer_guard_height, h), spec.size.z)
		cs.shape = box
		body.position = spec.pos
		body.position.y = box.size.y * 0.5
		body.physics_material_override = _mat_bounce(0.0, 0.6)
		body.add_child(cs)
		walls.add_child(body)

		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = spec.size
		mi.mesh = mesh
		mi.position = spec.pos
		mi.material_override = mat
		walls.add_child(mi)

		if outer_guard_height > h:
			var guard := MeshInstance3D.new()
			var panel := BoxMesh.new()
			panel.size = Vector3(box.size.x, outer_guard_height - h, box.size.z)
			guard.mesh = panel
			guard.position = spec.pos
			guard.position.y = h + panel.size.y * 0.5
			guard.material_override = guard_mat
			guard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			walls.add_child(guard)

func _build_xtreme_lines() -> void:
	var lines := Node3D.new()
	lines.name = "XtremeLines"
	add_child(lines)
	# The Xtreme Line runs along the two curved sides of the arena (away from
	# the exit side), where orbiting tops actually slide. Rides the real
	# boundary so the rails follow oval / squircle / octagon shapes.
	var ranges := [[PI * 0.5 - 0.65, PI * 0.5 + 0.65], [-PI * 0.5 - 0.65, -PI * 0.5 + 0.65]]
	var rail_mat := _mat_xtreme_dark()
	var teeth_mat := _mat_gold()

	for range_def in ranges:
		var start := float(range_def[0])
		var end := float(range_def[1])
		var count := 12
		for i in count:
			var a0: float = lerp(start, end, float(i) / float(count))
			var a1: float = lerp(start, end, float(i + 1) / float(count))
			var mid: float = (a0 + a1) * 0.5
			var scale: float = boundary_radius(mid) / maxf(battle_radius, 0.001)
			var rail_r := 2.15 * scale
			var length: float = (a1 - a0) * rail_r
			var yaw := _tangent_yaw(mid)
			var dir := Vector2(cos(mid), sin(mid))

			var rail := MeshInstance3D.new()
			var rail_box := BoxMesh.new()
			rail_box.size = Vector3(0.05, 0.02, length)
			rail.mesh = rail_box
			var rail_surface := floor_height(rail_r, cos(mid), sin(mid))
			rail.position = Vector3(dir.x * rail_r, rail_surface + 0.022, dir.y * rail_r)
			rail.rotation.y = yaw
			rail.material_override = rail_mat
			lines.add_child(rail)

			if is_official:
				# Cremallera del estadio oficial: dientes dorados junto al raíl.
				for f in [0.25, 0.75]:
					var ta: float = lerp(a0, a1, f)
					var tr: float = 2.15 * boundary_radius(ta) / maxf(battle_radius, 0.001)
					var tooth := MeshInstance3D.new()
					var tbox := BoxMesh.new()
					tbox.size = Vector3(0.11, 0.035, 0.045)
					tooth.mesh = tbox
					var ts := floor_height(tr, cos(ta), sin(ta))
					tooth.position = Vector3(cos(ta) * tr, ts + 0.032, sin(ta) * tr)
					tooth.rotation.y = _tangent_yaw(ta)
					tooth.material_override = teeth_mat
					lines.add_child(tooth)

			var area := Area3D.new()
			var cs := CollisionShape3D.new()
			var trigger := BoxShape3D.new()
			var band_center := 1.95 * scale
			var band_width := 0.85 * scale
			trigger.size = Vector3(band_width, 0.70, length + 0.04)
			cs.shape = trigger
			var band_surface := floor_height(band_center, cos(mid), sin(mid))
			area.position = Vector3(dir.x * band_center, band_surface + 0.25, dir.y * band_center)
			area.rotation.y = yaw
			# Beys live on layers 2 (P1) and 4 (P2); the default mask 1 never
			# saw them, so the X-Dash rail stayed inert.
			area.collision_layer = 0
			area.collision_mask = 2 | 4
			area.monitoring = true
			area.add_child(cs)
			area.body_entered.connect(_on_xtreme_body)
			lines.add_child(area)

			var rail_body := StaticBody3D.new()
			var rail_cs := CollisionShape3D.new()
			var rail_col_box := BoxShape3D.new()
			rail_col_box.size = Vector3(0.08, 0.04, length + 0.04)
			rail_cs.shape = rail_col_box
			rail_body.position = Vector3(dir.x * rail_r, rail_surface + 0.02, dir.y * rail_r)
			rail_body.rotation.y = yaw
			rail_body.physics_material_override = _mat_bounce(0.0, 0.6)
			rail_body.add_child(rail_cs)
			lines.add_child(rail_body)

## The bey owns the X-Dash rules (spin, angle, cooldown in battle time), so
## the rail only reports the contact.
func _on_xtreme_body(body: Node) -> void:
	var rb := body as RigidBody3D
	if rb == null or not rb.has_method("xtreme_boost"):
		return
	rb.xtreme_boost()

func _build_pocket_markers() -> void:
	var markers := Node3D.new()
	markers.name = "ZoneMarkers"
	add_child(markers)
	_zone_marker(markers, 0.25, xtreme_zone_len, _mat_xtreme(), 0.0, "XTREEME")
	_zone_marker(markers, 0.20, over_zone_len, _mat_over(), over_center_angle, "OVER")
	_zone_marker(markers, 0.20, over_zone_len, _mat_over(), -over_center_angle, "OVER")
	if back_gap.size() >= 2:
		_zone_marker(markers, 0.20, over_zone_len, _mat_over(), PI, "OVER")

func _zone_marker(parent: Node, radial_size: float, tangential_size: float, mat: Material, angle: float, finish: String) -> void:
	var center_radius := wall_center_radius(angle) + 0.12
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(radial_size, 0.012, tangential_size)
	mi.mesh = box
	mi.position = Vector3(cos(angle) * center_radius, 0.012, sin(angle) * center_radius)
	mi.rotation.y = _tangent_yaw(angle)
	mi.material_override = mat
	parent.add_child(mi)

func get_zone_at(x: float, z: float) -> int:
	var flat := Vector2(x, z)
	var theta := atan2(z, x)
	if flat.length() <= boundary_radius(theta) + 0.03:
		return Zone.NONE
	if absf(x) > outer_x - 0.06 or absf(z) > outer_z - 0.06:
		return Zone.OUT
	var a := wrapf(theta, -PI, PI)
	if _in_gap(a, xtreme_gap):
		return Zone.XTREEME
	if _in_gap(a, over_right_gap) or _in_gap(a, over_left_gap) or _in_gap(a, back_gap):
		return Zone.OVER
	# Anywhere else outside the bowl is out of the arena (cleared the wall):
	# no dead spots between the exits.
	return Zone.OUT

func _in_gap(a: float, gap: Array) -> bool:
	if gap.size() < 2:
		return false
	var angle := wrapf(a, -PI, PI)
	var lo := float(gap[0])
	var hi := float(gap[1])
	if lo > hi:
		# R35: hueco que cruza +-PI (la cuarta salida del Beystadium).
		return angle >= lo or angle <= hi
	return angle >= lo and angle <= hi

func _palette() -> Dictionary:
	return THEMES[clampi(theme, 0, THEMES.size() - 1)]

## Texturas de detalle (R20) generadas una sola vez por proceso: grano de
## albedo (0,78..1,0), mapa de normales y rugosidad. Se aplican en triplanar,
## así no hacen falta coordenadas UV en la malla del cuenco.
static var _detail_cache: Dictionary = {}

static func clear_detail_cache() -> void:
	_detail_cache.clear()

static func detail_textures() -> Dictionary:
	if not _detail_cache.is_empty():
		return _detail_cache
	var size := 128
	var blotch := FastNoiseLite.new()
	blotch.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	blotch.frequency = 0.075
	blotch.fractal_octaves = 4
	var broad := blotch.get_image(size, size)
	var grain := FastNoiseLite.new()
	grain.noise_type = FastNoiseLite.TYPE_SIMPLEX
	grain.frequency = 0.62
	grain.fractal_octaves = 2
	var fine := grain.get_image(size, size)
	var albedo := Image.create(size, size, false, Image.FORMAT_RGB8)
	var rough := Image.create(size, size, false, Image.FORMAT_RGB8)
	var height := PackedFloat32Array()
	height.resize(size * size)
	for y in size:
		for x in size:
			var b: float = broad.get_pixel(x, y).r
			var g: float = fine.get_pixel(x, y).r
			# R32: contraste bajo. El grano fuerte se leia como hormigon
			# aspero; el plastico inyectado solo tiene una variacion minima.
			var lum := clampf(0.975 + (b - 0.5) * 0.035 + (g - 0.5) * 0.025, 0.93, 1.0)
			albedo.set_pixel(x, y, Color(lum, lum, lum))
			height[y * size + x] = b * 0.65 + g * 0.35
			var rv := clampf(0.62 + (g - 0.5) * 0.14, 0.0, 1.0)
			rough.set_pixel(x, y, Color(rv, rv, rv))
	var normal := Image.create(size, size, false, Image.FORMAT_RGB8)
	var strength := 0.55
	for y in size:
		for x in size:
			var hl := height[y * size + ((x - 1 + size) % size)]
			var hr := height[y * size + ((x + 1) % size)]
			var hu := height[((y - 1 + size) % size) * size + x]
			var hd := height[((y + 1) % size) * size + x]
			var nx := (hl - hr) * strength
			var ny := (hu - hd) * strength
			var nz := 1.0
			var inv := 1.0 / sqrt(nx * nx + ny * ny + nz * nz)
			normal.set_pixel(x, y, Color(0.5 + 0.5 * nx * inv, 0.5 + 0.5 * ny * inv, 0.5 + 0.5 * nz * inv))
	_detail_cache = {
		"albedo": ImageTexture.create_from_image(albedo),
		"normal": ImageTexture.create_from_image(normal),
		"rough": ImageTexture.create_from_image(rough),
	}
	return _detail_cache

## Aplica el grano al material: albedo, normales y rugosidad en triplanar.
func _apply_detail(m: StandardMaterial3D, uv_scale: float, n_scale: float, uses_rough: bool = true) -> void:
	var d := detail_textures()
	m.albedo_texture = d["albedo"]
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	m.normal_enabled = true
	m.normal_texture = d["normal"]
	m.normal_scale = n_scale
	if uses_rough:
		m.roughness_texture = d["rough"]

## Brillo ligeramente compensado para que el grano no apague el color del tema.
func _tinted(c: Color, k: float = 1.06) -> Color:
	return Color(minf(c.r * k, 1.0), minf(c.g * k, 1.0), minf(c.b * k, 1.0), c.a)

func _mat_dark() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _tinted(_palette()["base"])
	m.roughness = 0.72
	m.clearcoat_enabled = true
	m.clearcoat = 0.30
	m.clearcoat_roughness = 0.28
	_apply_detail(m, 0.30, 0.08, false)
	return m

func _mat_floor() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _tinted(_palette()["floor"])
	# Evita el reflejo especular blanco que aparecía al mirar desde el lado de P1.
	# R32: plastico liso con barniz, como el estadio real. Antes el grano
	# (uv 0,26 / normal 0,34) se leia como una losa de hormigon.
	m.roughness = 0.74
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.clearcoat_enabled = false
	_apply_detail(m, 0.40, 0.10, true)
	return m

func _mat_wall() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _tinted(_palette()["wall"])
	m.roughness = 0.55
	m.metallic = 0.0
	m.metallic_specular = 0.24
	m.clearcoat_enabled = true
	m.clearcoat = 0.20
	m.clearcoat_roughness = 0.40
	_apply_detail(m, 0.42, 0.09, true)
	return m

func _mat_outer() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _tinted(_palette()["outer"])
	m.roughness = 0.70
	_apply_detail(m, 0.26, 0.07, true)
	return m

func _mat_gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _palette()["gold"]
	m.metallic = 0.65
	m.roughness = 0.28
	return m

func _mat_ridge() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _palette()["gold"]
	m.metallic = 0.55
	m.roughness = 0.30
	return m

func _mat_xtreme() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var xcol: Color = _palette()["x"]
	m.albedo_color = xcol
	m.roughness = 0.35
	m.emission_enabled = true
	m.emission = xcol
	m.emission_energy_multiplier = 1.8
	return m

func _mat_xtreme_dark() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var xcol: Color = _palette()["x"]
	m.albedo_color = Color(xcol.r * 0.45, xcol.g * 0.45, xcol.b * 0.55)
	m.roughness = 0.45
	return m

func _mat_over() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var ocol: Color = _palette()["over"]
	m.albedo_color = ocol
	m.roughness = 0.45
	m.emission_enabled = true
	m.emission = ocol
	m.emission_energy_multiplier = 1.2
	return m

func _mat_ring() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _palette()["ring"]
	m.roughness = 0.45
	return m

## Painted ring that follows the bowl surface (decal ribbon).
func _bowl_ring(radius: float, width: float, mat: Material, lift: float = 0.006) -> MeshInstance3D:
	var seg := 96
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var br := maxf(battle_radius, 0.001)
	var u_in := (radius - width * 0.5) / br
	var u_out := (radius + width * 0.5) / br
	for i in seg:
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var rr_in := u_in * boundary_radius(a0)
		var rr_out := u_out * boundary_radius(a0)
		var rr_in1 := u_in * boundary_radius(a1)
		var rr_out1 := u_out * boundary_radius(a1)
		var pts := [
			_bowl_pt(rr_in, a0, lift), _bowl_pt(rr_out, a0, lift), _bowl_pt(rr_out1, a1, lift),
			_bowl_pt(rr_in, a0, lift), _bowl_pt(rr_out1, a1, lift), _bowl_pt(rr_in1, a1, lift),
		]
		for q in pts:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)
	return mi

func _bowl_pt(r: float, a: float, lift: float) -> Vector3:
	var x := cos(a) * r
	var z := sin(a) * r
	return Vector3(x, surface_height_at(x, z) + lift, z)

func _rim_pt_offset(offset: float, a: float, lift: float) -> Vector3:
	var r := wall_center_radius(a) + offset
	var y := rim_height(cos(a), sin(a)) + lift
	return Vector3(cos(a) * r, y, sin(a) * r)

## Rubber cap ribbon that sits on top of the rim wall (follows the rim).
func _rim_ribbon(radius: float, width: float, lift: float, mat: Material) -> void:
	var seg := 96
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var off_in := -width * 0.5
	var off_out := width * 0.5
	for i in seg:
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var pts := [
			_rim_pt_offset(off_in, a0, lift), _rim_pt_offset(off_out, a0, lift), _rim_pt_offset(off_out, a1, lift),
			_rim_pt_offset(off_in, a0, lift), _rim_pt_offset(off_out, a1, lift), _rim_pt_offset(off_in, a1, lift),
		]
		for q in pts:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)

## Borde superior del estadio: plastico liso claro, como el original.
func _mat_rim_cap() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _palette()["rim"]
	m.roughness = 0.38
	return m

func _build_floor_details() -> void:
	# Tapa lisa del borde: el original es plastico, no un neumatico negro.
	_rim_ribbon(wall_radius, wall_thickness + 0.02, wall_height - 0.11, _mat_rim_cap())
	# Dark ground plate under the stadium for depth.
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 11.0
	disc.bottom_radius = 11.0
	disc.height = 0.04
	disc.radial_segments = 48
	ground.mesh = disc
	ground.position = Vector3(0.0, -0.09, 0.0)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = _palette()["base"]
	gm.roughness = 0.95
	ground.material_override = gm
	add_child(ground)

	# Pintura minima, como la pista original: solo el centro y la linea Xtreme.
	_bowl_ring(lane_inner_radius - 0.03, 0.030, _mat_gold())
	_bowl_ring(battle_radius - 0.07, 0.045, _mat_xtreme())

	if is_hyperion:
		# Anillo de aceleracion en el carril y luces LED en el muro exterior.
		var ring_r := lane_inner_radius + 0.72
		var am := StandardMaterial3D.new()
		am.albedo_color = _palette()["x"]
		am.emission_enabled = true
		am.emission = _palette()["x"]
		am.emission_energy_multiplier = 1.6
		am.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var accel := _bowl_ring(ring_r, 0.12, am, 0.01)
		accel.name = "HyperionAccelRing"
		accel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in 12:
			var a := TAU * float(i) / 12.0
			var r := boundary_radius(a) + wall_thickness * 0.75
			var strip := MeshInstance3D.new()
			strip.name = "HyperionLED_%d" % i
			var box := BoxMesh.new()
			box.size = Vector3(0.10, wall_height * 0.9, 0.55)
			strip.mesh = box
			strip.position = Vector3(cos(a) * r, wall_height * 0.45, sin(a) * r)
			strip.rotation.y = _tangent_yaw(a)
			var sm := StandardMaterial3D.new()
			sm.albedo_color = _palette()["gold"]
			sm.emission_enabled = true
			sm.emission = _palette()["gold"]
			sm.emission_energy_multiplier = 1.4
			sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			strip.material_override = sm
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(strip)

	# Two rim fill lights (warm + cool) so the bowl reads with depth.
	var warm := OmniLight3D.new()
	warm.position = Vector3(-3.6, 3.4, 3.4)
	warm.light_color = _palette()["warm"]
	warm.light_energy = 1.8
	warm.omni_range = 10.0
	add_child(warm)
	var cool := OmniLight3D.new()
	cool.position = Vector3(3.8, 3.0, -3.2)
	cool.light_color = _palette()["cool"]
	cool.light_energy = 1.6
	cool.omni_range = 10.0
	add_child(cool)
