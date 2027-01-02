extends Node3D

const Rules = preload("res://scripts/rules.gd")
const Config = preload("res://scripts/config.gd")
const GamepadInput = preload("res://scripts/gamepad_input.gd")
const BattleMeterView = preload("res://ui/battle_meter.gd")
const StadiumDefs = preload("res://scripts/stadium.gd")
const SplashScreen = preload("res://ui/splash_screen.gd")
const ScoreBoardCanvas = preload("res://ui/score_board.gd")
const BladePreview = preload("res://ui/blade_preview.gd")

enum State { SELECT, READY_P1, READY_P2, LAUNCH, BATTLE, RESULT }

@onready var p1 = $BeybladeP1
@onready var p2 = $BeybladeP2
@onready var p1_select: OptionButton = $UI/Panel/VBox/P1Row/P1Select
@onready var p2_select: OptionButton = $UI/Panel/VBox/P2Row/P2Select
@onready var mode_select: OptionButton = $UI/Panel/VBox/ModeRow/ModeSelect
@onready var status_label: Label = $UI/Panel/VBox/Status
@onready var score_hud: Label = $UI/HUD/ScorePanel/ScoreHUD
@onready var stadium_node = $Stadium
@onready var power_bar: ProgressBar = $UI/Panel/VBox/PowerBar
@onready var p1_bar: ProgressBar = $UI/HUD/P1Block/P1Bar
@onready var p2_bar: ProgressBar = $UI/HUD/P2Block/P2Bar
@onready var p1_burst_bar: ProgressBar = $UI/HUD/P1Block/P1BurstBar
@onready var p2_burst_bar: ProgressBar = $UI/HUD/P2Block/P2BurstBar
@onready var p1_name_label: Label = $UI/HUD/P1Block/P1Name
@onready var p2_name_label: Label = $UI/HUD/P2Block/P2Name
@onready var p1_type_label: Label = $UI/HUD/P1Block/P1Type
@onready var p2_type_label: Label = $UI/HUD/P2Block/P2Type
@onready var p1_info: Label = $UI/Panel/VBox/P1Info
@onready var p2_info: Label = $UI/Panel/VBox/P2Info
@onready var hint_label: Label = $UI/HUD/Hint
@onready var result_label: Label = $UI/HUD/ResultLabel
@onready var winner_label: Label = $UI/HUD/WinnerLabel
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var camera_rig = $CameraRig

var p1_preview
var p2_preview
var previews_root: CenterContainer

## Catálogo de blades: estadísticas y piezas aplicadas a la simulación del
## prototipo. Las fichas describen sus rasgos de juego, no certifican datos
## oficiales ni una reproducción física exacta de cada producto.
var models := [
	{
		"name": "Sol Eclipse D 5-70 TK", "type": "EQUILIBRIO", "atk": 47, "def": 33, "sta": 20,
		"bit": "TK", "mass_g": 32.0, "recoil": 0.5, "ratchet": 5, "spin": 1,
		"luck": 62, "trick": "Eclipse Total", "trick_kind": "dash", "trick_chance": 0.12,
		"pro": "Doble hoja (Upper / Smash) y 8 modos: se adapta a cualquier rival.",
		"con": "Pesa poco (32 g) y no gana en ninguna estadística.",
		"path": "res://assets/models/beyblade_x_-_sol_eclipse_d_5-70_tk.glb", "scale": 1.0,
		"thumb": "res://ui/blades/sol_eclipse.png",
	},
	{
		"name": "Drake Brave G 4-70 I", "type": "ATAQUE", "atk": 82, "def": 24, "sta": 19,
		"bit": "I", "mass_g": 53.0, "recoil": 0.75, "ratchet": 4, "spin": 1,
		"luck": 48, "trick": "Golpe Demoledor", "trick_kind": "smash", "trick_chance": 0.16,
		"pro": "Ataque más pesado (53 g). Golpes altos y X-Dash rápido.",
		"con": "Poco giro: si el primer choque falla, pierde. Cae en picado si se lanza plano.",
		"path": "res://assets/models/beyblade-x-drake-brave-g-4-70-i/source/dake brave rig.glb", "scale": 1.0,
		"thumb": "res://ui/blades/drake_brave.png",
	},
	{
		"name": "Hells Scythe 4-60 T", "type": "EQUILIBRIO", "atk": 35, "def": 40, "sta": 40,
		"bit": "T", "mass_g": 45.0, "recoil": 0.85, "ratchet": 4, "spin": 1,
		"luck": 55, "trick": "Guadaña Doble", "trick_kind": "drain", "trick_chance": 0.13,
		"pro": "Cuatro hojas de golpe y buen giro para un tipo mixto.",
		"con": "No destaca en nada: pierde contra especialistas en su terreno.",
		"path": "res://assets/models/beyblade-x-hells-scythe-4-60-t/source/hells scthe armature.glb", "scale": 1.0,
		"thumb": "res://ui/blades/hells_scythe.png",
	},
	{
		"name": "Knight Shield 3-80 N", "type": "DEFENSA", "atk": 20, "def": 55, "sta": 25,
		"bit": "N", "mass_g": 44.0, "recoil": 0.2, "ratchet": 3, "spin": 1,
		"luck": 45, "trick": "Muro de Acero", "trick_kind": "guard", "trick_chance": 0.15,
		"pro": "Absorbe impactos y contraataca. Aguanta mejor la salida.",
		"con": "Ataque bajo y giro corto: si no contraataca, se queda sin puntos.",
		"path": "res://assets/models/beyblade-x-knight-shield-3-80-n/source/knight shield sfab.glb", "scale": 1.0,
		"thumb": "res://ui/blades/knight_shield.png",
	},
	{
		"name": "Unicorn Delta PO 3-60 GU", "type": "EQUILIBRIO", "atk": 15, "def": 15, "sta": 10,
		"bit": "GU", "mass_g": 37.4, "recoil": 0.5, "ratchet": 3, "spin": 1,
		"luck": 58, "trick": "Embestida Delta", "trick_kind": "smash", "trick_chance": 0.13,
		"pro": "Hoja asimétrica: un punto de ataque fuerte y buen desvío.",
		"con": "Necesita puntería: si no pega con el punto fuerte, no hace daño.",
		"path": "res://assets/models/beyblade-x-unicorn-delta-po-3-60-gu/source/unicorn delta rig join.glb", "scale": 1.0,
		"thumb": "res://ui/blades/unicorn_delta.png",
	},
	{
		"name": "Genesis Valtryek", "type": "ATAQUE", "atk": 70, "def": 30, "sta": 35,
		"bit": "I", "mass_g": 47.0, "recoil": 0.65, "ratchet": 4, "spin": 1,
		"luck": 60, "trick": "Turbo Valtryek", "trick_kind": "dash", "trick_chance": 0.13,
		"pro": "Clásico de Burst: embestida veloz y buen empuje.",
		"con": "Poco peso y defensa justa: sufre contra ataques pesados.",
		"path": "res://assets/models/genesis_valtryek_v3_beyblade_burst.glb", "scale": 1.0,
		"thumb": "res://ui/blades/genesis_valtryek.png",
	},
	{
		"name": "Victory Valkyrie", "tilt": Vector3(-90, 0, 0), "type": "EQUILIBRIO", "atk": 65, "def": 35, "sta": 40,
		"bit": "F", "mass_g": 46.0, "recoil": 0.55, "ratchet": 4, "spin": 1,
		"luck": 65, "trick": "Ala de Valquiria", "trick_kind": "guard", "trick_chance": 0.14,
		"pro": "Ala ligera que esquiva y aguanta el choque.",
		"con": "No destaca en ninguna estadística concreta.",
		"path": "res://assets/models/victory_valkyrie_legacy_evolution_2nd_remaster.glb", "scale": 1.0,
		"thumb": "res://ui/blades/victory_valkyrie.png",
	},
	{
		"name": "Gravity Destroyer", "type": "DEFENSA", "atk": 50, "def": 65, "sta": 55,
		"bit": "B", "mass_g": 58.0, "recoil": 0.25, "ratchet": 4, "spin": 1,
		"luck": 45, "trick": "Gravedad Cero", "trick_kind": "drain", "trick_chance": 0.12,
		"pro": "Metal pesado de Metal Masters: absorbe y roba giro.",
		"con": "Lento al atacar; depende de desgastar al rival.",
		"path": "res://assets/models/gravity_destroyer_-_beyblade_metal_masters.glb", "scale": 1.0,
		"thumb": "res://ui/blades/gravity_destroyer.png",
	},
	{
		"name": "Dran Sword 3-60 F", "type": "ATAQUE", "atk": 80, "def": 30, "sta": 25,
		"bit": "F", "mass_g": 52.0, "recoil": 0.70, "ratchet": 3, "spin": 1,
		"luck": 55, "trick": "Corte Dragón", "trick_kind": "smash", "trick_chance": 0.16,
		"pro": "Hoja de ataque oficial de Beyblade X: golpes directos y potentes.",
		"con": "Giro corto; si no conecta pronto, se apaga.",
		"path": "res://assets/models/beyblade_x_-_dran_sword_3-60_f.glb", "scale": 1.0,
		"thumb": "res://ui/blades/dran_sword.png",
	},
	{
		"name": "Wizard Arrow 4-80 B", "type": "DEFENSA", "atk": 40, "def": 58, "sta": 42,
		"bit": "B", "mass_g": 51.0, "recoil": 0.30, "ratchet": 4, "spin": 1,
		"luck": 66, "trick": "Flecha Mágica", "trick_kind": "guard", "trick_chance": 0.14,
		"pro": "Defensa estable con punta Ball: aguanta y contraataca.",
		"con": "Ataque bajo; necesita que el rival se desgaste.",
		"path": "res://assets/models/beyblade_x_-_wizard_arrow_4-80_b.glb", "scale": 1.0,
		"thumb": "res://ui/blades/wizard_arrow.png",
	},
	{
		"name": "Galaxy Pegasus", "type": "ATAQUE", "atk": 85, "def": 28, "sta": 38,
		"bit": "R", "mass_g": 54.0, "recoil": 0.70, "ratchet": 4, "spin": 1,
		"luck": 70, "trick": "Estrella Fugaz", "trick_kind": "smash", "trick_chance": 0.15,
		"pro": "El atacante más explosivo: golpes altos y mucha suerte.",
		"con": "Defensa frágil; un mal choque lo deja expuesto.",
		"path": "res://assets/models/galaxy_pegasus_beyblade_burts.glb", "scale": 1.0,
		"thumb": "res://ui/blades/galaxy_pegasus.png",
	},
	{
		"name": "Spear Dulluhan", "tilt": Vector3(-90, 0, 0), "type": "EQUILIBRIO", "atk": 55, "def": 45, "sta": 55,
		"bit": "T", "mass_g": 49.0, "recoil": 0.45, "ratchet": 4, "spin": 1,
		"luck": 55, "trick": "Lanza Fantasma", "trick_kind": "ghost", "trick_chance": 0.13,
		"pro": "Lanza y buen giro: se escabulle y aguanta el ritmo.",
		"con": "Sin picos: rinde bien pero no domina ninguna faceta.",
		"path": "res://assets/models/spear_dulluhan_boost_grip_db.glb", "scale": 1.0,
		"thumb": "res://ui/blades/spear_dulluhan.png",
	},
	{
		"name": "Treacherous Giratina", "tilt": Vector3(-90, 0, 0), "type": "EQUILIBRIO", "atk": 62, "def": 40, "sta": 48,
		"bit": "A", "mass_g": 50.0, "recoil": 0.50, "ratchet": 3, "spin": 1,
		"luck": 40, "trick": "Giro Maldito", "trick_kind": "drain", "trick_chance": 0.14,
		"pro": "Engranaje Accel: X-Dash rápido y robo de giro.",
		"con": "Suerte baja y ratchet de 3: más fácil de hacer burst.",
		"path": "res://assets/models/treacherous_girantina_destroy_3a.glb", "scale": 1.0,
		"thumb": "res://ui/blades/treacherous_giratina.png",
	},
	{
		"name": "Vulcan Horuses 145D", "type": "ATAQUE", "atk": 78, "def": 35, "sta": 32,
		"bit": "F", "mass_g": 55.0, "recoil": 0.75, "ratchet": 4, "spin": 1,
		"luck": 50, "trick": "Cañón Vulcan", "trick_kind": "smash", "trick_chance": 0.15,
		"pro": "Peso y pegada de Metal Fight: empuja fuera del círculo.",
		"con": "Giro medio; los defensas lo frenan.",
		"path": "res://assets/models/vulcan_horuses_145d.glb", "scale": 1.0,
		"thumb": "res://ui/blades/vulcan_horuses.png",
	},
	{
		"name": "War Cthulhu", "tilt": Vector3(-90, 0, 0), "type": "DEFENSA", "atk": 68, "def": 55, "sta": 45,
		"bit": "N", "mass_g": 60.0, "recoil": 0.30, "ratchet": 5, "spin": 1,
		"luck": 45, "trick": "Abismo", "trick_kind": "drain", "trick_chance": 0.13,
		"pro": "El más pesado (60 g) con 5 dientes: casi imposible de romper.",
		"con": "Poco giro para su peso y suerte discreta.",
		"path": "res://assets/models/war_cthulhu.glb", "scale": 1.0,
		"thumb": "res://ui/blades/war_cthulhu.png",
	},
	{
		"name": "Flame Byxis", "type": "RESISTENCIA", "atk": 52, "def": 50, "sta": 58,
		"bit": "T", "mass_g": 51.0, "recoil": 0.35, "ratchet": 4, "spin": 1,
		"luck": 52, "trick": "Brújula Infernal", "trick_kind": "dash", "trick_chance": 0.12,
		"pro": "Resistencia de Metal Fusion: gira mucho y busca el carril.",
		"con": "Ataque moderado; le cuesta cerrar rondas.",
		"path": "res://assets/models/beyblade_metalfusion_flame_byxis.glb", "scale": 1.0,
		"thumb": "res://ui/blades/flame_byxis.png",
	},
	# R36: blade REAL de Beyblade X, modelada en codigo y horneada a .scn.
	{
		"name": "Phoenix Wing 9-60 GF", "type": "ATAQUE", "atk": 84, "def": 28, "sta": 34,
		"bit": "GF", "mass_g": 38.0, "recoil": 0.66, "ratchet": 9, "spin": 1,
		"luck": 62, "trick": "Vuelo Fenix", "trick_kind": "smash", "trick_chance": 0.17,
		"pro": "Tres alas de metal y Gear Flat: el golpe mas fuerte del juego.",
		"con": "Trinquete 9 y poca defensa: un choque mal dado la rompe.",
		"path": "res://assets/models/phoenix_wing.scn", "scale": 1.0,
		"thumb": "res://ui/blades/phoenix_wing.png",
	},
]
var state: State = State.SELECT
## Per-player charge state: in 1P only P1 charges, in 2P both charge at once.
var p1_charging: bool = false
var p1_charge_time: float = 0.0
var p1_ready: bool = false
var p2_charging: bool = false
var p2_charge_time: float = 0.0
var p2_ready: bool = false
var launcher_pulse: float = 0.0
## R43: camara lenta del lanzamiento.
const LAUNCH_SLOWMO_SCALE := 0.55
const LAUNCH_SLOWMO_MS := 480
var active_player: int = 1
## Launch height in cm (real rule: at most 20 cm), chosen in the menu.
const LAUNCH_HEIGHTS_CM := [5, 10, 15, 20]
var launch_height_cm: int = 20
var height_select: OptionButton = null
var stadium_select: OptionButton = null
# R24: miniatura del estadio activo junto al selector.
var stadium_thumb: TextureRect = null
var launcher_select: OptionButton = null
var p1_thumb: TextureRect = null
var p2_thumb: TextureRect = null
var p1_thumb_frame: PanelContainer = null
var p2_thumb_frame: PanelContainer = null
var p1_hud_thumb: TextureRect = null
var p2_hud_thumb: TextureRect = null
var p1_hud_frame: PanelContainer = null
var p2_hud_frame: PanelContainer = null
var launcher_thumb: TextureRect = null
var launcher_thumb_frame: PanelContainer = null
var winner_portrait: PanelContainer = null
var winner_portrait_image: TextureRect = null
var p1_luck_label: Label = null
var p2_luck_label: Label = null
var trick_label: Label = null
var stadium_trait_label: Label = null
var menu_chip: Control = null
var menu_chip_label: Label = null
var score_root: Control = null
var battle_meter: Control = null
var impact_notice: Label = null
var _impact_notice_timer := 0.0
## R28: aviso «ultima vuelta» y camara lenta del golpe decisivo.
var last_spin_label: Label = null
var _last_spin_timer := 0.0
var _last_spin_announced: Array[bool] = [false, false]
var _slowmo_until_ms: int = 0
var score_canvas: Control = null
var score_p1_name: Label = null
var score_p2_name: Label = null
var score_p1_value: Label = null
var score_p2_value: Label = null
var _trick_callout_id: int = 0

## Launcher types: the selection changes the launch body and the real launch
## numbers (power, spin, aim). The default "Estándar" keeps the tuned physics.
const LAUNCHER_TYPES := [
	{"id": "standard", "name": "Estándar", "desc": "equilibrado · ±18°", "power": 1.0, "spin": 1.0, "aim": 18.0, "accent": Color(0.95, 0.72, 0.25), "glow": Color(1.0, 0.42, 0.06), "thumb": "res://ui/launchers/standard.png"},
	{"id": "turbo", "name": "Turbo", "desc": "+12% potencia · ±15°", "power": 1.12, "spin": 1.06, "aim": 15.0, "accent": Color(1.0, 0.34, 0.16), "glow": Color(1.0, 0.20, 0.04), "thumb": "res://ui/launchers/turbo.png"},
	{"id": "precision", "name": "Precisión", "desc": "±24° · -5% potencia", "power": 0.95, "spin": 1.0, "aim": 24.0, "accent": Color(0.30, 0.80, 1.0), "glow": Color(0.15, 0.65, 1.0), "thumb": "res://ui/launchers/precision.png"},
]
## Launch side: true = P1 launches from the left, false = from the right.
var p1_left: bool = true
## Power each player charged, kept until the countdown fires both beys.
var p1_power: float = 2.0
var p2_power: float = 2.0
## Horizontal aim per player in degrees, relative to the straight shot at
## the opponent. Applied to the launch direction and the launcher yaw.
var p1_aim_deg: float = 0.0
var p2_aim_deg: float = 0.0
var _countdown_running: bool = false
## Token so a reset cancels the pending countdown coroutine instead of a new
## countdown inheriting its stale timer.
var _countdown_id: int = 0
var _arrow: MeshInstance3D = null
var _arrow_head: MeshInstance3D = null
## R29 (J1): anillo de puntos donde caera cada trompo con el angulo actual.
## R29 (J2): calidad del ultimo lanzamiento de cada jugador.
var p1_charge_quality: String = ""
var p2_charge_quality: String = ""
var p1_spin_bonus: float = 1.0
var p2_spin_bonus: float = 1.0
var _landing_markers: Array[MeshInstance3D] = []
var _landing_ring: MeshInstance3D = null
var p1_launcher: Node3D = null
var p2_launcher: Node3D = null
## Launch FX live outside the launcher roots so they stay visible while the
## launcher itself is hidden right after the launch.
var p1_launcher_fx: Node3D = null
var p2_launcher_fx: Node3D = null

const LAUNCHER_X := 2.18
const LAUNCHER_OUT_Z := 2.76
const SPAWN_X := 1.93
const LAUNCHER_Y := 0.52
const SPAWN_Y := 0.19
## Beyblade X rule: the bey is released at most 20 cm above the stadium
## (1 unit = 10 cm, so 2.0 units).
const LAUNCH_HEIGHT := 2.0
const MIN_POWER := 0.6
const MAX_POWER := 4.0
const CHARGE_TIME_MAX := 1.6
## R29 (J2): soltar dentro de la banda dorada da un lanzamiento PERFECTO
## (+8 % de giro inicial); pasarse de la banda lo deja en PASADO (-6 %).
const PERFECT_CHARGE_MIN := 0.86
const PERFECT_SPIN_BONUS := 1.08
const OVERCHARGE_SPIN_PENALTY := 0.94
const CHARGE_OVER_LIMIT := 1.35
const START_POWER := 2.5
const COUNT_STEP := 0.7
const MATCH_TO := 4
const DEFAULT_STADIUM := 7
const CPU_DIFFICULTIES := [
	{"id": "easy", "name": "Fácil", "relative": false, "power_lo": -1.0, "power_hi": 1.0, "aim_err": 0.0, "boost_chance": 0.0, "boost_interval": 1.6},
	{"id": "normal", "name": "Normal", "relative": true, "power_lo": -0.35, "power_hi": 0.35, "aim_err": 3.5, "boost_chance": 0.50, "boost_interval": 1.0},
	{"id": "hard", "name": "Difícil", "relative": true, "power_lo": -0.15, "power_hi": 0.15, "aim_err": 1.5, "boost_chance": 0.85, "boost_interval": 0.6},
]
## Aiming: ↑/↓ turn the active launcher in 3° steps up to ±18°.
const AIM_MAX_DEG := 18.0
const AIM_STEP_DEG := 3.0

const AudioBank = preload("res://scripts/audio.gd")

## Audio de batalla (R20): SFX procedurales, sin musica ni himnos.
var sfx_players: Array[AudioStreamPlayer] = []
var spin_player: AudioStreamPlayer = null
var melody_player: AudioStreamPlayer = null
var melody_events: int = 0
var audio_muted: bool = false
var _sfx_next: int = 0
## Contador de disparos pedidos: los tests lo usan sin depender del altavoz.
var sfx_events: int = 0
var _audio_rng := RandomNumberGenerator.new()
var _spin_loop_gain: float = 0.0

## R21: X-Impulso manual en combate (Espacio para P1, Enter para P2 en 2P).
const BOOST_IMPULSE_SPEED := 2.4
const BOOST_SPIN_COST := 0.12
const BOOST_COOLDOWN := 2.5
var p1_boost_cd: float = 0.0
var p2_boost_cd: float = 0.0
var _boost_flash_p1: float = 0.0
var _boost_flash_p2: float = 0.0
var _guard_hint_timer: float = 0.0
var boost_label_p1: Label = null
var boost_label_p2: Label = null
var boost_bar_p1: ProgressBar = null
var boost_bar_p2: ProgressBar = null
## R21: fila activa del menú para navegar con el teclado.
var menu_row: int = 0
## R22: salir al menú pide confirmación (evita perder la ronda con una tecla
## pulsada de más). _exit_arm_t > 0 = esperando el segundo R/Esc.
const EXIT_ARM_SECONDS := 2.0
## R28: camara lenta al decidirse la ronda (0,35x durante 0,45 s reales).
const SLOWMO_SCALE := 0.35
const SLOWMO_MS := 450
const LAST_SPIN_NOTICE_SECONDS := 1.7
const CAM_PUNCH_HEAVY := 0.09
var _exit_arm_t: float = 0.0
## R23: el avance de la pantalla de resultado es un contador de segundos que
## corre en _process, no una corrutina con await. Con await, si la espera se
## perdía (ronda cerrada por BURST en mitad de otra espera), la pantalla se
## quedaba colgada sin volver a READY. _result_wait < 0 = sin espera armada.
var _result_wait: float = -1.0
var _result_pending_sudden: bool = false
## R22: token del resultado para que un «Enter = siguiente» cancele el aviso
## automático de 2,5 s de una ronda ya superada.
var _result_id: int = 0

var splash: Control = null
var splash_layer: CanvasLayer = null
var splash_start_pending: bool = false
var p1_score: int = 0
var p2_score: int = 0
var match_over: bool = false
var drawn_rival := 0
var cpu_rival_choice := -1
var cpu_difficulty: int = 1
var sudden_death_rounds: int = 0
var sudden_death_restart: bool = false
var difficulty_row: HBoxContainer = null
var input_row: HBoxContainer = null
var difficulty_select: OptionButton = null
var input_select: OptionButton = null
var input_mode: int = 0
var input_auto: bool = true
var gamepad: GamepadInput = null
var pad_label: Label = null
var _pad_was_connected := false
var pad_probe_layer: CanvasLayer = null
var pad_probe_label: Label = null
var _gamepad_charge_prev := {}
var _gamepad_aim_timers := {}
var _gamepad_menu_timers := {}
var _gamepad_menu_pad := -1
var _cpu_boost_timer: float = 0.8

func _ready() -> void:
	p1.bursted.connect(_on_bey_bursted)
	p2.bursted.connect(_on_bey_bursted)
	p1.xtreme_dashed.connect(_on_xtreme_dashed)
	p2.xtreme_dashed.connect(_on_xtreme_dashed)
	p1.trick_performed.connect(_on_trick_performed)
	p2.trick_performed.connect(_on_trick_performed)
	p1.hit_landed.connect(_on_bey_hit)
	p2.hit_landed.connect(_on_bey_hit)
	p1.bey_landed.connect(_on_bey_landed)
	p2.bey_landed.connect(_on_bey_landed)
	p1.wall_hit.connect(_on_bey_wall_hit)
	p2.wall_hit.connect(_on_bey_wall_hit)
	p1.knocked_out.connect(_on_bey_knocked_out)
	p2.knocked_out.connect(_on_bey_knocked_out)
	p1.boosted.connect(_on_bey_boosted)
	p2.boosted.connect(_on_bey_boosted)
	_build_audio()
	for i in models.size():
		var m: Dictionary = models[i]
		var legacy := str(m["type"]) == "LEGADO"
		var label: String = str(m["name"]) + ("  · no jugable" if legacy else "")
		var icon := _list_icon(str(m.get("thumb", "")))
		if icon != null:
			p1_select.add_icon_item(icon, label, i)
			p2_select.add_icon_item(icon, label, i)
		else:
			p1_select.add_item(label, i)
			p2_select.add_item(label, i)
		if legacy:
			p1_select.set_item_disabled(i, true)
			p2_select.set_item_disabled(i, true)
	mode_select.add_item("1P vs CPU")
	mode_select.add_item("2P Local")
	mode_select.selected = 0
	p1_select.selected = 0
	p2_select.selected = 1 if models.size() > 1 else 0
	drawn_rival = p2_select.selected
	_build_height_option()
	_build_stadium_option()
	_build_launcher_option()
	_build_difficulty_option()
	_build_input_option()
	_build_about_option()
	_load_records()
	_reorder_menu_rows()
	_update_menu_visibility()
	stadium_select.selected = DEFAULT_STADIUM
	_on_stadium_selected(DEFAULT_STADIUM)
	_build_blade_thumbs()
	_apply_theme()
	_build_blade_previews()
	_build_scoreboard()
	_build_boost_meters()
	_build_launchers()
	_build_landing_markers()
	_apply_models()
	if camera_rig != null and camera_rig.has_method("set_player_side"):
		camera_rig.set_player_side(p1_left)
	_fit_camera_to_stadium()
	_build_menu_chip()
	_build_menu_keys_hint()
	_hook_selectors()
	gamepad = GamepadInput.new()
	add_child(gamepad)
	if OS.get_cmdline_user_args().has("--traza-mando"):
		print("Mandos al abrir: ", gamepad.connected_pads())
		Input.joy_connection_changed.connect(func(id: int, connected: bool) -> void:
			print("Conexión de mando ", id, ": ", connected))
	_build_pad_ui()
	_reset_match()
	_build_splash()

## Splash de arranque: solo en ventana; en headless (tests) se salta.
func _build_splash() -> void:
	if DisplayServer.get_name() == "headless":
		return
	splash_layer = CanvasLayer.new()
	splash_layer.name = "SplashLayer"
	splash_layer.layer = 40
	add_child(splash_layer)
	splash = SplashScreen.new()
	splash.name = "Splash"
	splash_layer.add_child(splash)
	splash.finished.connect(_on_splash_finished)
	splash.start_requested.connect(_on_splash_start_requested)

func _on_splash_start_requested() -> void:
	splash_start_pending = true

func _on_splash_finished() -> void:
	var pending := splash_start_pending
	splash_start_pending = false
	splash = null
	if splash_layer != null and is_instance_valid(splash_layer):
		splash_layer.queue_free()
	splash_layer = null
	if pending and state == State.SELECT:
		_on_launch_button_pressed()

func _splash_active() -> bool:
	return splash != null and is_instance_valid(splash) and splash.visible

## Encaja la cámara al tamaño de la huella del estadio activo.
func _fit_camera_to_stadium() -> void:
	if camera_rig == null or stadium_node == null:
		return
	if not camera_rig.has_method("set_stadium_scale") or not stadium_node.has_method("footprint_radius"):
		return
	var base_fp := 4.306856
	camera_rig.set_stadium_scale(float(stadium_node.footprint_radius()) / base_fp)

## Launch height selector in the menu (real rule: 20 cm maximum).
func _build_height_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "HeightRow"
	var lbl := Label.new()
	lbl.name = "HeightLabel"
	lbl.text = "Altura"
	row.add_child(lbl)
	height_select = OptionButton.new()
	height_select.name = "HeightSelect"
	for h in LAUNCH_HEIGHTS_CM:
		height_select.add_item("%d cm" % int(h))
	height_select.selected = LAUNCH_HEIGHTS_CM.size() - 1
	height_select.item_selected.connect(_on_height_selected)
	row.add_child(height_select)
	vbox.add_child(row)
	# Right under the mode row (Title, Subtitle, ModeRow, HeightRow...).
	vbox.move_child(row, 3)
	launch_height_cm = int(LAUNCH_HEIGHTS_CM[height_select.selected])

## Selector de estadio: mismo cuenco y misma fisica, distinto acabado.
func _build_stadium_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "StadiumRow"
	var lbl := Label.new()
	lbl.name = "StadiumLabel"
	lbl.text = "Estadio"
	row.add_child(lbl)
	stadium_select = OptionButton.new()
	stadium_select.name = "StadiumSelect"
	for i in StadiumDefs.THEMES.size():
		# R24: cada estadio lleva su miniatura real (vista cenital generada con
		# tools/gen_stadium_thumbs.gd) en la lista y junto al selector.
		var sicon := _stadium_list_icon(i)
		if sicon != null:
			stadium_select.add_icon_item(sicon, str(StadiumDefs.THEMES[i]["name"]), i)
		else:
			stadium_select.add_item(str(StadiumDefs.THEMES[i]["name"]), i)
	stadium_select.selected = 0
	stadium_select.item_selected.connect(_on_stadium_selected)
	row.add_child(stadium_select)
	stadium_thumb = TextureRect.new()
	stadium_thumb.name = "StadiumThumb"
	stadium_thumb.custom_minimum_size = Vector2(46, 46)
	stadium_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stadium_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stadium_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(stadium_thumb)
	vbox.add_child(row)
	vbox.move_child(row, 4)

## Launcher selector: every type has real power/spin/aim traits.
func _build_launcher_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "LauncherRow"
	var lbl := Label.new()
	lbl.name = "LauncherLabel"
	lbl.text = "Lanzador"
	row.add_child(lbl)
	launcher_thumb_frame = PanelContainer.new()
	launcher_thumb_frame.name = "LauncherThumbFrame"
	launcher_thumb_frame.custom_minimum_size = Vector2(56, 56)
	launcher_thumb = TextureRect.new()
	launcher_thumb.name = "LauncherThumb"
	launcher_thumb.custom_minimum_size = Vector2(50, 50)
	launcher_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	launcher_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	launcher_thumb.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	launcher_thumb_frame.add_child(launcher_thumb)
	row.add_child(launcher_thumb_frame)
	row.move_child(launcher_thumb_frame, 1)
	launcher_select = OptionButton.new()
	launcher_select.name = "LauncherSelect"
	for i in LAUNCHER_TYPES.size():
		var llabel := "%s · %s" % [str(LAUNCHER_TYPES[i]["name"]), str(LAUNCHER_TYPES[i]["desc"])]
		var licon := _list_icon(str(LAUNCHER_TYPES[i].get("thumb", "")))
		if licon != null:
			launcher_select.add_icon_item(licon, llabel, i)
		else:
			launcher_select.add_item(llabel, i)
	launcher_select.selected = 0
	launcher_select.item_selected.connect(_on_launcher_selected)
	row.add_child(launcher_select)
	vbox.add_child(row)
	vbox.move_child(row, 5)
	_apply_launcher_thumb()

func _build_difficulty_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "DifficultyRow"
	var lbl := Label.new()
	lbl.name = "DifficultyLabel"
	lbl.text = "Dificultad"
	row.add_child(lbl)
	difficulty_select = OptionButton.new()
	difficulty_select.name = "DifficultySelect"
	difficulty_select.custom_minimum_size = Vector2(240, 24)
	difficulty_select.add_item("Fácil", 0)
	difficulty_select.add_item("Normal", 1)
	difficulty_select.add_item("Difícil", 2)
	difficulty_select.selected = clampi(cpu_difficulty, 0, CPU_DIFFICULTIES.size() - 1)
	difficulty_select.item_selected.connect(_on_difficulty_selected)
	row.add_child(difficulty_select)
	vbox.add_child(row)
	difficulty_row = row

## Orden visual lógico: modo, P1, P2, CPU, dificultad, lanzador, estadio,
## altura. En 2P CPU/dificultad se ocultan y P2 vuelve a ser jugador humano.
func _build_input_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "InputRow"
	var lbl := Label.new()
	lbl.name = "InputLabel"
	lbl.text = "Entrada"
	row.add_child(lbl)
	input_select = OptionButton.new()
	input_select.name = "InputSelect"
	input_select.custom_minimum_size = Vector2(240, 24)
	input_select.add_item("Teclado compartido", 0)
	input_select.add_item("Mando P1 + Teclado P2", 1)
	input_select.add_item("Teclado P1 + Mando P2", 2)
	input_select.add_item("2 mandos", 3)
	input_select.add_item("Mando compartido", 4)
	input_select.selected = clampi(input_mode, 0, 4)
	input_select.item_selected.connect(_on_input_selected)
	row.add_child(input_select)
	vbox.add_child(row)
	input_row = row

## --- R39: récords persistentes (user://records.json) ---------------------
var records: BattleRecords = null

## --- R38: fila «Acerca de» y panel de créditos -------------------------
const GAME_VERSION := "1.0"

var about_row: HBoxContainer = null
var about_button: Button = null
var about_layer: Control = null
var about_vbox: VBoxContainer = null

func _build_about_option() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "AboutRow"
	var lbl := Label.new()
	lbl.name = "AboutLabel"
	lbl.text = "Info"
	lbl.add_theme_font_size_override("font_size", 14)
	row.add_child(lbl)
	about_button = Button.new()
	about_button.name = "AboutButton"
	about_button.text = "Acerca de BeybladeX  ·  v" + GAME_VERSION
	about_button.custom_minimum_size = Vector2(240, 22)
	about_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about_button.add_theme_font_size_override("font_size", 14)
	var flat := StyleBoxFlat.new()
	flat.bg_color = Color(0.11, 0.14, 0.22, 0.85)
	flat.border_color = Color(0.28, 0.34, 0.50, 0.85)
	flat.set_border_width_all(1)
	flat.set_corner_radius_all(4)
	flat.content_margin_left = 10.0
	flat.content_margin_right = 10.0
	flat.content_margin_top = 2.0
	flat.content_margin_bottom = 2.0
	for st in ["normal", "hover", "pressed", "focus"]:
		about_button.add_theme_stylebox_override(st, flat)
	about_button.pressed.connect(_toggle_about)
	row.add_child(about_button)
	vbox.add_child(row)
	about_row = row
	_build_about_panel()

func _load_records() -> void:
	records = BattleRecords.new()
	records.load_records()

func _record_round(winner: String) -> void:
	if records == null:
		return
	var p1_name := str(models[p1_select.selected].get("name", ""))
	var p2_name := str(models[_rival_index()].get("name", ""))
	if winner == "P1":
		records.record_round(p1_name, p2_name, "P1")
	else:
		records.record_round(p2_name, p1_name, "P2")
	records.save_records()

func _about_lines() -> Array:
	var stadiums := 0
	if stadium_select != null:
		stadiums = stadium_select.item_count
	var lines: Array = [
		"BEYBLADEX  v" + GAME_VERSION,
		"",
		"%d blades reales · %d estadios · 1P vs CPU y 2P local" % [models.size(), stadiums],
		"Lanzador con carga, X-Impulso, X-Dash, 5 trucos y 5 bits",
		"",
		"Godot 4.8 · fisica, cuenco y audio procedurales",
		"Modelos y estadios: GLB reales + generador propio",
		"Hecho por Particle AI",
		"",
	]
	if records != null:
		for l in records.summary_lines(2):
			lines.append(str(l))
		if records.battles > 0:
			lines.append("(borra user://records.json para reiniciarlos)")
		lines.append("")
	lines.append("Enter / Esc: cerrar")
	return lines

func _build_about_panel() -> void:
	var layer := Control.new()
	layer.name = "AboutLayer"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.z_index = 110
	layer.visible = false
	$UI.add_child(layer)
	var dim := ColorRect.new()
	dim.name = "AboutDim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.02, 0.05, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(dim)
	var center := CenterContainer.new()
	center.name = "AboutCenter"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)
	var panel := PanelContainer.new()
	panel.name = "AboutBox"
	panel.custom_minimum_size = Vector2(660, 300)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.13, 0.97)
	sb.border_color = Color(1.0, 0.82, 0.25, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 20.0
	sb.content_margin_bottom = 20.0
	panel.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.name = "AboutVBox"
	vb.add_theme_constant_override("separation", 8)
	about_vbox = vb
	_fill_about_lines()
	panel.add_child(vb)
	center.add_child(panel)
	about_layer = layer

## Rehace las etiquetas del panel (los récords cambian durante la partida).
func _fill_about_lines() -> void:
	if about_vbox == null:
		return
	for c in about_vbox.get_children():
		about_vbox.remove_child(c)
		c.queue_free()
	var lines := _about_lines()
	for i in lines.size():
		var lbl := Label.new()
		lbl.text = str(lines[i])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.custom_minimum_size = Vector2(608, 0)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if i == 0:
			lbl.add_theme_font_size_override("font_size", 30)
			lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.32, 1.0))
		elif str(lines[i]).begins_with("Enter") or str(lines[i]).begins_with("(borra"):
			lbl.add_theme_font_size_override("font_size", 14)
			lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.88, 1.0))
		elif str(lines[i]).contains("Récords") or str(lines[i]).contains("V/"):
			lbl.add_theme_font_size_override("font_size", 17)
			lbl.add_theme_color_override("font_color", Color(0.64, 0.95, 0.80, 1.0))
		else:
			lbl.add_theme_font_size_override("font_size", 18)
			lbl.add_theme_color_override("font_color", Color(0.90, 0.93, 1.0, 1.0))
		about_vbox.add_child(lbl)

func _toggle_about() -> void:
	if about_layer == null:
		return
	if not about_layer.visible:
		_fill_about_lines()
	about_layer.visible = not about_layer.visible
	if about_layer.visible:
		play_sfx("ui_confirm", -6.0, 1.0)
	else:
		play_sfx("ui_tick", -8.0, 1.2)

func _reorder_menu_rows() -> void:
	var vbox: VBoxContainer = $UI/Panel/VBox
	var order := ["Title", "Subtitle", "ModeRow", "P1Row", "P2Row", "InputRow", "DifficultyRow", "LauncherRow", "StadiumRow", "HeightRow", "AboutRow", "Status", "PowerBar", "LaunchButton"]
	var i := 0
	for name in order:
		var node := vbox.get_node_or_null(name)
		if node != null:
			vbox.move_child(node, i)
			i += 1

func _rival_index() -> int:
	return drawn_rival if p2_select.selected == models.size() else p2_select.selected

func _update_menu_visibility() -> void:
	var one_player := mode_select != null and mode_select.selected == 0
	if one_player and p2_select.item_count == models.size():
		p2_select.add_item("Rival aleatorio", models.size())
		p2_select.selected = models.size() if cpu_rival_choice < 0 else cpu_rival_choice
	elif not one_player and p2_select.item_count > models.size():
		cpu_rival_choice = p2_select.selected
		var selected := _rival_index()
		p2_select.remove_item(models.size())
		p2_select.selected = selected
	if difficulty_row != null:
		difficulty_row.visible = one_player
	if input_row != null:
		input_row.visible = not one_player

func _difficulty_name() -> String:
	return str(CPU_DIFFICULTIES[clampi(cpu_difficulty, 0, CPU_DIFFICULTIES.size() - 1)]["name"])

func _input_mode_text() -> String:
	match input_mode:
		1:
			return "Mando P1 + Teclado P2"
		2:
			return "Teclado P1 + Mando P2"
		3:
			return "2 mandos"
		4:
			return "Mando compartido"
		_:
			return "Teclado compartido"

func _auto_input_mode() -> int:
	var pads: Array = gamepad.connected_pads() if gamepad != null else []
	if pads.size() >= 2:
		return 3
	if pads.size() == 1:
		return 1
	return 0

func _on_input_selected(index: int) -> void:
	input_mode = clampi(index, 0, 4)
	input_auto = false
	_show_selector_info("input", index)
	status_label.text = "Entrada 2P: %s" % _input_mode_text()

func _keyboard_controls(player: int) -> bool:
	if mode_select == null or mode_select.selected == 0:
		return player == 1
	match input_mode:
		1:
			return player == 2
		2:
			return player == 1
		3, 4:
			return false
		_:
			return true

func _on_difficulty_selected(index: int) -> void:
	cpu_difficulty = clampi(index, 0, CPU_DIFFICULTIES.size() - 1)
	_show_selector_info("difficulty", index)
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()
	status_label.text = "Dificultad: %s" % _difficulty_name()

func _current_launcher() -> Dictionary:
	var i := 0
	if launcher_select != null:
		i = clampi(launcher_select.selected, 0, LAUNCHER_TYPES.size() - 1)
	return LAUNCHER_TYPES[i]

func _on_launcher_selected(index: int) -> void:
	if launcher_select != null:
		launcher_select.selected = clampi(index, 0, LAUNCHER_TYPES.size() - 1)
	var lim := float(_current_launcher()["aim"])
	p1_aim_deg = clampf(p1_aim_deg, -lim, lim)
	p2_aim_deg = clampf(p2_aim_deg, -lim, lim)
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()
	_build_launchers()
	_place_launchers()
	_update_launcher()
	_apply_launcher_thumb()
	play_sfx("ui_tick", -4.0, 1.0)
	status_label.text = "Lanzador: %s (%s)" % [str(_current_launcher()["name"]), str(_current_launcher()["desc"])]

## Mientras la lista está abierta (o al cerrarla) sale el nombre del elemento
## en la barra de estado: estadio, lanzador y blade se inspeccionan al listar.
func _hook_selectors() -> void:
	_hook_selector(stadium_select, "stadium")
	_hook_selector(launcher_select, "launcher")
	_hook_selector(p1_select, "p1")
	_hook_selector(p2_select, "p2")
	_hook_selector(difficulty_select, "difficulty")
	_hook_selector(input_select, "input")

func _hook_selector(btn: OptionButton, which: String) -> void:
	if btn == null:
		return
	var popup: PopupMenu = btn.get_popup()
	popup.id_focused.connect(func(id: int) -> void: _preview_selector(which, id))
	popup.about_to_popup.connect(func() -> void: _preview_selector(which, btn.selected))
	popup.popup_hide.connect(func() -> void: _preview_selector(which, btn.selected))

func _show_selector_info(which: String, index: int) -> void:
	if status_label == null:
		return
	if which == "p2" and index == models.size():
		status_label.text = "El rival se sortea al iniciar la partida"
		return
	match which:
		"mode":
			status_label.text = "Modo: %s" % ("1P vs CPU" if index == 0 else "2P Local")
		"stadium":
			var t: Dictionary = StadiumDefs.THEMES[clampi(index, 0, StadiumDefs.THEMES.size() - 1)]
			status_label.text = "Estadio: %s · %s — %s" % [str(t["name"]), str(t.get("trait", "")).to_upper(), str(t.get("desc", ""))]
		"launcher":
			var l: Dictionary = LAUNCHER_TYPES[clampi(index, 0, LAUNCHER_TYPES.size() - 1)]
			status_label.text = "Lanzador: %s — %s" % [str(l["name"]), str(l["desc"])]
		"difficulty":
			status_label.text = "Dificultad CPU: %s" % _difficulty_name()
		"input":
			status_label.text = "Entrada 2P: %s" % _input_mode_text()
		"p1", "p2":
			status_label.text = _blade_line(models[clampi(index, 0, models.size() - 1)], which.to_upper())

func _blade_line(m: Dictionary, who: String) -> String:
	var t := str(m.get("type", ""))
	if t == "LEGADO":
		return "%s: %s · LEGADO · no jugable" % [who, str(m.get("name", "?"))]
	var line := "%s: %s · %s · Truco: %s" % [who, str(m.get("name", "?")), t, str(m.get("trick", "-"))]
	var tag := records.blade_tag(str(m.get("name", ""))) if records != null else ""
	if tag != "":
		line += " · Récord " + tag
	return line

## Hint inferior de una línea (la tecla R destaca en el chip dorado).
func _set_hint(text: String) -> void:
	if hint_label == null:
		return
	if gamepad != null and not gamepad.connected_pads().is_empty():
		text = text.replace(" · R = menú", "").replace(" · R: menú", "")
		if _has_numbered_pad():
			text = text.replace("Espacio/A", "Espacio/3").replace("Enter/A", "Enter/3")
			text = text.replace("Mando A/LB", "Mando 3/LB").replace("P1 A / P2 X", "P1 3 / P2 1")
			text = text.replace("P1 ←/A", "P1 ←/3").replace("P2 →/A", "P2 →/3")
	hint_label.text = text

func _has_numbered_pad() -> bool:
	if gamepad == null:
		return false
	for pad in gamepad.connected_pads():
		if gamepad.pad_name(pad).to_lower().contains("dragonrise"):
			return true
	return false

## Rótulo de teclas del menú (el Hint del HUD está oculto en SELECT).
var menu_keys_label: Label = null

func _build_menu_keys_hint() -> void:
	if menu_keys_label != null:
		return
	var lbl := Label.new()
	lbl.name = "MenuKeys"
	lbl.text = "↑↓ / cruceta: fila · ←→: cambiar · A/Enter: jugar"
	lbl.anchor_left = 1.0
	lbl.anchor_top = 1.0
	lbl.anchor_right = 1.0
	lbl.anchor_bottom = 1.0
	lbl.offset_left = -440.0
	lbl.offset_top = -62.0
	lbl.offset_right = -20.0
	lbl.offset_bottom = -26.0
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.45, 1.0))
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	$UI.add_child(lbl)
	menu_keys_label = lbl

## --- R21: menú por teclado -------------------------------------------------
## Filas del menú en orden; P2 es el rival (CPU en 1P) y CPU/dificultad solo
## existen en 1P.
func _menu_rows() -> Array:
	var rows: Array = ["mode", "p1", "p2"]
	if mode_select != null and mode_select.selected == 0:
		rows.append("difficulty")
	else:
		rows.append("input")
	rows.append("launcher")
	rows.append("stadium")
	rows.append("height")
	rows.append("about")
	return rows

func _menu_option(id: String) -> OptionButton:
	match id:
		"mode":
			return mode_select
		"p1":
			return p1_select
		"p2":
			return p2_select
		"difficulty":
			return difficulty_select
		"input":
			return input_select
		"launcher":
			return launcher_select
		"stadium":
			return stadium_select
		"height":
			return height_select
	return null

func _any_menu_popup_open() -> bool:
	for b in [mode_select, p1_select, p2_select, difficulty_select, input_select, launcher_select, stadium_select, height_select]:
		if b != null and b.get_popup().visible:
			return true
	return false

## Resalta en oro el selector de la fila activa; el resto queda blanco azulado.
func _highlight_menu_row() -> void:
	var rows := _menu_rows()
	var active := str(rows[clampi(menu_row, 0, rows.size() - 1)])
	for id in ["mode", "p1", "p2", "difficulty", "input", "launcher", "stadium", "height"]:
		var b := _menu_option(id)
		if b == null:
			continue
		var col := Color(1.0, 0.86, 0.36, 1.0) if id == active else Color(0.84, 0.88, 0.98, 1.0)
		b.add_theme_color_override("font_color", col)
		b.add_theme_color_override("font_pressed_color", col)
		b.add_theme_color_override("font_focus_color", col)
		b.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.80, 1.0))
		for style_name in ["normal", "hover", "pressed", "disabled"]:
			b.remove_theme_stylebox_override(style_name)
			if id == active:
				var style := b.get_theme_stylebox(style_name).duplicate() as StyleBoxFlat
				if style != null:
					style.border_color = Color(1.0, 0.82, 0.25)
					style.set_border_width_all(3)
					b.add_theme_stylebox_override(style_name, style)
	if about_button != null:
		var about_col := Color(1.0, 0.86, 0.36, 1.0) if active == "about" else Color(0.84, 0.88, 0.98, 1.0)
		about_button.add_theme_color_override("font_color", about_col)
		about_button.add_theme_color_override("font_pressed_color", about_col)
		about_button.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.80, 1.0))

func _menu_move(step: int) -> void:
	var rows := _menu_rows()
	menu_row = posmod(menu_row + step, rows.size())
	if OS.get_cmdline_user_args().has("--traza-mando"):
		print("Menú: ", rows[menu_row])
	_highlight_menu_row()
	play_sfx("ui_tick", -8.0, 1.35)

## Cambia el valor de la fila activa saltando los elementos deshabilitados.
func _menu_change(step: int) -> void:
	var rows := _menu_rows()
	var id := str(rows[clampi(menu_row, 0, rows.size() - 1)])
	var btn := _menu_option(id)
	if btn == null or btn.item_count <= 0:
		return
	var idx := btn.selected
	for i in range(1, btn.item_count + 1):
		var cand := posmod(btn.selected + step * i, btn.item_count)
		if not btn.is_item_disabled(cand):
			idx = cand
			break
	if idx == btn.selected:
		return
	btn.selected = idx
	btn.emit_signal("item_selected", idx)
	if id == "mode":
		menu_row = clampi(menu_row, 0, _menu_rows().size() - 1)
		_highlight_menu_row()
		_show_selector_info("mode", idx)
	else:
		_show_selector_info(id, idx)

func _menu_confirm() -> void:
	var rows := _menu_rows()
	var id := str(rows[clampi(menu_row, 0, rows.size() - 1)])
	if id == "mode":
		_menu_change(1)
		return
	if id == "about":
		_toggle_about()
		return
	_on_launch_button_pressed()

## Devuelve true si la tecla era nuestra (la marca como consumida).
func _handle_menu_key(event: InputEventKey) -> bool:
	if _any_menu_popup_open():
		return false
	var key := event.keycode
	if not event.pressed:
		return false
	if event.echo and key != KEY_LEFT and key != KEY_RIGHT and key != KEY_A and key != KEY_D:
		return false
	match key:
		KEY_UP, KEY_W:
			_menu_move(-1)
		KEY_DOWN, KEY_S:
			_menu_move(1)
		KEY_LEFT, KEY_A:
			_menu_change(-1)
		KEY_RIGHT, KEY_D:
			_menu_change(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_menu_confirm()
		_:
			return false
	get_viewport().set_input_as_handled()
	return true

## --- R21: X-Impulso en combate --------------------------------------------
## Cuesta una fracción del giro y tiene recarga: tira hacia el rival (o hacia
## el centro si el rival ya no está) para pelear el carril o volver al ruedo.
func _try_boost(player: int) -> bool:
	if state != State.BATTLE:
		return false
	if player == 1:
		if p1_boost_cd > 0.0:
			return false
	else:
		if p2_boost_cd > 0.0:
			return false
	var bey: Node = p1 if player == 1 else p2
	var enemy: Node = p2 if player == 1 else p1
	if bey == null or not bey.is_alive():
		return false
	var dir: Vector3 = Vector3.ZERO
	if enemy != null and enemy.is_alive():
		dir = enemy.global_position - bey.global_position
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = -bey.global_position
		dir.y = 0.0
	var done: bool = bool(bey.boost_impulse(dir, BOOST_IMPULSE_SPEED, BOOST_SPIN_COST))
	if not done:
		return false
	if player == 1:
		p1_boost_cd = BOOST_COOLDOWN
	else:
		p2_boost_cd = BOOST_COOLDOWN
	return true

## La defensa comparte recarga con el impulso: hay que elegir la maniobra.
func _try_guard(player: int) -> bool:
	if state != State.BATTLE or (p1_boost_cd if player == 1 else p2_boost_cd) > 0.0:
		return false
	var bey: Node = p1 if player == 1 else p2
	if bey == null or not bey.activate_guard():
		return false
	if player == 1:
		p1_boost_cd = BOOST_COOLDOWN
	else:
		p2_boost_cd = BOOST_COOLDOWN
	play_sfx("ui_tick")
	_guard_hint_timer = GameConfig.GUARD_DURATION
	_set_hint("%s: DEFENSA ACTIVA · reduce daño de burst · comparte recarga con impulso" % ("P1" if player == 1 else "P2"))
	return true

## La bey avisa por señal cuando el impulso se aplicó de verdad.
func _on_bey_boosted(bey: Node) -> void:
	play_sfx("boost", 0.0, 1.0)
	if bey == null:
		return
	if str(bey.name).contains("P1"):
		_boost_flash_p1 = 0.6
	else:
		_boost_flash_p2 = 0.6

## Medidores de X-Impulso bajo la barra de burst de cada jugador.
func _build_boost_meters() -> void:
	if boost_bar_p1 != null:
		return
	var specs := [
		[$UI/HUD/P1Block, "P1", "ESPACIO · IMPULSO LISTO", HORIZONTAL_ALIGNMENT_LEFT],
		[$UI/HUD/P2Block, "P2", "ENTER · IMPULSO LISTO", HORIZONTAL_ALIGNMENT_RIGHT],
	]
	for spec in specs:
		var block: VBoxContainer = spec[0]
		var who: String = spec[1]
		var lbl := Label.new()
		lbl.name = who + "BoostLabel"
		lbl.text = str(spec[2])
		lbl.horizontal_alignment = int(spec[3])
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.62, 0.90, 1.0, 1.0))
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(lbl)
		var bar := ProgressBar.new()
		bar.name = who + "BoostBar"
		bar.custom_minimum_size = Vector2(300, 8)
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.value = 100.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(bar)
		if who == "P1":
			boost_label_p1 = lbl
			boost_bar_p1 = bar
		else:
			boost_label_p2 = lbl
			boost_bar_p2 = bar

func _update_boost_meters() -> void:
	var in_battle: bool = state == State.BATTLE
	var two_player: bool = mode_select != null and mode_select.selected == 1
	if boost_label_p1 != null:
		boost_label_p1.visible = in_battle
	if boost_bar_p1 != null:
		boost_bar_p1.visible = in_battle
	if boost_label_p2 != null:
		boost_label_p2.visible = in_battle and two_player
	if boost_bar_p2 != null:
		boost_bar_p2.visible = in_battle and two_player
	if not in_battle:
		return
	if boost_bar_p1 != null:
		boost_bar_p1.value = clampf((1.0 - p1_boost_cd / BOOST_COOLDOWN) * 100.0, 0.0, 100.0)
	if boost_label_p1 != null:
		if _boost_flash_p1 > 0.0:
			boost_label_p1.text = "¡X-IMPULSO!"
			boost_label_p1.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35, 1.0))
		elif p1_boost_cd > 0.0:
			boost_label_p1.text = "ESPACIO/Q · RECARGANDO %.1fs" % p1_boost_cd
			boost_label_p1.add_theme_color_override("font_color", Color(0.55, 0.62, 0.70, 1.0))
		else:
			boost_label_p1.text = "3/LB · IMPULSO/DEFENSA LISTO" if _has_numbered_pad() and _pad_for_player(1) >= 0 else "ESPACIO/Q · IMPULSO/DEFENSA LISTO"
			boost_label_p1.add_theme_color_override("font_color", Color(0.62, 0.90, 1.0, 1.0))
	if boost_bar_p2 != null:
		boost_bar_p2.value = clampf((1.0 - p2_boost_cd / BOOST_COOLDOWN) * 100.0, 0.0, 100.0)
	if boost_label_p2 != null:
		if _boost_flash_p2 > 0.0:
			boost_label_p2.text = "¡X-IMPULSO!"
			boost_label_p2.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35, 1.0))
		elif p2_boost_cd > 0.0:
			boost_label_p2.text = "ENTER/P · RECARGANDO %.1fs" % p2_boost_cd
			boost_label_p2.add_theme_color_override("font_color", Color(0.55, 0.62, 0.70, 1.0))
		else:
			var pad_action := "1/RB" if input_mode == 4 else "3/LB"
			boost_label_p2.text = pad_action + " · IMPULSO/DEFENSA LISTO" if _has_numbered_pad() and _pad_for_player(2) >= 0 else "ENTER/P · IMPULSO/DEFENSA LISTO"
			boost_label_p2.add_theme_color_override("font_color", Color(0.62, 0.90, 1.0, 1.0))

## Chip dorado en la esquina: la tecla R para volver al menú desde la arena.
func _build_pad_ui() -> void:
	if pad_label != null:
		return
	pad_label = Label.new()
	pad_label.name = "PadLabel"
	pad_label.text = ""
	pad_label.anchor_left = 0.0
	pad_label.anchor_top = 1.0
	pad_label.anchor_right = 1.0
	pad_label.anchor_bottom = 1.0
	pad_label.offset_left = 20.0
	pad_label.offset_top = -36.0
	pad_label.offset_right = 0.0
	pad_label.offset_bottom = -10.0
	pad_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pad_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pad_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad_label.add_theme_font_override("font", UiTheme.semibold())
	pad_label.add_theme_font_size_override("font_size", 15)
	pad_label.add_theme_color_override("font_color", Color(0.78, 0.90, 1.0, 1.0))
	pad_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	pad_label.add_theme_constant_override("shadow_offset_y", 2)
	$UI/HUD.add_child(pad_label)
	pad_label.visible = false

	pad_probe_layer = CanvasLayer.new()
	pad_probe_layer.name = "PadProbeLayer"
	pad_probe_layer.layer = 60
	add_child(pad_probe_layer)
	var bg := ColorRect.new()
	bg.name = "PadProbeBackdrop"
	bg.color = Color(0.01, 0.015, 0.03, 0.88)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad_probe_layer.add_child(bg)
	pad_probe_label = Label.new()
	pad_probe_label.name = "PadProbe"
	pad_probe_label.text = "Mando: esperando"
	pad_probe_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad_probe_label.offset_left = 80.0
	pad_probe_label.offset_top = 70.0
	pad_probe_label.offset_right = -80.0
	pad_probe_label.offset_bottom = -70.0
	pad_probe_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pad_probe_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	pad_probe_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pad_probe_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad_probe_label.add_theme_font_size_override("font_size", 18)
	pad_probe_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 1.0))
	pad_probe_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	pad_probe_label.add_theme_constant_override("shadow_offset_y", 2)
	pad_probe_layer.add_child(pad_probe_label)
	pad_probe_layer.visible = false

func _update_pad_status() -> void:
	if pad_label == null or gamepad == null:
		return
	var connected := not gamepad.connected_pads().is_empty()
	if connected != _pad_was_connected:
		_pad_was_connected = connected
		_refresh_menu_chip()
		_update_status()
	if menu_keys_label != null:
		menu_keys_label.text = "Cruceta: navegar · 3: jugar · M: sonido" if _has_numbered_pad() else "↑↓ / cruceta: fila · ←→: cambiar · A/Enter: jugar"
	if state == State.SELECT:
		pad_label.visible = false
		return
	pad_label.visible = state != State.BATTLE
	var pads: Array = gamepad.connected_pads()
	var names: Array[String] = []
	for p in pads:
		names.append(str(gamepad.pad_name(p)))
	var pad_txt := "Teclado"
	if not names.is_empty():
		pad_txt = "Mando: " + ", ".join(names)
	if mode_select.selected == 0:
		pad_label.text = "%s · P1" % pad_txt
	else:
		pad_label.text = "2P · P1: %s · P2: %s" % [_source_text(1), _source_text(2)]

func _source_text(player: int) -> String:
	if mode_select.selected == 0:
		return "Mando/Teclado P1"
	if input_mode == 1:
		return "Mando P1" if player == 1 else "Teclado P2"
	if input_mode == 2:
		return "Teclado P1" if player == 1 else "Mando P2"
	if input_mode == 3:
		return "Mando P1" if player == 1 else "Mando P2"
	if input_mode == 4:
		return "Mando compartido"
	return "Teclado compartido"

func _update_pad_probe() -> void:
	if pad_probe_label == null or gamepad == null:
		return
	var lines: Array[String] = ["PROBADOR DE MANDO", "F1/Tab: cerrar", ""]
	for pad in gamepad.connected_pads():
		lines.append("Pad %d: %s" % [pad, gamepad.pad_name(pad)])
		var btns: Array[String] = []
		for b in range(0, 20):
			if gamepad.is_button(pad, b):
				btns.append(str(b))
		lines.append(" botones: " + (" ".join(btns) if not btns.is_empty() else "-"))
		var axes: Array[String] = []
		for a in range(0, 10):
			var v := gamepad.axis(pad, a)
			if absf(v) > 0.05:
				axes.append("%d=%.2f" % [a, v])
		lines.append(" ejes: " + (" ".join(axes) if not axes.is_empty() else "-"))
		lines.append(" gatillos: L=%s R=%s" % [str(gamepad.trigger_left(pad)), str(gamepad.trigger_right(pad))])
		lines.append("")
	pad_probe_label.text = "\n".join(lines)

func _toggle_pad_probe() -> void:
	if pad_probe_layer == null:
		return
	pad_probe_layer.visible = not pad_probe_layer.visible

func _build_menu_chip() -> void:
	if menu_chip != null:
		return
	var hud: Control = $UI/HUD
	var chip := PanelContainer.new()
	chip.name = "MenuChip"
	chip.anchor_left = 1.0
	chip.anchor_top = 1.0
	chip.anchor_right = 1.0
	chip.anchor_bottom = 1.0
	chip.offset_left = -238.0
	chip.offset_top = -108.0
	chip.offset_right = -20.0
	chip.offset_bottom = -70.0
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.11, 0.90)
	sb.set_corner_radius_all(10)
	sb.set_border_width_all(2)
	sb.border_color = Color(1.0, 0.78, 0.25, 0.95)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	sb.shadow_color = Color(1.0, 0.78, 0.25, 0.35)
	sb.shadow_size = 10
	chip.add_theme_stylebox_override("panel", sb)
	menu_chip_label = Label.new()
	menu_chip_label.name = "MenuChipLabel"
	menu_chip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_chip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	menu_chip_label.add_theme_font_override("font", UiTheme.bold())
	menu_chip_label.add_theme_font_size_override("font_size", 18)
	menu_chip_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35, 1.0))
	menu_chip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(menu_chip_label)
	hud.add_child(chip)
	menu_chip = chip

## Real blade thumbnails next to the P1/P2 selectors so the player can see
## which bey is selected before launching.
func _build_blade_thumbs() -> void:
	var rows := [
		[$UI/Panel/VBox/P1Row, "P1"],
		[$UI/Panel/VBox/P2Row, "P2"],
	]
	for entry in rows:
		var row: HBoxContainer = entry[0]
		var pname: String = entry[1]
		var frame := PanelContainer.new()
		frame.name = pname + "ThumbFrame"
		frame.custom_minimum_size = Vector2(56, 56)
		var tex := TextureRect.new()
		tex.name = pname + "Thumb"
		tex.custom_minimum_size = Vector2(50, 50)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		frame.add_child(tex)
		row.add_child(frame)
		row.move_child(frame, 1)
		if pname == "P1":
			p1_thumb_frame = frame
			p1_thumb = tex
		else:
			p2_thumb_frame = frame
			p2_thumb = tex

	# Small corner portrait during the battle so each side is easy to identify.
	var hud_blocks := [
		[$UI/HUD/P1Block, "P1", Control.SIZE_SHRINK_BEGIN],
		[$UI/HUD/P2Block, "P2", Control.SIZE_SHRINK_END],
	]
	for entry in hud_blocks:
		var block: VBoxContainer = entry[0]
		var hname: String = entry[1]
		var align: int = entry[2]
		var hframe := PanelContainer.new()
		hframe.name = hname + "HudThumbFrame"
		hframe.custom_minimum_size = Vector2(48, 48)
		hframe.size_flags_horizontal = align
		var htex := TextureRect.new()
		htex.name = hname + "HudThumb"
		htex.custom_minimum_size = Vector2(42, 42)
		htex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		htex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		htex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		hframe.add_child(htex)
		block.add_child(hframe)
		block.move_child(hframe, 0)
		if hname == "P1":
			p1_hud_frame = hframe
			p1_hud_thumb = htex
		else:
			p2_hud_frame = hframe
			p2_hud_thumb = htex

	# Big winner portrait above the result banner.
	var hud: Control = $UI/HUD
	winner_portrait = PanelContainer.new()
	winner_portrait.name = "WinnerPortrait"
	winner_portrait.anchor_left = 0.5
	winner_portrait.anchor_top = 0.5
	winner_portrait.anchor_right = 0.5
	winner_portrait.anchor_bottom = 0.5
	winner_portrait.offset_left = -86.0
	winner_portrait.offset_top = -226.0
	winner_portrait.offset_right = 86.0
	winner_portrait.offset_bottom = -54.0
	winner_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	winner_portrait.visible = false
	hud.add_child(winner_portrait)
	winner_portrait_image = TextureRect.new()
	winner_portrait_image.name = "WinnerPortraitImage"
	winner_portrait_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	winner_portrait_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	winner_portrait_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	winner_portrait_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	winner_portrait.add_child(winner_portrait_image)

	# Suerte y truco de cada jugador bajo las barras del HUD.
	var p1_block: VBoxContainer = $UI/HUD/P1Block
	var p2_block: VBoxContainer = $UI/HUD/P2Block
	p1_luck_label = _make_luck_label("P1Luck")
	p2_luck_label = _make_luck_label("P2Luck")
	p1_block.add_child(p1_luck_label)
	p2_block.add_child(p2_luck_label)

	# Aviso central de truco/golpe de suerte.
	trick_label = Label.new()
	trick_label.name = "TrickLabel"
	trick_label.anchor_left = 0.5
	trick_label.anchor_right = 0.5
	trick_label.offset_left = -300.0
	trick_label.offset_right = 300.0
	trick_label.offset_top = 210.0
	trick_label.offset_bottom = 244.0
	trick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trick_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	trick_label.add_theme_font_override("font", UiTheme.bold())
	trick_label.add_theme_font_size_override("font_size", 16)
	trick_label.add_theme_constant_override("outline_size", 8)
	trick_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05, 0.95))
	trick_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trick_label.visible = false
	hud.add_child(trick_label)

	# Rasgo del estadio activo, bajo el marcador.
	stadium_trait_label = Label.new()
	stadium_trait_label.name = "StadiumTraitLabel"
	stadium_trait_label.anchor_left = 0.5
	stadium_trait_label.anchor_right = 0.5
	stadium_trait_label.offset_left = -300.0
	stadium_trait_label.offset_right = 300.0
	stadium_trait_label.offset_top = 110.0
	stadium_trait_label.offset_bottom = 132.0
	stadium_trait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stadium_trait_label.add_theme_font_override("font", UiTheme.semibold())
	stadium_trait_label.add_theme_font_size_override("font_size", 13)
	stadium_trait_label.add_theme_color_override("font_color", Color(0.70, 0.82, 0.98, 1.0))
	stadium_trait_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(stadium_trait_label)

func _make_luck_label(node_name: String) -> Label:
	var l := Label.new()
	l.name = node_name
	l.add_theme_font_override("font", UiTheme.semibold())
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.78, 0.84, 0.95, 1.0))
	return l

func _style_portrait(frame: PanelContainer, border_color: Color, width: int = 2, radius: int = 12, margin: float = 3.0, shadow: bool = false) -> void:
	if frame == null:
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.025, 0.035, 0.055, 0.96)
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(width)
	sb.border_color = border_color
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = margin
	sb.content_margin_bottom = margin
	if shadow:
		sb.shadow_color = Color(border_color.r, border_color.g, border_color.b, 0.45)
		sb.shadow_size = 14
	frame.add_theme_stylebox_override("panel", sb)

func _apply_blade_thumb(tex: TextureRect, frame: PanelContainer, blade: Dictionary) -> void:
	if tex == null:
		return
	var path := str(blade.get("thumb", ""))
	if path != "" and ResourceLoader.exists(path):
		tex.texture = load(path) as Texture2D
	else:
		tex.texture = null
	if frame != null:
		_style_portrait(frame, UiTheme.type_color(str(blade["type"])))

## Icono de 36 px del thumbnail del elemento, para las listas desplegables
## (el PopupMenu no tiene tope de ancho de icono, hay que escalarlo antes).
var _list_icon_cache: Dictionary = {}

func _list_icon(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	if _list_icon_cache.has(path):
		return _list_icon_cache[path]
	var src := load(path) as Texture2D
	if src == null:
		return null
	var img := src.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.resize(36, 36, Image.INTERPOLATE_LANCZOS)
	var out := ImageTexture.create_from_image(img)
	_list_icon_cache[path] = out
	return out

## R24: miniatura 36 px para la lista desplegable y 160 px para la vista previa.
func _stadium_list_icon(index: int) -> Texture2D:
	return _list_icon("res://ui/stadiums/st_%d.png" % index)

func _stadium_thumb_tex(index: int) -> Texture2D:
	var path := "res://ui/stadiums/st_%d.png" % index
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

func _apply_stadium_thumb(index: int) -> void:
	if stadium_thumb == null:
		return
	var t := _stadium_thumb_tex(clampi(index, 0, StadiumDefs.THEMES.size() - 1))
	stadium_thumb.texture = t
	stadium_thumb.visible = t != null

## Al pasar por la lista desplegable se ve el nombre del elemento en el status
## y su thumbnail grande en el marco del jugador (vuelve al elegido al cerrar).
func _preview_selector(which: String, index: int) -> void:
	_show_selector_info(which, index)
	if which == "p2":
		p2_preview.visible = index != models.size()
		p2_thumb.visible = p2_preview.visible
		if not p2_preview.visible:
			return
	match which:
		"p1", "p2":
			_preview_preview(which, index)
			var m: Dictionary = models[clampi(index, 0, models.size() - 1)]
			if which == "p1":
				_apply_blade_thumb(p1_thumb, p1_thumb_frame, m)
			else:
				_apply_blade_thumb(p2_thumb, p2_thumb_frame, m)
		"stadium":
			_apply_stadium_thumb(index)
		"launcher":
			var l: Dictionary = LAUNCHER_TYPES[clampi(index, 0, LAUNCHER_TYPES.size() - 1)]
			if launcher_thumb != null:
				var lp := str(l.get("thumb", ""))
				launcher_thumb.texture = (load(lp) as Texture2D) if lp != "" and ResourceLoader.exists(lp) else null
			if launcher_thumb_frame != null:
				_style_portrait(launcher_thumb_frame, l["accent"])

func _apply_launcher_thumb() -> void:
	var lt := _current_launcher()
	if launcher_thumb != null:
		var path := str(lt.get("thumb", ""))
		if path != "" and ResourceLoader.exists(path):
			launcher_thumb.texture = load(path) as Texture2D
		else:
			launcher_thumb.texture = null
	if launcher_thumb_frame != null:
		_style_portrait(launcher_thumb_frame, lt["accent"])

func _show_winner_portrait(blade: Dictionary, accent: Color) -> void:
	if winner_portrait == null or winner_portrait_image == null:
		return
	# R22: posición base del retrato (sobre el titular, sin taparlo).
	winner_portrait.offset_left = -86.0
	winner_portrait.offset_top = -226.0
	winner_portrait.offset_right = 86.0
	winner_portrait.offset_bottom = -54.0
	var path := str(blade.get("thumb", ""))
	if path != "" and ResourceLoader.exists(path):
		winner_portrait_image.texture = load(path) as Texture2D
	else:
		winner_portrait_image.texture = null
	_style_portrait(winner_portrait, accent, 4, 20, 8.0, true)
	winner_portrait.visible = true
	winner_portrait.scale = Vector2(0.72, 0.72)
	var tween := winner_portrait.create_tween()
	tween.tween_property(winner_portrait, "scale", Vector2.ONE, 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func _hide_winner_portrait() -> void:
	if winner_portrait != null:
		winner_portrait.visible = false
		winner_portrait.scale = Vector2.ONE

## Crea los reproductores de SFX (pool de 6 para solapar impactos) y el bucle
## del giro. Todo se genera en codigo, sin assets.
func _build_audio() -> void:
	_audio_rng.seed = 90210
	if sfx_players.is_empty():
		for i in 6:
			var p := AudioStreamPlayer.new()
			p.name = "Sfx%d" % i
			p.volume_db = -6.0
			add_child(p)
			sfx_players.append(p)
	if spin_player == null:
		spin_player = AudioStreamPlayer.new()
		spin_player.name = "SpinLoop"
		spin_player.stream = AudioBank.get_stream("spin_loop")
		spin_player.volume_db = -80.0
		add_child(spin_player)
	if melody_player == null:
		melody_player = AudioStreamPlayer.new()
		melody_player.name = "ResultMelody"
		melody_player.volume_db = -6.0
		add_child(melody_player)

## Dispara un efecto. gain_db ajusta el volumen y pitch la velocidad.
func play_sfx(cue: String, gain_db: float = 0.0, pitch: float = 1.0) -> void:
	sfx_events += 1
	if audio_muted or sfx_players.is_empty():
		return
	var stream: AudioStream = AudioBank.get_stream(cue)
	if stream == null:
		return
	var p: AudioStreamPlayer = sfx_players[_sfx_next % sfx_players.size()]
	_sfx_next += 1
	p.stream = stream
	p.volume_db = -7.0 + gain_db
	p.pitch_scale = pitch
	p.play()

## Silencia o reactiva todo el audio (tecla M).
func toggle_audio() -> void:
	audio_muted = not audio_muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), audio_muted)
	if audio_muted:
		for p in sfx_players:
			p.stop()
		if spin_player != null:
			spin_player.stop()

## Melodía de resultado (R23): victoria/derrota de partida, con su propio
## reproductor para que no se corte al mezclar SFX. En 2P se mide desde P1.
func play_melody(cue: String) -> void:
	melody_events += 1
	if melody_player == null:
		return
	var stream: AudioStream = AudioBank.get_stream(cue)
	if stream == null:
		return
	if melody_player.playing:
		melody_player.stop()
	melody_player.stream = stream
	melody_player.volume_db = -3.0
	melody_player.pitch_scale = 1.0
	melody_player.play()

func _stop_melody() -> void:
	if melody_player != null and melody_player.playing:
		melody_player.stop()

func _play_result_melody(winner: String) -> void:
	if winner == "P1":
		play_melody("victory")
	else:
		play_melody("defeat")

## Impacto bey-bey: el volumen y el tono salen de la velocidad de cierre real.
## R44: golpe hueco contra el plastico del muro.
func _on_bey_wall_hit(_bey: Node, speed: float) -> void:
	if state != State.BATTLE:
		return
	var k := clampf(speed / 7.0, 0.0, 1.0)
	play_sfx("wall_hit", lerpf(-9.0, -2.0, k), _audio_rng.randf_range(0.92, 1.08))
	if speed > 4.5 and camera_rig != null and camera_rig.has_method("punch"):
		camera_rig.punch(0.025)

## R41: golpe seco y sacudida suave al tocar el cuenco tras el lanzamiento.
func _on_bey_landed(_bey: Node) -> void:
	if state != State.BATTLE:
		return
	play_sfx("hit_light", -7.0, 0.72)
	if camera_rig != null and camera_rig.has_method("punch"):
		camera_rig.punch(0.045)

func _on_bey_hit(_bey: Node, impact_speed: float) -> void:
	var speed := maxf(impact_speed, 0.0)
	var heavy := speed >= GameConfig.IMPACT_HEAVY_THRESHOLD
	var t := clampf(speed / 12.0, 0.0, 1.0)
	var jitter := _audio_rng.randf_range(0.94, 1.06)
	if heavy and camera_rig != null and camera_rig.has_method("punch"):
		camera_rig.punch(CAM_PUNCH_HEAVY * lerpf(0.7, 1.0, t))
	if heavy:
		play_sfx("hit_heavy", lerpf(-3.0, 2.0, t), jitter)
	else:
		play_sfx("hit_light", lerpf(-9.0, -1.0, t), jitter)
	if impact_notice != null and state == State.BATTLE:
		impact_notice.text = "GOLPE FUERTE" if heavy else ("ROCE" if speed < GameConfig.IMPACT_GRAZE_THRESHOLD else "IMPACTO")
		impact_notice.add_theme_color_override("font_color", Color(1.0, 0.63, 0.25) if heavy else Color(0.82, 0.92, 1.0))
		impact_notice.visible = true
		_impact_notice_timer = GameConfig.IMPACT_NOTICE_DURATION

func _on_bey_knocked_out(bey: Node) -> void:
	if bey == null:
		return
	if str(bey.finish_type) == "BURST":
		return
	play_sfx("out", 0.0, 1.0)

## Mezcla del bucle de giro: suena en combate y sigue el giro del mas rapido.
func _update_audio(delta: float) -> void:
	if spin_player == null:
		return
	var target := 0.0
	var ratio := 0.0
	if not audio_muted and state == State.BATTLE:
		if not p1.out_of_play:
			ratio = maxf(ratio, float(p1.get_spin_ratio()))
		if not p2.out_of_play:
			ratio = maxf(ratio, float(p2.get_spin_ratio()))
		if ratio > 0.02:
			target = ratio
	_spin_loop_gain = lerpf(_spin_loop_gain, target, clampf(delta * 6.0, 0.0, 1.0))
	if _spin_loop_gain <= 0.01:
		if spin_player.playing:
			spin_player.stop()
		return
	if not spin_player.playing:
		spin_player.play()
	spin_player.volume_db = lerpf(-30.0, -13.0, _spin_loop_gain)
	spin_player.pitch_scale = lerpf(0.70, 1.35, _spin_loop_gain)

## Preview grande de las blades en el menú (mitad derecha). Se actualiza con
## la selección, con el hover del popup y con el CPU cuando ya esté implementado.
func _build_blade_previews() -> void:
	previews_root = CenterContainer.new()
	previews_root.name = "BladePreviews"
	previews_root.anchors_preset = Control.PRESET_FULL_RECT
	previews_root.offset_left = 628.0
	previews_root.offset_top = 16.0
	previews_root.offset_right = -12.0
	previews_root.offset_bottom = -12.0
	previews_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	previews_root.theme = UiTheme.build()
	$UI.add_child(previews_root)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	previews_root.add_child(hbox)
	p1_preview = BladePreview.new()
	p1_preview.name = "P1Preview"
	p1_preview.custom_minimum_size = Vector2(312, 470)
	hbox.add_child(p1_preview)
	p2_preview = BladePreview.new()
	p2_preview.name = "P2Preview"
	p2_preview.custom_minimum_size = Vector2(312, 470)
	hbox.add_child(p2_preview)
	previews_root.visible = false
	_update_previews()

func _update_previews() -> void:
	if p1_preview == null or p2_preview == null:
		return
	var m1: Dictionary = models[clampi(p1_select.selected, 0, models.size() - 1)]
	var m2: Dictionary = models[clampi(_rival_index(), 0, models.size() - 1)]
	p1_preview.setup(m1, "P1 · TU BLADE", Color(0.20, 0.85, 1.0, 1.0))
	var p2_title := "P2 · RIVAL" if mode_select != null and mode_select.selected == 1 else "CPU · RIVAL"
	p2_preview.visible = p2_select.selected != models.size()
	p2_thumb.visible = p2_preview.visible
	p2_preview.setup(m2, p2_title, Color(1.0, 0.62, 0.25, 1.0))

func _preview_preview(which: String, index: int) -> void:
	if p1_preview == null or p2_preview == null:
		return
	var m: Dictionary = models[clampi(index, 0, models.size() - 1)]
	if which == "p1":
		p1_preview.setup(m, "P1 · PREVISUALIZAR", Color(0.20, 0.85, 1.0, 1.0))
	elif which == "p2":
		p2_preview.setup(m, "P2 · PREVISUALIZAR", Color(1.0, 0.62, 0.25, 1.0))

func _on_stadium_selected(index: int) -> void:
	_apply_stadium_thumb(index)
	if stadium_node == null:
		return
	var safe_index := clampi(index, 0, StadiumDefs.THEMES.size() - 1)
	if stadium_select != null and stadium_select.selected != safe_index:
		stadium_select.selected = safe_index
	var old: Node = stadium_node
	var inst: Node = load("res://scenes/stadium.tscn").instantiate()
	inst.theme = clampi(index, 0, StadiumDefs.THEMES.size() - 1)
	inst.name = "Stadium"
	add_child(inst)
	stadium_node = inst
	remove_child(old)
	old.queue_free()
	# Los trompos copian el radio y la altura del cuenco al cargar el modelo.
	p1.load_model(p1.model_path, p1.model_scale)
	p2.load_model(p2.model_path, p2.model_scale)
	_fit_camera_to_stadium()
	_apply_stadium_traits()
	play_sfx("ui_tick", -4.0, 1.0)
	var t: Dictionary = StadiumDefs.THEMES[clampi(index, 0, StadiumDefs.THEMES.size() - 1)]
	status_label.text = "Estadio: %s — %s" % [str(t["name"]), str(t.get("desc", ""))]
	_refresh_stadium_label()

func _on_height_selected(index: int) -> void:
	launch_height_cm = int(LAUNCH_HEIGHTS_CM[clampi(index, 0, LAUNCH_HEIGHTS_CM.size() - 1)])
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()
	else:
		_refresh_charge_status()

func _apply_theme() -> void:
	var ui_theme := UiTheme.build()
	$UI/Panel.theme = ui_theme
	$UI/HUD.theme = ui_theme
	_build_perfect_zone()

	var title: Label = $UI/Panel/VBox/Title
	title.add_theme_font_override("font", UiTheme.bold())
	# R22: 32 px (antes 38) para que el panel quepa de alto en 1280x720.
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 1))

	var subtitle: Label = $UI/Panel/VBox/Subtitle
	subtitle.add_theme_font_override("font", UiTheme.semibold())
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.50, 0.82, 1.0, 1.0))

	for row_path in ["UI/Panel/VBox/ModeRow/ModeLabel", "UI/Panel/VBox/HeightRow/HeightLabel", "UI/Panel/VBox/StadiumRow/StadiumLabel", "UI/Panel/VBox/LauncherRow/LauncherLabel", "UI/Panel/VBox/P1Row/P1Label", "UI/Panel/VBox/P2Row/P2Label"]:
		var row_label := get_node_or_null(row_path) as Label
		if row_label != null:
			row_label.add_theme_font_override("font", UiTheme.semibold())
			row_label.add_theme_font_size_override("font_size", 14)
			row_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
			row_label.text = row_label.text.to_upper()

	score_hud.add_theme_font_override("font", UiTheme.bold())
	score_hud.add_theme_font_size_override("font_size", 40)
	score_hud.add_theme_color_override("font_color", Color(1, 1, 1, 1))

	for name_label in [p1_name_label, p2_name_label]:
		name_label.add_theme_font_override("font", UiTheme.semibold())
		name_label.add_theme_font_size_override("font_size", 22)
	for type_label in [p1_type_label, p2_type_label]:
		type_label.add_theme_font_override("font", UiTheme.bold())
		type_label.add_theme_font_size_override("font_size", 15)
	for info_label in [p1_info, p2_info]:
		info_label.add_theme_font_size_override("font_size", 14)
		info_label.add_theme_color_override("font_color", Color(0.72, 0.78, 0.88, 1.0))
		info_label.add_theme_constant_override("line_spacing", 0)

	hint_label.add_theme_font_override("font", UiTheme.semibold())
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", UiTheme.TEXT)
	hint_label.add_theme_constant_override("outline_size", 4)
	hint_label.add_theme_color_override("font_outline_color", Color(0.0, 0.02, 0.04, 0.9))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	# Dos líneas reservadas siempre: el nombre del elemento (estadio/lanzador/
	# blade) entra completo sin empujar el título fuera del panel.
	# R22: 42 px (eran 46) tras medir 704 px de alto mínimo en un viewport de 680.
	status_label.custom_minimum_size = Vector2(0, 42)
	var charge_label := get_node_or_null("UI/HUD/ChargeStatus") as Label
	if charge_label != null:
		charge_label.add_theme_font_override("font", UiTheme.bold())
		charge_label.add_theme_font_size_override("font_size", 18)
		charge_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55, 1.0))

	result_label.add_theme_font_override("font", UiTheme.bold())
	result_label.add_theme_color_override("font_color", UiTheme.ACCENT)
	winner_label.add_theme_font_override("font", UiTheme.bold())
	winner_label.add_theme_font_size_override("font_size", 52)
	winner_label.add_theme_color_override("font_color", UiTheme.ACCENT)
	winner_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	winner_label.add_theme_constant_override("outline_size", 8)

	p1_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color(0.20, 0.85, 1.0)))
	p2_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color(1.0, 0.55, 0.15)))
	p2_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	p2_burst_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	p1_burst_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color(1.0, 0.78, 0.25)))
	p2_burst_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color(1.0, 0.78, 0.25)))
	power_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color(1.0, 0.80, 0.20)))

## Marcador con nombres de blade y forma de hoja (dibujado por ScoreBoard).
func _build_scoreboard() -> void:
	var hud: Control = $UI/HUD
	# Una sola franja une marcador y estados de ambos jugadores.
	var backdrop := ColorRect.new()
	backdrop.name = "UnifiedBattleHeader"
	backdrop.anchor_right = 1.0
	backdrop.offset_bottom = 108.0
	backdrop.color = Color(0.018, 0.03, 0.055, 0.82)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(backdrop)
	hud.move_child(backdrop, 0)
	$UI/HUD/P1Block.visible = false
	$UI/HUD/P2Block.visible = false
	battle_meter = BattleMeterView.new()
	battle_meter.name = "UnifiedBattleMeter"
	battle_meter.anchor_left = 0.0
	battle_meter.anchor_right = 1.0
	battle_meter.offset_top = 28.0
	battle_meter.offset_bottom = 74.0
	battle_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(battle_meter)
	# R29 (V2): los avisos de impacto viven en una banda centrada bajo el
	# marcador; antes se apoyaban sobre las barras de giro de cada jugador.
	impact_notice = Label.new()
	impact_notice.name = "ImpactNotice"
	impact_notice.anchor_left = 0.5
	impact_notice.anchor_right = 0.5
	impact_notice.offset_left = -300.0
	impact_notice.offset_right = 300.0
	impact_notice.offset_top = 178.0
	impact_notice.offset_bottom = 208.0
	impact_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	impact_notice.add_theme_font_size_override("font_size", 18)
	impact_notice.add_theme_constant_override("outline_size", 4)
	impact_notice.add_theme_color_override("font_outline_color", Color.BLACK)
	impact_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	impact_notice.visible = false
	hud.add_child(impact_notice)
	last_spin_label = Label.new()
	last_spin_label.name = "LastSpinNotice"
	last_spin_label.anchor_left = 0.0
	last_spin_label.anchor_right = 1.0
	last_spin_label.offset_top = 132.0
	last_spin_label.offset_bottom = 174.0
	last_spin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	last_spin_label.add_theme_font_size_override("font_size", 30)
	last_spin_label.add_theme_constant_override("outline_size", 6)
	last_spin_label.add_theme_color_override("font_outline_color", Color.BLACK)
	last_spin_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_spin_label.visible = false
	hud.add_child(last_spin_label)
	var old_panel := get_node_or_null("UI/HUD/ScorePanel") as Control
	if old_panel != null:
		old_panel.visible = false
	score_root = Control.new()
	score_root.name = "ScoreBoardRoot"
	score_root.anchor_left = 0.5
	score_root.anchor_right = 0.5
	score_root.offset_left = -262.0
	score_root.offset_right = 262.0
	score_root.offset_top = 8.0
	score_root.offset_bottom = 108.0
	score_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(score_root)
	score_canvas = ScoreBoardCanvas.new()
	score_canvas.name = "BladeBoard"
	score_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	score_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	score_root.add_child(score_canvas)

	score_p1_name = _make_score_name("P1BladeName", HORIZONTAL_ALIGNMENT_LEFT, UiTheme.ACCENT)
	score_p1_name.offset_left = 40.0
	score_p1_name.offset_right = 240.0
	score_p1_name.offset_top = 13.0
	score_p1_name.offset_bottom = 37.0
	score_root.add_child(score_p1_name)

	score_p2_name = _make_score_name("P2BladeName", HORIZONTAL_ALIGNMENT_RIGHT, Color(1.0, 0.68, 0.32))
	score_p2_name.offset_left = 284.0
	score_p2_name.offset_right = 484.0
	score_p2_name.offset_top = 13.0
	score_p2_name.offset_bottom = 37.0
	score_root.add_child(score_p2_name)

	score_p1_value = _make_score_value("P1Score", UiTheme.ACCENT)
	score_p1_value.offset_left = 36.0
	score_p1_value.offset_right = 228.0
	score_p1_value.offset_top = 30.0
	score_p1_value.offset_bottom = 96.0
	score_root.add_child(score_p1_value)

	score_p2_value = _make_score_value("P2Score", Color(1.0, 0.68, 0.32))
	score_p2_value.offset_left = 296.0
	score_p2_value.offset_right = 488.0
	score_p2_value.offset_top = 30.0
	score_p2_value.offset_bottom = 96.0
	score_root.add_child(score_p2_value)

	var vs := Label.new()
	vs.name = "VsLabel"
	vs.text = "VS"
	vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vs.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vs.add_theme_font_override("font", UiTheme.bold())
	vs.add_theme_font_size_override("font_size", 17)
	vs.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42, 1.0))
	vs.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05, 0.95))
	vs.add_theme_constant_override("outline_size", 4)
	vs.offset_left = 228.0
	vs.offset_right = 296.0
	vs.offset_top = 38.0
	vs.offset_bottom = 68.0
	vs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	score_root.add_child(vs)
	_set_scoreboard()

func _make_score_name(node_name: String, align: int, color: Color) -> Label:
	var l := Label.new()
	l.name = node_name
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiTheme.semibold())
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.015, 0.02, 0.035, 0.95))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _make_score_value(node_name: String, color: Color) -> Label:
	var l := Label.new()
	l.name = node_name
	l.text = "0"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiTheme.bold())
	l.add_theme_font_size_override("font_size", 46)
	l.add_theme_color_override("font_color", Color(0.97, 0.99, 1.0, 1.0))
	l.add_theme_color_override("font_outline_color", Color(0.01, 0.02, 0.04, 0.95))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_shadow_color", Color(color.r, color.g, color.b, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _score_name_size(n: int) -> int:
	if n <= 12:
		return 16
	if n <= 15:
		return 14
	if n <= 19:
		return 12
	return 11

func _set_scoreboard() -> void:
	if score_p1_name == null or score_p1_value == null:
		return
	var m1: Dictionary = models[clampi(p1_select.selected, 0, models.size() - 1)]
	var m2: Dictionary = models[clampi(_rival_index(), 0, models.size() - 1)]
	var n1 := "P1 · " + str(m1.get("name", "P1")).to_upper()
	var n2 := "P2 · " + str(m2.get("name", "P2")).to_upper()
	score_p1_name.text = n1
	score_p2_name.text = n2
	score_p1_name.add_theme_font_size_override("font_size", _score_name_size(n1.length()))
	score_p2_name.add_theme_font_size_override("font_size", _score_name_size(n2.length()))
	score_p1_value.text = str(p1_score)
	score_p2_value.text = str(p2_score)
	var leader := Color(1.0, 0.78, 0.25)
	var normal := Color(0.97, 0.99, 1.0)
	score_p1_value.add_theme_color_override("font_color", leader if p1_score > p2_score else normal)
	score_p2_value.add_theme_color_override("font_color", leader if p2_score > p1_score else normal)
	# Texto accesible/compatibilidad con el Label original (oculto).
	score_hud.text = "%s %d - %d %s" % [str(m1.get("name", "P1")), p1_score, p2_score, str(m2.get("name", "P2"))]

## R29 (J1): marca de caida. Un aro plano sobre el cuenco en el punto exacto
## que da `predict_landing`, con el color del jugador. Se refresca mientras se
## apunta, asi que el angulo y la altura tienen consecuencia visible.
func _build_landing_markers() -> void:
	for old in _landing_markers:
		if old != null and is_instance_valid(old):
			remove_child(old)
			old.queue_free()
	_landing_markers.clear()
	for i in 2:
		var mi := MeshInstance3D.new()
		mi.name = "LandingMarkerP%d" % (i + 1)
		var torus := TorusMesh.new()
		torus.inner_radius = 0.085
		torus.outer_radius = 0.13
		torus.rings = 24
		torus.ring_segments = 8
		mi.mesh = torus
		var col := Color(0.25, 0.90, 1.0) if i == 0 else Color(1.0, 0.55, 0.20)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 1.8
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		_landing_markers.append(mi)

## Punto de caida previsto para un jugador con su angulo, altura y carga.
func _landing_point(player: int) -> Vector3:
	var bey: Node = p1 if player == 1 else p2
	if bey == null or not bey.has_method("predict_landing"):
		return Vector3.ZERO
	var charging := p1_charging if player == 1 else p2_charging
	var charge_t := p1_charge_time if player == 1 else p2_charge_time
	var power := _power_from_charge(charge_t) if charging else MIN_POWER
	power *= float(_current_launcher()["power"])
	return bey.predict_landing(_launch_dir(player), power, _spawn_for(player))

func _update_landing_markers() -> void:
	var in_ready: bool = state == State.READY_P1 or state == State.READY_P2
	for i in 2:
		if i >= _landing_markers.size():
			continue
		var mi := _landing_markers[i]
		if mi == null or not is_instance_valid(mi):
			continue
		mi.visible = in_ready
		if not in_ready:
			continue
		var p := _landing_point(i + 1)
		mi.position = Vector3(p.x, p.y + 0.012, p.z)
		mi.rotation.x = PI * 0.5
		mi.rotation.y = 0.0

func _build_launchers() -> void:
	_arrow = null
	_arrow_head = null
	for old in [p1_launcher, p2_launcher, p1_launcher_fx, p2_launcher_fx]:
		if old != null and is_instance_valid(old):
			remove_child(old)
			old.queue_free()
	p1_launcher = _build_launcher(-1)
	p2_launcher = _build_launcher(1)
	add_child(p1_launcher)
	add_child(p2_launcher)
	p1_launcher_fx = _build_launcher_fx()
	p2_launcher_fx = _build_launcher_fx()
	add_child(p1_launcher_fx)
	add_child(p2_launcher_fx)

func _launcher_metal() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.22, 0.28)
	m.metallic = 0.78
	m.roughness = 0.34
	return m

func _launcher_steel() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.48, 0.50, 0.56)
	m.metallic = 0.9
	m.roughness = 0.24
	return m

func _launcher_rubber() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.045, 0.055)
	m.metallic = 0.0
	m.roughness = 0.85
	return m

func _launcher_gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = _current_launcher()["accent"]
	m.metallic = 0.7
	m.roughness = 0.28
	return m

func _launcher_glow() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var g: Color = _current_launcher()["glow"]
	m.albedo_color = g.lightened(0.18)
	m.emission_enabled = true
	m.emission = g
	m.emission_energy_multiplier = 2.5
	m.roughness = 0.4
	return m

func _launcher_part(root: Node3D, mesh: Mesh, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	root.add_child(mi)
	return mi

func _launcher_cylinder(radius: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 32
	return c

func _launcher_cone(bottom_radius: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = bottom_radius
	c.height = height
	c.radial_segments = 32
	return c

func _launcher_torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	return t

func _build_launcher(side: int) -> Node3D:
	var root := Node3D.new()
	root.name = "LauncherP%d" % (1 if side < 0 else 2)
	root.position = Vector3(0.0, LAUNCHER_Y, float(side) * LAUNCHER_OUT_Z)
	root.rotation.y = -PI * 0.5 if side < 0 else PI * 0.5

	var metal := _launcher_metal()
	var steel := _launcher_steel()
	var rubber := _launcher_rubber()
	var gold := _launcher_gold()
	var glow := _launcher_glow()

	_launcher_part(root, _launcher_cylinder(0.45, 0.08), Vector3(0.0, -0.19, 0.0), Vector3.ZERO, rubber)
	_launcher_part(root, _launcher_cylinder(0.40, 0.24), Vector3(0.0, -0.11, 0.0), Vector3.ZERO, metal)
	_launcher_part(root, _launcher_cylinder(0.35, 0.05), Vector3(0.0, 0.015, 0.0), Vector3.ZERO, steel)
	_launcher_part(root, _launcher_torus(0.35, 0.40), Vector3(0.0, 0.045, 0.0), Vector3.ZERO, gold)

	_launcher_part(root, _launcher_cylinder(0.10, 0.46), Vector3(-0.28, 0.10, 0.0), Vector3.ZERO, steel)
	_launcher_part(root, _launcher_cylinder(0.14, 0.10), Vector3(-0.28, 0.34, 0.0), Vector3.ZERO, metal)

	_launcher_part(root, _launcher_cylinder(0.11, 1.16), Vector3(0.45, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), metal)
	_launcher_part(root, _launcher_cylinder(0.085, 1.02), Vector3(0.45, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), rubber)
	_launcher_part(root, _launcher_torus(0.10, 0.155), Vector3(0.0, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), steel)
	_launcher_part(root, _launcher_torus(0.10, 0.155), Vector3(1.0, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), gold)

	_launcher_part(root, _launcher_cone(0.14, 0.24), Vector3(1.13, 0.17, 0.0), Vector3(0.0, 0.0, -PI * 0.5), steel)
	_launcher_part(root, _launcher_torus(0.12, 0.17), Vector3(1.24, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), glow)
	_launcher_part(root, _launcher_cylinder(0.09, 0.035), Vector3(1.27, 0.17, 0.0), Vector3(0.0, 0.0, -PI * 0.5), glow)

	var slider := Node3D.new()
	slider.name = "Slider"
	slider.position = Vector3(0.28, 0.17, 0.0)
	root.add_child(slider)
	_launcher_part(slider, _launcher_cylinder(0.065, 0.9), Vector3.ZERO, Vector3(0.0, 0.0, -PI * 0.5), steel)
	_launcher_part(slider, _launcher_cylinder(0.12, 0.26), Vector3(-0.30, 0.0, 0.0), Vector3.ZERO, rubber)
	_launcher_part(slider, _launcher_cylinder(0.14, 0.10), Vector3(-0.30, 0.0, 0.0), Vector3.ZERO, gold)

	var trigger := Node3D.new()
	trigger.name = "Trigger"
	trigger.position = Vector3(0.12, 0.30, 0.20)
	root.add_child(trigger)
	_launcher_part(trigger, _launcher_cylinder(0.055, 0.22), Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0), metal)

	# Grip behind the trigger: a real launcher is held, not just a barrel.
	var grip := Node3D.new()
	grip.name = "Grip"
	grip.position = Vector3(-0.58, -0.04, 0.0)
	root.add_child(grip)
	var core := BoxMesh.new()
	core.size = Vector3(0.16, 0.42, 0.26)
	_launcher_part(grip, core, Vector3.ZERO, Vector3.ZERO, metal)
	var grip_rubber := BoxMesh.new()
	grip_rubber.size = Vector3(0.18, 0.34, 0.24)
	_launcher_part(grip, grip_rubber, Vector3(0.0, -0.05, 0.0), Vector3.ZERO, _launcher_rubber())
	var ridge := BoxMesh.new()
	ridge.size = Vector3(0.20, 0.045, 0.26)
	_launcher_part(grip, ridge, Vector3(0.0, 0.11, 0.0), Vector3.ZERO, _launcher_steel())

	# Loading pin: slides forward as the blade is charged, retracts at launch.
	var pin := Node3D.new()
	pin.name = "LoadingPin"
	pin.position = Vector3(1.06, 0.17, 0.0)
	root.add_child(pin)
	_launcher_part(pin, _launcher_cylinder(0.045, 0.22), Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.5), _launcher_steel())

	# Small power LED on the body.
	var led := MeshInstance3D.new()
	led.name = "PowerLED"
	led.mesh = _launcher_cylinder(0.035, 0.02)
	led.position = Vector3(0.78, 0.31, 0.12)
	led.rotation = Vector3(0.0, 0.0, PI * 0.5)
	led.material_override = _launcher_glow()
	root.add_child(led)

	_launcher_part(root, _launcher_cylinder(0.30, 0.025), Vector3(0.0, 0.055, 0.0), Vector3.ZERO, gold)

	# Franjas luminosas y luz de acento para que el lanzador se lea siempre.
	var strip := BoxMesh.new()
	strip.size = Vector3(0.44, 0.024, 0.05)
	_launcher_part(root, strip, Vector3(0.10, 0.30, 0.21), Vector3.ZERO, glow)
	_launcher_part(root, strip, Vector3(0.10, 0.30, -0.21), Vector3.ZERO, glow)
	var rim_light := OmniLight3D.new()
	rim_light.name = "RimLight"
	rim_light.position = Vector3(-0.35, 0.55, 0.0)
	rim_light.light_color = _current_launcher()["glow"]
	rim_light.light_energy = 0.35
	rim_light.omni_range = 1.8
	rim_light.shadow_enabled = false
	root.add_child(rim_light)

	var lt := _current_launcher()
	var variant := str(lt.get("id", "standard"))
	if variant == "turbo":
		# Turbo: side vents, rear exhaust and a bigger muzzle collar.
		var vent := BoxMesh.new()
		vent.size = Vector3(0.36, 0.055, 0.09)
		_launcher_part(root, vent, Vector3(0.26, 0.25, 0.29), Vector3.ZERO, metal)
		_launcher_part(root, vent, Vector3(0.26, 0.25, -0.29), Vector3.ZERO, metal)
		var vent_glow := BoxMesh.new()
		vent_glow.size = Vector3(0.24, 0.025, 0.105)
		_launcher_part(root, vent_glow, Vector3(0.26, 0.25, 0.29), Vector3.ZERO, glow)
		_launcher_part(root, vent_glow, Vector3(0.26, 0.25, -0.29), Vector3.ZERO, glow)
		_launcher_part(root, _launcher_cylinder(0.075, 0.22), Vector3(-0.16, 0.27, 0.0), Vector3(0.0, 0.0, PI * 0.5), glow)
		_launcher_part(root, _launcher_torus(0.16, 0.215), Vector3(1.10, 0.17, 0.0), Vector3(0.0, 0.0, PI * 0.5), gold)
	elif variant == "precision":
		# Precisión: top rail, forward sight and a cyan muzzle brake.
		var rail := BoxMesh.new()
		rail.size = Vector3(0.46, 0.035, 0.055)
		_launcher_part(root, rail, Vector3(0.28, 0.31, 0.0), Vector3.ZERO, steel)
		var sight := BoxMesh.new()
		sight.size = Vector3(0.22, 0.05, 0.12)
		_launcher_part(root, sight, Vector3(1.12, 0.30, 0.0), Vector3.ZERO, steel)
		_launcher_part(root, _launcher_torus(0.055, 0.085), Vector3(1.05, 0.31, 0.0), Vector3(0.0, 0.0, PI * 0.5), gold)
		var pad := BoxMesh.new()
		pad.size = Vector3(0.30, 0.11, 0.045)
		_launcher_part(root, pad, Vector3(0.20, 0.19, 0.34), Vector3.ZERO, gold)
		_launcher_part(root, pad, Vector3(0.20, 0.19, -0.34), Vector3.ZERO, gold)
	return root

## Charge glow and muzzle flash for one launcher. Kept on its own node so
## the flash still plays when the launcher hides at launch.
func _build_launcher_fx() -> Node3D:
	var root := Node3D.new()
	root.name = "LauncherFX"
	var glow := _launcher_glow()

	var nozzle := MeshInstance3D.new()
	nozzle.name = "NozzleGlow"
	nozzle.mesh = _launcher_cylinder(0.10, 0.04)
	nozzle.position = Vector3(1.30, 0.17, 0.0)
	nozzle.rotation = Vector3(0.0, 0.0, -PI * 0.5)
	nozzle.material_override = glow
	nozzle.visible = false
	root.add_child(nozzle)

	var ring := MeshInstance3D.new()
	ring.name = "MuzzleRing"
	ring.mesh = _launcher_torus(0.12, 0.18)
	ring.position = Vector3(1.26, 0.17, 0.0)
	ring.rotation = Vector3(0.0, 0.0, PI * 0.5)
	ring.material_override = glow
	ring.visible = false
	root.add_child(ring)

	var nozzle_light := OmniLight3D.new()
	nozzle_light.name = "NozzleLight"
	nozzle_light.position = Vector3(1.30, 0.28, 0.0)
	nozzle_light.light_color = _current_launcher()["glow"]
	nozzle_light.light_energy = 0.0
	nozzle_light.omni_range = 3.0
	nozzle_light.shadow_enabled = false
	nozzle_light.visible = false
	root.add_child(nozzle_light)

	var charge_glow := MeshInstance3D.new()
	charge_glow.name = "ChargeGlow"
	charge_glow.mesh = _launcher_torus(0.13, 0.19)
	charge_glow.position = Vector3(0.45, 0.17, 0.0)
	charge_glow.rotation = Vector3(0.0, 0.0, PI * 0.5)
	charge_glow.material_override = glow
	charge_glow.visible = false
	root.add_child(charge_glow)

	var charge_light := OmniLight3D.new()
	charge_light.name = "ChargeLight"
	charge_light.position = Vector3(0.45, 0.32, 0.0)
	charge_light.light_color = _current_launcher()["glow"]
	charge_light.light_energy = 0.0
	charge_light.omni_range = 2.0
	charge_light.shadow_enabled = false
	charge_light.visible = false
	root.add_child(charge_light)
	return root

func _apply_models() -> void:
	var m1 = models[p1_select.selected]
	var m2 = models[_rival_index()]
	if p1 and p1.has_method("load_model"):
		p1.set("model_tilt_degrees", m1.get("tilt", Vector3.ZERO))
		p1.load_model(m1["path"], m1.get("scale", 1.0))
		_apply_blade_stats(p1, m1)
	if p2 and p2.has_method("load_model"):
		p2.set("model_tilt_degrees", m2.get("tilt", Vector3.ZERO))
		p2.load_model(m2["path"], m2.get("scale", 1.0))
		_apply_blade_stats(p2, m2)
	p1_name_label.text = str(m1["name"]).to_upper()
	p2_name_label.text = str(m2["name"]).to_upper()
	p1_type_label.text = _type_text(m1) + " · GIRO"
	p2_type_label.text = _type_text(m2) + " · GIRO"
	p1_type_label.add_theme_color_override("font_color", UiTheme.type_color(str(m1["type"])))
	p2_type_label.add_theme_color_override("font_color", UiTheme.type_color(str(m2["type"])))
	p1_info.text = _blade_info(m1)
	p2_info.text = _blade_info(m2)
	_apply_stadium_traits()
	_refresh_stadium_label()
	_update_hud()
	_apply_blade_thumb(p1_thumb, p1_thumb_frame, m1)
	_apply_blade_thumb(p2_thumb, p2_thumb_frame, m2)
	_apply_blade_thumb(p1_hud_thumb, p1_hud_frame, m1)
	_apply_blade_thumb(p2_hud_thumb, p2_hud_frame, m2)
	_set_scoreboard()
	_update_previews()

func _apply_blade_stats(bey: Node, blade: Dictionary) -> void:
	bey.set("bey_type", str(blade["type"]))
	if not bey.has_method("apply_stats"):
		return
	# Legacy models have no X stats: keep the neutral physics setup.
	if str(blade["type"]) == "LEGADO":
		bey.call("reset_stats")
		return
	bey.call("apply_stats", float(blade["atk"]), float(blade["def"]), float(blade["sta"]), int(blade.get("ratchet", 4)))
	if bey.has_method("apply_recoil"):
		bey.call("apply_recoil", float(blade.get("recoil", 0.4)))
	if bey.has_method("set_spin_direction"):
		bey.call("set_spin_direction", float(blade.get("spin", 1)))
	if bey.has_method("set_mass_grams"):
		bey.call("set_mass_grams", float(blade.get("mass_g", 0.0)))
	if bey.has_method("apply_bit"):
		bey.call("apply_bit", str(blade.get("bit", "T")))
	bey.set("luck_stat", float(blade.get("luck", 50)))
	bey.set("trick_name", str(blade.get("trick", "")))
	bey.set("trick_kind", str(blade.get("trick_kind", "smash")))
	bey.set("trick_chance", float(blade.get("trick_chance", 0.13)))

## Aplica al fisica de ambos beys los rasgos del estadio activo.
func _apply_stadium_traits() -> void:
	var t: Dictionary = StadiumDefs.THEMES[0]
	if stadium_node != null and stadium_node.has_method("get_theme"):
		t = stadium_node.get_theme()
	for bey in [p1, p2]:
		if bey != null and bey.has_method("apply_stadium"):
			bey.call("apply_stadium", float(t.get("grip", 1.0)), float(t.get("wear", 1.0)), float(t.get("dash", 1.0)), float(t.get("bounce", 1.0)))

func _type_text(blade: Dictionary) -> String:
	var t := str(blade["type"])
	if t == "LEGADO":
		return "LEGADO · NO JUGABLE"
	var beats := str(Rules.TYPE_BEATS.get(t, ""))
	if beats != "":
		return "%s · FUERTE VS %s" % [t, beats]
	return t

func _blade_info(blade: Dictionary) -> String:
	var t := str(blade["type"])
	if t == "LEGADO":
		return "Sin estadísticas de Beyblade X\n+ %s\n- %s" % [str(blade["pro"]), str(blade["con"])]
	var line := "ATQ %d · DEF %d · RES %d · Bit %s · Suerte %d" % [int(blade["atk"]), int(blade["def"]), int(blade["sta"]), str(blade.get("bit", "-")), int(blade.get("luck", 50))]
	var trick_line := "Truco: %s (%s)" % [str(blade.get("trick", "-")), _trick_kind_label(str(blade.get("trick_kind", "smash")))]
	return "%s\n%s\n+ %s\n- %s" % [line, trick_line, str(blade["pro"]), str(blade["con"])]

func _trick_kind_label(kind: String) -> String:
	match kind:
		"smash": return "golpe +30 %"
		"guard": return "escuda 50 %"
		"drain": return "roba giro"
		"dash": return "impulso al centro"
		"ghost": return "esquiva 35 %"
	return kind

func _reset_match() -> void:
	if OS.get_cmdline_user_args().has("--traza-mando"):
		print("Vuelta al menu: marcador a 0-0 (era ", p1_score, "-", p2_score, ") estado ", state)
	p1_score = 0
	p2_score = 0
	match_over = false
	sudden_death_rounds = 0
	sudden_death_restart = false
	_exit_arm_t = 0.0
	_stop_melody()
	_set_scoreboard()
	_reset_battle()
	state = State.SELECT
	_update_status()

## R22: R/Esc ya no abandona la ronda al primer toque. El primer pulso arma
## la salida (el chip dorado pasa a «R OTRA VEZ = MENÚ» durante 2 s) y solo
## el segundo vuelve al menú. Así un roce en pleno combate no cuesta la ronda.
func _request_exit_to_menu() -> void:
	if state == State.SELECT:
		return
	if _exit_arm_t > 0.0:
		play_sfx("ui_tick", -2.0, 0.9)
		_end_slowmo()
		_reset_match()
		return
	_exit_arm_t = EXIT_ARM_SECONDS
	play_sfx("ui_tick", -4.0, 0.8)
	_refresh_menu_chip()

## R22: en RESULT, Enter/Espacio pasa ya a la siguiente batalla (o empieza
## una partida nueva si el marcador ya estaba ganado) sin esperar 2,5 s.
func _result_continue() -> void:
	if state != State.RESULT:
		return
	play_sfx("ui_tick", -2.0, 1.05)
	_result_wait = -1.0
	_result_pending_sudden = false
	if match_over:
		_start_match()
	else:
		_reset_battle()

func _start_match() -> void:
	if OS.get_cmdline_user_args().has("--traza-mando"):
		print("Partida nueva: marcador a 0-0")
	if mode_select.selected == 0 and p2_select.selected == models.size():
		var candidates: Array[int] = []
		for i in models.size():
			if i != p1_select.selected and not p2_select.is_item_disabled(i):
				candidates.append(i)
		drawn_rival = candidates.pick_random() if not candidates.is_empty() else p1_select.selected
		_apply_models()
	p1_score = 0
	p2_score = 0
	match_over = false
	sudden_death_rounds = 0
	sudden_death_restart = false
	_stop_melody()
	_set_scoreboard()
	_reset_battle()

func _reset_battle() -> void:
	_gamepad_charge_prev.clear()
	_result_wait = -1.0
	_result_pending_sudden = false
	_guard_hint_timer = 0.0
	_impact_notice_timer = 0.0
	if impact_notice != null:
		impact_notice.visible = false
	_last_spin_timer = 0.0
	_last_spin_announced = [false, false]
	if last_spin_label != null:
		last_spin_label.visible = false
	_end_slowmo()
	_stop_melody()
	$UI/Panel.visible = true
	_countdown_running = false
	_countdown_id += 1
	p1_aim_deg = 0.0
	p2_aim_deg = 0.0
	p1_charge_quality = ""
	p2_charge_quality = ""
	p1_spin_bonus = 1.0
	p2_spin_bonus = 1.0
	if camera_rig != null and camera_rig.has_method("reset_focus"):
		camera_rig.reset_focus()
	p1.reset_to(_spawn_for(1))
	p2.reset_to(_spawn_for(2))
	_place_launchers()
	result_label.hide()
	p1_charging = false
	p1_charge_time = 0.0
	p2_charging = false
	p2_charge_time = 0.0
	p1_ready = false
	p2_ready = false
	launcher_pulse = 0.0
	p1_boost_cd = 0.0
	p2_boost_cd = 0.0
	_boost_flash_p1 = 0.0
	_boost_flash_p2 = 0.0
	_cpu_boost_timer = 0.8
	power_bar.value = 0
	winner_label.text = ""
	winner_label.visible = false
	winner_label.scale = Vector2.ONE
	winner_label.offset_top = -70.0
	winner_label.offset_bottom = 70.0
	winner_label.add_theme_font_size_override("font_size", 52)
	_hide_winner_portrait()
	if trick_label != null:
		trick_label.visible = false
	_trick_callout_id += 1
	_apply_stadium_traits()
	state = State.READY_P1
	active_player = 1
	_update_status()
	_update_hud()
	_update_launcher()
	_update_arrow()

func _refresh_stadium_label() -> void:
	if stadium_trait_label == null:
		return
	var t: Dictionary = StadiumDefs.THEMES[0]
	if stadium_node != null and stadium_node.has_method("get_theme"):
		t = stadium_node.get_theme()
	stadium_trait_label.text = "%s · %s" % [str(t.get("trait", "")).to_upper(), str(t.get("desc", ""))]

func _update_ui_screen() -> void:
	var menu := state == State.SELECT
	var showing_charge := state == State.READY_P1 or state == State.READY_P2
	if stadium_trait_label != null:
		stadium_trait_label.visible = false
	$UI/MenuBackdrop.visible = menu
	$UI/Panel.visible = menu
	previews_root.visible = menu
	$UI/HUD.visible = not menu
	var fighting := state == State.BATTLE
	hint_label.anchor_top = 0.0 if fighting else 1.0
	hint_label.anchor_bottom = hint_label.anchor_top
	hint_label.offset_left = 268.0 if fighting else 8.0
	hint_label.offset_top = 76.0 if fighting else -58.0
	hint_label.offset_bottom = 106.0 if fighting else -18.0
	if menu_chip != null:
		menu_chip.visible = not menu and state != State.BATTLE
	if menu_keys_label != null:
		menu_keys_label.visible = menu
	$UI/HUD/ChargeBar.visible = showing_charge
	$UI/HUD/ChargeStatus.visible = showing_charge
	$UI/HUD/LaunchFastButton.visible = showing_charge

## R29 (J2): banda dorada al final de la barra de carga. Marca donde hay que
## soltar para el lanzamiento perfecto; el resto de la barra es carga normal.
func _build_perfect_zone() -> void:
	var bar := get_node_or_null("UI/HUD/ChargeBar") as ProgressBar
	if bar == null or bar.has_node("PerfectZone"):
		return
	var zone := ColorRect.new()
	zone.name = "PerfectZone"
	zone.color = Color(1.0, 0.86, 0.32, 0.26)
	zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone.anchor_left = PERFECT_CHARGE_MIN
	zone.anchor_right = 1.0
	zone.anchor_top = 0.0
	zone.anchor_bottom = 1.0
	zone.offset_left = 0.0
	zone.offset_right = 0.0
	zone.offset_top = 0.0
	zone.offset_bottom = 0.0
	bar.add_child(zone)

func _update_status() -> void:
	match state:
		State.SELECT:
			status_label.text = "Elige beyblades"
			_set_hint("↑↓ fila · ←→ cambiar · Enter jugar · o usa el ratón. M = sonido.")
			_highlight_menu_row()
		State.READY_P1:
			if mode_select.selected == 1:
				status_label.text = "2P: P1 mantén ← y P2 mantén →; soltad para el 3-2-1"
				_set_hint("Teclado ← / → o gatillo · Mando: A lanza · Compartido: P1 izq. / P2 der.")
			else:
				status_label.text = "P1: mantén ← para cargar y suelta para el 3-2-1"
				_set_hint("Mantén y suelta ← o el gatillo · ↑↓ apunta · Espacio o A: rápido")
			$UI/HUD/ChargeBar.value = 0.0
			_refresh_charge_status()
		State.READY_P2:
			if mode_select.selected == 0:
				status_label.text = "CPU lista..."
				_set_hint("Esperando a la CPU… · C cámara · M sonido · R = menú")
			else:
				status_label.text = "P2: mantén → para cargar y suelta para el 3-2-1"
				_set_hint("P2: → cargar · W/S ángulo (±%d°) · Enter = lanzar rápido · R = menú" % int(_aim_max_deg()))
			$UI/HUD/ChargeBar.value = 0.0
			_refresh_charge_status()
		State.LAUNCH:
			status_label.text = "¡Go! Caen los beys…"
			_set_hint("¡Go! Caen los beys… · C cámara · M sonido · R = menú")
		State.BATTLE:
			status_label.text = "¡Combate!"
			if mode_select.selected == 1:
				_set_hint("Impulso/defensa: P1 Espacio/Q · P2 Enter/P")
			else:
				_set_hint(("%s impulso · LB defensa · ↑↓ zoom · Select menú" % ("3" if _has_numbered_pad() else "A")) if not gamepad.connected_pads().is_empty() else "Espacio impulso · Q defensa · R×2 menú")
		State.RESULT:
			_set_hint("Espera… · R = menú")
	_refresh_menu_chip()
	var button: Button = $UI/Panel/VBox/LaunchButton
	button.text = "Iniciar partida" if state == State.SELECT else "Lanzar rápido"
	_update_launcher()
	_update_ui_screen()

## R22: rótulo del chip de salida: aviso de confirmación, reinicio o menú.
func _refresh_menu_chip() -> void:
	if menu_chip_label == null:
		return
	if _exit_arm_t > 0.0:
		menu_chip_label.text = "R OTRA VEZ = MENÚ"
	elif gamepad != null and not gamepad.connected_pads().is_empty():
		menu_chip_label.text = "SELECT · MENÚ"
	else:
		menu_chip_label.text = "R · MENÚ"

func _on_bey_bursted(_bey: Node) -> void:
	play_sfx("burst", 1.5, 1.0)
	_update_launcher()

## X-Dash feedback: a bright flash and a floating "X-DASH" tag at the bey so
## the gear acceleration is visible in the middle of a fight.
func _on_xtreme_dashed(bey: Node) -> void:
	if bey == null or not is_instance_valid(bey):
		return
	play_sfx("x_dash", -1.0, 1.0)
	var parent := get_parent()
	if parent == null:
		return
	var holder := Node3D.new()
	holder.name = "XtremeDashFX"
	parent.add_child(holder)
	holder.global_position = bey.global_position + Vector3.UP * 0.28
	var label := Label3D.new()
	label.text = "¡X-DASH!"
	label.font_size = 64
	label.pixel_size = 0.0045
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.55, 0.9, 1.0, 1.0)
	label.outline_size = 12
	holder.add_child(label)
	var light := OmniLight3D.new()
	light.light_color = Color(0.45, 0.8, 1.0)
	light.light_energy = 2.4
	light.omni_range = 1.6
	holder.add_child(light)
	var tween := holder.create_tween()
	tween.set_parallel(true)
	tween.tween_property(holder, "position", holder.position + Vector3.UP * 0.35, 0.6)
	tween.tween_property(light, "light_energy", 0.0, 0.35)
	tween.tween_property(label, "modulate:a", 0.0, 0.55)
	tween.set_parallel(false)
	tween.tween_callback(holder.queue_free)

func _launcher_hidden(player: int) -> bool:
	var bey: Node = p1 if player == 1 else p2
	return bool(bey.get("launched")) or bool(bey.get("is_burst")) or bool(bey.get("out_of_play"))

func _update_launcher() -> void:
	if p1_launcher == null or p2_launcher == null:
		return
	for player in [1, 2]:
		var launcher: Node3D = p1_launcher if player == 1 else p2_launcher
		var fx: Node3D = p1_launcher_fx if player == 1 else p2_launcher_fx
		var hidden: bool = _launcher_hidden(player)
		launcher.visible = not hidden
		var in_ready: bool = state == State.READY_P1 or state == State.READY_P2
		var player_charging: bool = p1_charging if player == 1 else p2_charging
		var player_charge_time: float = p1_charge_time if player == 1 else p2_charge_time
		var is_charging: bool = player_charging and in_ready
		var slider := launcher.get_node_or_null("Slider") as Node3D
		if slider != null:
			if launcher_pulse > 0.0:
				slider.position.x = 0.35
			elif is_charging:
				slider.position.x = -0.35 * clampf(player_charge_time / CHARGE_TIME_MAX, 0.0, 1.0)
			else:
				slider.position.x = 0.0
		var trigger := launcher.get_node_or_null("Trigger") as Node3D
		if trigger != null:
			var press := 0.0
			if launcher_pulse > 0.0:
				press = 1.0
			elif is_charging:
				press = clampf(player_charge_time / CHARGE_TIME_MAX, 0.0, 1.0) * 0.6
			trigger.position.z = 0.20 - press * 0.06
		if fx == null:
			continue
		var nozzle := fx.get_node_or_null("NozzleGlow") as MeshInstance3D
		if nozzle != null:
			nozzle.visible = launcher_pulse > 0.02
			if nozzle.visible:
				nozzle.scale = Vector3.ONE * (1.0 + launcher_pulse * 4.0)
		var ring := fx.get_node_or_null("MuzzleRing") as MeshInstance3D
		if ring != null:
			ring.visible = launcher_pulse > 0.02
			if ring.visible:
				var k := 1.0 - clampf(launcher_pulse / 0.25, 0.0, 1.0)
				ring.scale = Vector3.ONE * (0.6 + k * 3.0)
		var nozzle_light := fx.get_node_or_null("NozzleLight") as OmniLight3D
		if nozzle_light != null:
			nozzle_light.visible = launcher_pulse > 0.02
			nozzle_light.light_energy = launcher_pulse * 4.0
		var charge := 0.0
		if is_charging:
			charge = clampf(player_charge_time / CHARGE_TIME_MAX, 0.0, 1.0)
		var charge_glow := fx.get_node_or_null("ChargeGlow") as MeshInstance3D
		if charge_glow != null:
			charge_glow.visible = charge > 0.01
			if charge_glow.visible:
				charge_glow.scale = Vector3.ONE * (1.0 + charge * 1.5)
		var charge_light := fx.get_node_or_null("ChargeLight") as OmniLight3D
		if charge_light != null:
			charge_light.visible = charge > 0.01
			charge_light.light_energy = charge * 2.5
		var pin := launcher.get_node_or_null("LoadingPin") as Node3D
		if pin != null:
			pin.visible = is_charging or launcher_pulse <= 0.0
			if pin.visible:
				pin.position.x = 1.06 + 0.10 * clampf(player_charge_time / CHARGE_TIME_MAX, 0.0, 1.0)
		var led := launcher.get_node_or_null("PowerLED") as MeshInstance3D
		if led != null:
			led.visible = charge > 0.005
			if led.visible:
				led.scale = Vector3.ONE * (0.7 + charge * 1.3)

func _update_hud() -> void:
	_set_scoreboard()
	p1_bar.value = clampf(p1.get_spin_ratio() * 100.0, 0.0, 100.0)
	p2_bar.value = clampf(p2.get_spin_ratio() * 100.0, 0.0, 100.0)
	p1_burst_bar.value = clampf(p1.burst_meter, 0.0, 100.0)
	p2_burst_bar.value = clampf(p2.burst_meter, 0.0, 100.0)
	if battle_meter != null:
		battle_meter.set_values(1, p1.get_spin_ratio(), p1.burst_meter / maxf(p1.burst_resistance, 0.001), p1_boost_cd, p1.launched and not p1.out_of_play)
		battle_meter.set_values(2, p2.get_spin_ratio(), p2.burst_meter / maxf(p2.burst_resistance, 0.001), p2_boost_cd, p2.launched and not p2.out_of_play)
	_update_last_spin_notice()
	if p1_luck_label != null:
		p1_luck_label.text = _luck_line(p1, 1)
	if p2_luck_label != null:
		p2_luck_label.text = _luck_line(p2, 2)
	_update_boost_meters()

## R28: «ULTIMA VUELTA» la primera vez que un trompo baja del 20 % de giro.
func _update_last_spin_notice() -> void:
	if state != State.BATTLE or last_spin_label == null:
		return
	var ratios: Array[float] = [p1.get_spin_ratio(), p2.get_spin_ratio()]
	for i in 2:
		if _last_spin_announced[i]:
			continue
		var bey: Node = p1 if i == 0 else p2
		if not bey.launched or bey.out_of_play:
			continue
		if ratios[i] > GameConfig.LOW_SPIN_WARNING:
			continue
		_last_spin_announced[i] = true
		last_spin_label.text = "¡ÚLTIMA VUELTA, P%d!" % (i + 1)
		last_spin_label.add_theme_color_override("font_color", Color(0.35, 0.88, 1.0) if i == 0 else Color(1.0, 0.62, 0.20))
		# Por delante del marcador: si no, el panel central lo tapa.
		last_spin_label.move_to_front()
		last_spin_label.visible = true
		_last_spin_timer = LAST_SPIN_NOTICE_SECONDS
		play_sfx("ui_tick", 0.0, 0.8)
		break

## R28: camara lenta del golpe decisivo. Usa reloj real: no depende del
## time_scale ni del paso de fisica.
func start_slowmo(scale: float = SLOWMO_SCALE, ms: int = SLOWMO_MS) -> void:
	Engine.time_scale = scale
	_slowmo_until_ms = Time.get_ticks_msec() + ms

func _end_slowmo() -> void:
	_slowmo_until_ms = 0
	if Engine.time_scale != 1.0:
		Engine.time_scale = 1.0

func _update_slowmo() -> void:
	if _slowmo_until_ms > 0 and Time.get_ticks_msec() >= _slowmo_until_ms:
		_end_slowmo()

func _luck_line(bey: Node, player: int) -> String:
	var sel: int = p1_select.selected if player == 1 else _rival_index()
	var blade: Dictionary = models[clampi(sel, 0, models.size() - 1)]
	var txt := "SUERTE %d" % int(blade.get("luck", 50))
	if bey != null and bool(bey.get("launched")):
		var pct := int(round((float(bey.get("luck_factor")) - 1.0) * 100.0))
		txt += (" (+%d%%)" % pct) if pct >= 0 else (" (%d%%)" % pct)
	txt += " · TRUCO: %s" % str(blade.get("trick", "-"))
	return txt

## Aviso de truco o golpe de suerte en el centro de la pantalla.
func _on_trick_performed(bey: Node, trick_name: String, trick_kind: String) -> void:
	play_sfx("trick", -2.0, 1.0)
	if trick_label == null:
		return
	var color := Color(1.0, 0.85, 0.35, 1.0)
	match trick_kind:
		"smash", "drain": color = Color(1.0, 0.45, 0.22, 1.0)
		"guard", "ghost": color = Color(0.45, 0.80, 1.0, 1.0)
		"dash": color = Color(0.25, 0.95, 1.0, 1.0)
		"luck": color = Color(1.0, 0.92, 0.30, 1.0)
	var who := ""
	if bey != null:
		who = "P1 · " if str(bey.name).contains("P1") else "P2 · "
	_trick_callout_id += 1
	var token := _trick_callout_id
	trick_label.text = "¡%s%s!" % [who, trick_name.to_upper()]
	trick_label.add_theme_color_override("font_color", color)
	trick_label.visible = true
	trick_label.modulate.a = 1.0
	trick_label.scale = Vector2(0.82, 0.82)
	trick_label.pivot_offset = trick_label.size * 0.5
	var tw := trick_label.create_tween()
	tw.tween_property(trick_label, "scale", Vector2(1.0, 1.0), 0.18).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.55)
	tw.tween_property(trick_label, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		if token == _trick_callout_id:
			trick_label.visible = false)

func _on_mode_select_item_selected(_index: int) -> void:
	mode_select.selected = clampi(_index, 0, 1)
	_update_menu_visibility()
	if mode_select.selected == 1 and input_auto:
		input_mode = _auto_input_mode()
		if input_select != null:
			input_select.selected = input_mode
	_apply_models()
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()

func _on_p1_select_item_selected(_index: int) -> void:
	play_sfx("ui_tick", -4.0, 1.05)
	_apply_models()
	_show_selector_info("p1", p1_select.selected)
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()

func _on_p2_select_item_selected(_index: int) -> void:
	play_sfx("ui_tick", -4.0, 0.95)
	_apply_models()
	_show_selector_info("p2", p2_select.selected)
	if state == State.READY_P1 or state == State.READY_P2:
		_reset_battle()

func _on_launch_button_pressed() -> void:
	if state == State.SELECT:
		_start_match()
	elif state == State.READY_P1 or state == State.READY_P2:
		_quick_launch()
	else:
		_reset_battle()

func _unhandled_input(event: InputEvent) -> void:
	if _splash_active():
		return
	if not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return
	var key := (event as InputEventKey).keycode
	if key == KEY_M:
		toggle_audio()
		get_viewport().set_input_as_handled()
		return
	if key == KEY_R or key == KEY_ESCAPE:
		_request_exit_to_menu()
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	# El puente de mando ya procesa estas entradas. Evitar acciones GUI duplicadas.
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
		return
	if _splash_active():
		return
	if not (event is InputEventKey):
		return
	var key := (event as InputEventKey).keycode
	if about_layer != null and about_layer.visible and event.pressed and not event.echo:
		if key == KEY_ESCAPE or key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE:
			_toggle_about()
			get_viewport().set_input_as_handled()
			return
	if (key == KEY_F1 or key == KEY_TAB) and event.pressed and not event.echo:
		_toggle_pad_probe()
		get_viewport().set_input_as_handled()
		return
	if state == State.SELECT:
		_handle_menu_key(event as InputEventKey)
		return
	if state == State.RESULT and event.pressed and not event.echo:
		if key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE:
			_result_continue()
			get_viewport().set_input_as_handled()
			return
	if state == State.BATTLE and event.pressed and not event.echo:
		if key == KEY_Q and _keyboard_controls(1):
			_try_guard(1)
			get_viewport().set_input_as_handled()
			return
		if key == KEY_P and _keyboard_controls(2):
			_try_guard(2)
			get_viewport().set_input_as_handled()
			return
		if key == KEY_SPACE and _keyboard_controls(1):
			_try_boost(1)
			get_viewport().set_input_as_handled()
			return
		if (key == KEY_ENTER or key == KEY_KP_ENTER) and _keyboard_controls(2):
			_try_boost(2)
			get_viewport().set_input_as_handled()
			return
	if state == State.READY_P1 or state == State.READY_P2:
		if event.pressed and not event.echo:
			if key == KEY_SPACE and _keyboard_controls(1):
				_quick_launch()
				get_viewport().set_input_as_handled()
				return
			if (key == KEY_ENTER or key == KEY_KP_ENTER) and _keyboard_controls(2):
				_quick_launch()
				get_viewport().set_input_as_handled()
				return
		if key == KEY_UP or key == KEY_DOWN:
			if event.pressed and not event.echo and _keyboard_controls(1):
				_pass_aim_key(event, 1, key)
			return
		if key == KEY_W or key == KEY_S:
			if event.pressed and not event.echo and _keyboard_controls(2):
				_pass_aim_key(event, 2, key)
			return
		if key == KEY_LEFT:
			if _keyboard_controls(1):
				_pass_charge_key(event, 1)
		elif key == KEY_RIGHT:
			if _keyboard_controls(2):
				_pass_charge_key(event, 2)

## ↑/↓ (P1) and W/S (P2) turn that player's launcher. Repeats while the key
## is held (key echo), so six presses sweep the full ±18°.
func _aim_max_deg() -> float:
	return float(_current_launcher()["aim"])

func _pass_aim_key(event: InputEventKey, player: int, key: int) -> void:
	if not event.pressed:
		return
	if state != State.READY_P1 and state != State.READY_P2:
		return
	var up_key := KEY_UP if player == 1 else KEY_W
	var turn := AIM_STEP_DEG if key == up_key else -AIM_STEP_DEG
	var lim := _aim_max_deg()
	if player == 1:
		p1_aim_deg = clampf(p1_aim_deg + turn, -lim, lim)
	else:
		p2_aim_deg = clampf(p2_aim_deg + turn, -lim, lim)
	_place_launchers()
	_update_launcher()
	_refresh_charge_status()
	get_viewport().set_input_as_handled()

func _aim_text(player: int) -> String:
	var aim := p1_aim_deg if player == 1 else p2_aim_deg
	return "Ángulo %+d°" % int(round(aim))

func _refresh_charge_status() -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		return
	var two_player := mode_select.selected == 1
	var label := $UI/HUD/ChargeStatus as Label
	if p1_charging or (two_player and p2_charging):
		var parts: Array[String] = []
		if two_player:
			if p1_charging:
				parts.append("P1 %d%%" % int(p1_charge_time / CHARGE_TIME_MAX * 100.0))
			elif p1_ready:
				parts.append("P1 listo")
			if p2_charging:
				parts.append("P2 %d%%" % int(p2_charge_time / CHARGE_TIME_MAX * 100.0))
			elif p2_ready:
				parts.append("P2 listo")
		else:
			parts.append("Cargando %d%%" % int(p1_charge_time / CHARGE_TIME_MAX * 100.0))
		if two_player:
			parts.append(_aim_text(1) + " / " + _aim_text(2))
		else:
			parts.append(_aim_text(1))
		label.text = " · ".join(parts)
	else:
		var arrow := "←/→" if two_player else "←"
		label.text = "Mantén y suelta %s o el gatillo · apunta ↑/↓ · %s · %d cm" % [arrow, _aim_text(1), launch_height_cm]

func _pass_charge_key(event: InputEventKey, player: int) -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		return
	if event.pressed:
		if event.echo:
			return
		if player == 1:
			p1_charging = true
			p1_charge_time = 0.0
			p1_ready = false
		else:
			p2_charging = true
			p2_charge_time = 0.0
			p2_ready = false
		_refresh_charge_status()
		_update_launcher()
		get_viewport().set_input_as_handled()
	else:
		if player == 1 and p1_charging:
			p1_charging = false
			_release_charge(1)
			get_viewport().set_input_as_handled()
		elif player == 2 and p2_charging:
			p2_charging = false
			_release_charge(2)
			get_viewport().set_input_as_handled()

func _release_charge(player: int) -> void:
	var t := p1_charge_time if player == 1 else p2_charge_time
	var power := _power_from_charge(t)
	var quality := _charge_quality(t)
	var bonus := spin_bonus_for_quality(quality)
	if player == 1:
		p1_power = power
		p1_ready = true
		p1_charge_quality = quality
		p1_spin_bonus = bonus
	else:
		p2_power = power
		p2_ready = true
		p2_charge_quality = quality
		p2_spin_bonus = bonus
	_update_status()
	if quality == "PERFECTO":
		status_label.text = "¡%s PERFECTO! +8%% de giro inicial" % ("P1" if player == 1 else "P2")
		play_sfx("trick", -4.0, 1.2)
	elif quality == "PASADO":
		status_label.text = "%s pasado de carga: -6%% de giro inicial" % ("P1" if player == 1 else "P2")
	_update_launcher()
	_update_arrow()
	_maybe_start_countdown()

func _power_from_charge(t: float) -> float:
	var ratio := clampf(t / CHARGE_TIME_MAX, 0.0, 1.0)
	return lerpf(MIN_POWER, MAX_POWER, ratio)

## R29 (J2): la calidad sale del tiempo de carga real, no de la potencia ya
## recortada: dentro de la banda dorada es PERFECTO, por encima PASADO.
func _charge_quality(t: float) -> String:
	var ratio := t / CHARGE_TIME_MAX
	if ratio > 1.0:
		return "PASADO"
	if ratio >= PERFECT_CHARGE_MIN:
		return "PERFECTO"
	if ratio >= 0.55:
		return "BUENO"
	return "FLOJO"

func spin_bonus_for_quality(quality: String) -> float:
	match quality:
		"PERFECTO":
			return PERFECT_SPIN_BONUS
		"PASADO":
			return OVERCHARGE_SPIN_PENALTY
	return 1.0

func _set_cpu_launch_values() -> void:
	if mode_select == null or mode_select.selected != 0:
		return
	var diff: Dictionary = CPU_DIFFICULTIES[clampi(cpu_difficulty, 0, CPU_DIFFICULTIES.size() - 1)]
	if bool(diff.get("relative", false)):
		p2_power = clampf(p1_power + randf_range(float(diff.get("power_lo", -0.3)), float(diff.get("power_hi", 0.3))), MIN_POWER, MAX_POWER)
	else:
		p2_power = randf_range(1.5, 2.5)
	var aim_err := float(diff.get("aim_err", 3.0))
	p2_aim_deg = clampf(randf_range(-aim_err, aim_err), -_aim_max_deg(), _aim_max_deg())
	# R29 (J2): la CPU tambien cobra el lanzamiento perfecto, segun dificultad.
	p2_charge_quality = "PERFECTO" if cpu_difficulty >= 2 else "BUENO"
	p2_spin_bonus = spin_bonus_for_quality(p2_charge_quality)
	p2_ready = true
	_update_arrow()
	_update_launcher()

func _cpu_tick(delta: float) -> void:
	if mode_select == null or mode_select.selected != 0:
		return
	if p2 == null or not p2.is_alive() or p2_boost_cd > 0.0:
		return
	_cpu_boost_timer = maxf(0.0, _cpu_boost_timer - delta)
	if _cpu_boost_timer > 0.0:
		return
	var diff: Dictionary = CPU_DIFFICULTIES[clampi(cpu_difficulty, 0, CPU_DIFFICULTIES.size() - 1)]
	if randf() < float(diff.get("boost_chance", 0.0)):
		if _try_boost(2):
			_cpu_boost_timer = 0.35
		else:
			_cpu_boost_timer = float(diff.get("boost_interval", 1.0))
	else:
		_cpu_boost_timer = float(diff.get("boost_interval", 1.0))

## 1P: the CPU charges its own power as soon as P1 releases. 2P: both players
## charge at the same time and the countdown starts when both have released.
func _maybe_start_countdown() -> void:
	if _countdown_running:
		return
	if mode_select.selected == 1:
		if p1_ready and p2_ready:
			_start_countdown()
	else:
		_set_cpu_launch_values()
		_start_countdown()

## R28b: lanzamiento con un boton del mando para ESE jugador (2P). En 1P
## equivale al lanzamiento rapido.
func _pad_launch(player: int) -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		return
	if mode_select == null or mode_select.selected == 0:
		_quick_launch()
		return
	if player != 1 and player != 2:
		player = 1
	if player == 1:
		p1_power = START_POWER
		p1_ready = true
		p1_charging = false
	else:
		p2_power = START_POWER
		p2_ready = true
		p2_charging = false
	_update_status()
	_update_launcher()
	_update_arrow()
	_maybe_start_countdown()

func _quick_launch() -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		return
	p1_power = START_POWER
	p1_ready = true
	if mode_select.selected == 1:
		p2_power = START_POWER
		p2_ready = true
	else:
		_set_cpu_launch_values()
	_update_status()
	_update_launcher()
	_update_arrow()
	_start_countdown()

## Real Beyblade X countdown: both players shout "3, 2, 1, Go Shoot" and
## both beys enter the stadium at the same time.
func _start_countdown() -> void:
	if _countdown_running:
		return
	_countdown_running = true
	_countdown_id += 1
	var my_id := _countdown_id
	state = State.LAUNCH
	_update_status()
	_update_launcher()
	_update_arrow()
	winner_label.add_theme_color_override("font_color", UiTheme.ACCENT)
	winner_label.add_theme_font_size_override("font_size", 120)
	winner_label.offset_top = -70.0
	winner_label.offset_bottom = 70.0
	winner_label.visible = true
	_hide_winner_portrait()
	for step in ["3", "2", "1"]:
		winner_label.text = step
		status_label.text = "Cuenta atrás... %s" % step
		play_sfx("countdown", 0.0, 1.0)
		await get_tree().create_timer(COUNT_STEP).timeout
		if my_id != _countdown_id or state != State.LAUNCH:
			return
	winner_label.text = "¡GO!"
	status_label.text = "¡Go Shoot!"
	play_sfx("go", 1.0, 1.0)
	_launch_both()
	await get_tree().create_timer(0.45).timeout
	if my_id != _countdown_id:
		return
	_countdown_running = false
	if state == State.BATTLE:
		winner_label.visible = false
		winner_label.text = ""
		winner_label.offset_top = -70.0
		winner_label.offset_bottom = 70.0
		winner_label.add_theme_font_size_override("font_size", 52)
		status_label.text = "¡Combate!"
		if mode_select.selected == 1:
			_set_hint("Impulso/defensa: P1 Espacio/Q · P2 Enter/P")
		else:
			_set_hint(("%s impulso · LB defensa · ↑↓ zoom · Select menú" % ("3" if _has_numbered_pad() else "A")) if not gamepad.connected_pads().is_empty() else "Espacio impulso · Q defensa · R×2 menú")

func _launch_both() -> void:
	_place_launchers()
	# Muzzle flash fires with the real launch, after the countdown.
	launcher_pulse = 0.38
	play_sfx("launch", 1.0, _audio_rng.randf_range(0.97, 1.04))
	# Real rule: release height is at most 20 cm and chosen before launch.
	var h := float(launch_height_cm) / 10.0
	p1.launch_height = h
	p2.launch_height = h
	var lt := _current_launcher()
	var power_mult := float(lt["power"])
	var spin_mult := float(lt["spin"])
	_apply_stadium_traits()
	if p1.get("launcher_spin_mult") != null:
		p1.set("launcher_spin_mult", spin_mult)
	if p2.get("launcher_spin_mult") != null:
		p2.set("launcher_spin_mult", spin_mult)
	p1.launch(_launch_dir(1), p1_power * power_mult)
	p2.launch(_launch_dir(2), p2_power * power_mult)
	_apply_spin_bonus(p1, p1_spin_bonus)
	_apply_spin_bonus(p2, p2_spin_bonus)
	state = State.BATTLE
	# R43: camara lenta breve al salir los trompos, para que se vea la caida
	# desde la altura elegida y el aterrizaje con su polvo. Solo con ventana:
	# en headless (tests) no aporta nada y descoloca los tiempos.
	if DisplayServer.get_name() != "headless":
		start_slowmo(LAUNCH_SLOWMO_SCALE, LAUNCH_SLOWMO_MS)
	_update_status()
	_update_launcher()
	_update_arrow()
	_update_hud()

## R29 (J2): el giro inicial premia o castiga el timing del lanzamiento.
func _apply_spin_bonus(bey: Node, bonus: float) -> void:
	if bey == null or is_equal_approx(bonus, 1.0):
		return
	bey.desired_spin = float(bey.desired_spin) * bonus
	bey.last_spin_signed = bey.desired_spin

func _surface_at(x: float, z: float) -> float:
	if stadium_node != null and stadium_node.has_method("surface_height_at"):
		return float(stadium_node.surface_height_at(x, z))
	return 0.0

## Players launch across the stadium, perpendicular to the exit side (official
## setup: the three exits stay on one side, not behind either player).
func _spawn_for(player: int) -> Vector3:
	var left := p1_left if player == 1 else not p1_left
	var dist := SPAWN_X
	if stadium_node != null and stadium_node.has_method("launch_spawn_z"):
		dist = float(stadium_node.launch_spawn_z())
	var z := -dist if left else dist
	return Vector3(0.0, _surface_at(0.0, z) + 0.03, z)

## A bey on the left shoots toward +z and a bey on the right shoots toward -z;
## the player's aim angle turns that direction around the vertical axis.
func _launch_dir(player: int) -> Vector3:
	var left := p1_left if player == 1 else not p1_left
	var base := Vector3.BACK if left else Vector3.FORWARD
	var aim := p1_aim_deg if player == 1 else p2_aim_deg
	return base.rotated(Vector3.UP, deg_to_rad(aim))

func _place_launchers() -> void:
	for player in [1, 2]:
		var launcher: Node3D = p1_launcher if player == 1 else p2_launcher
		var fx: Node3D = p1_launcher_fx if player == 1 else p2_launcher_fx
		if launcher == null:
			continue
		var left := p1_left if player == 1 else not p1_left
		var side_sign := -1.0 if left else 1.0
		# El lanzador se sostiene FUERA del estadio y desplazado a un lateral,
		# apuntando a la zona de lanzamiento y elevado según la altura elegida.
		var lift := clampf(float(launch_height_cm) / 100.0 * 0.46, 0.0, 0.18)
		var root_pos := Vector3(-side_sign * 0.88, LAUNCHER_Y + lift, side_sign * LAUNCHER_OUT_Z)
		var spawn := _spawn_for(player)
		var to_target := Vector3(spawn.x - root_pos.x, 0.0, spawn.z - root_pos.z)
		var aim := p1_aim_deg if player == 1 else p2_aim_deg
		var root_yaw := atan2(-to_target.z, to_target.x) + deg_to_rad(aim)
		launcher.position = root_pos
		launcher.rotation = Vector3(0.0, root_yaw, 0.0)
		launcher.rotate_object_local(Vector3(0.0, 0.0, 1.0), deg_to_rad(-7.0))
		if fx != null:
			fx.transform = launcher.transform

func _on_swap_sides_pressed() -> void:
	p1_left = not p1_left
	var swap: Button = $UI/Panel/VBox/ModeRow/SwapButton
	swap.text = "Lados: P1 izq" if p1_left else "Lados: P1 der"
	if camera_rig != null and camera_rig.has_method("set_player_side"):
		camera_rig.set_player_side(p1_left)
	if state == State.READY_P1:
		_reset_battle()

func _update_arrow() -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		if _arrow != null:
			_arrow.visible = false
		if _arrow_head != null:
			_arrow_head.visible = false
		_update_landing_markers()
		return
	_update_landing_markers()
	var power := MIN_POWER
	if p1_charging:
		power = _power_from_charge(p1_charge_time)
	elif p2_charging:
		power = _power_from_charge(p2_charge_time)
	power_bar.value = clampf(power / MAX_POWER * 100.0, 0.0, 100.0)
	if _arrow == null or _arrow_head == null:
		return
	var arrow_left := p1_left if active_player == 1 else not p1_left
	var dir := Vector3.BACK if arrow_left else Vector3.FORWARD
	var launcher: Node3D = p1_launcher if active_player == 1 else p2_launcher
	if launcher == null:
		return
	var start := launcher.global_position + dir * 0.55 + Vector3.UP * 0.35
	var length := 0.7 + power / MAX_POWER * 1.4
	var end := start + dir * length
	var mid := (start + end) * 0.5
	_arrow.visible = true
	_arrow_head.visible = true
	var y_axis := dir.normalized()
	var z_axis := y_axis.cross(Vector3.UP).normalized()
	if z_axis.length() < 0.001:
		z_axis = Vector3.RIGHT
	var x_axis := z_axis.cross(y_axis).normalized()
	_arrow.global_transform = Transform3D(Basis(x_axis, y_axis, z_axis), mid)
	_arrow.scale = Vector3(1.0, length, 1.0)
	var head_base := end - dir.normalized() * 0.15
	_arrow_head.global_transform = Transform3D(Basis(x_axis, y_axis, z_axis), head_base)
	_arrow_head.scale = Vector3.ONE

func _poll_gamepad() -> void:
	if gamepad == null:
		return
	for ev in gamepad.drain():
		_handle_gamepad_event(ev)

func _handle_gamepad_event(ev: Dictionary) -> void:
	if _splash_active():
		return
	if str(ev.get("type", "")) == "button":
		_handle_gamepad_button(int(ev.get("pad", 0)), int(ev.get("button", -1)), bool(ev.get("pressed", false)))

func _handle_gamepad_button(pad: int, button: int, pressed: bool) -> void:
	if pressed and OS.get_cmdline_user_args().has("--traza-mando"):
		print("Mando ", pad, " botón ", button, " estado ", state)
	if state == State.SELECT:
		if not pressed:
			return
		if button == GamepadInput.BTN_A:
			_on_launch_button_pressed()
			if OS.get_cmdline_user_args().has("--traza-mando"):
				print("Inicio con mando: estado ", state)
		elif button == GamepadInput.BTN_BACK:
			if _any_menu_popup_open():
				for sel in [mode_select, p1_select, p2_select, difficulty_select, input_select, launcher_select, stadium_select, height_select]:
					if sel != null and sel.get_popup().visible:
						sel.get_popup().hide()
		return
	if pressed and button == GamepadInput.BTN_BACK:
		if pad_probe_layer != null:
			pad_probe_layer.visible = false
		_reset_match()
		return
	if state == State.RESULT:
		if not pressed:
			return
		if button == GamepadInput.BTN_A:
			_result_continue()
		return
	if state != State.READY_P1 and state != State.READY_P2 and state != State.BATTLE:
		return
	if not pressed:
		return
	var player := _gamepad_player_for_pad(pad)
	# R28b: en READY el mando tambien lanza con un boton (A/X/Start), igual que
	# el teclado con Espacio/Enter. Antes solo valia el gatillo y, si el HID no
	# lo reportaba (DragonRise), la ronda se quedaba esperando para siempre.
	if state == State.READY_P1 or state == State.READY_P2:
		if button == GamepadInput.BTN_A or button == GamepadInput.BTN_X or button == GamepadInput.BTN_START:
			_pad_launch(player if player > 0 else 1)
			return
	if state == State.BATTLE and button == GamepadInput.BTN_RSTICK:
		if camera_rig != null and camera_rig.has_method("cycle_preset"):
			camera_rig.cycle_preset()
		return
	if state == State.BATTLE and (button == GamepadInput.BTN_LB or button == GamepadInput.BTN_RB):
		if player == 0 or (player > 0 and button == GamepadInput.BTN_LB):
			_try_guard((1 if button == GamepadInput.BTN_LB else 2) if player == 0 else player)
		return
	if button == GamepadInput.BTN_A or button == GamepadInput.BTN_X:
		if state == State.READY_P1 or state == State.READY_P2:
			return
		if player == 1 and button == GamepadInput.BTN_A:
			_try_boost(1)
		elif player == 2 and button == GamepadInput.BTN_A:
			_try_boost(2)
		elif player == 0:
			if button == GamepadInput.BTN_A:
				_try_boost(1)
			else:
				_try_boost(2)
		return
	if button >= GamepadInput.BTN_DPAD_UP and button <= GamepadInput.BTN_DPAD_RIGHT:
		_gamepad_dpad_press(pad, button, player)

func _gamepad_dpad_press(pad: int, button: int, player: int) -> void:
	if state == State.SELECT:
		match button:
			GamepadInput.BTN_DPAD_UP:
				_menu_move(-1)
			GamepadInput.BTN_DPAD_DOWN:
				_menu_move(1)
			GamepadInput.BTN_DPAD_LEFT:
				_menu_change(-1)
			GamepadInput.BTN_DPAD_RIGHT:
				_menu_change(1)
		return
	if state != State.READY_P1 and state != State.READY_P2:
		return
	if button == GamepadInput.BTN_DPAD_UP or button == GamepadInput.BTN_DPAD_DOWN:
		if player < 0:
			return
		var aim_player := player
		if aim_player == 0:
			aim_player = 1
		_pad_aim_press(aim_player, button == GamepadInput.BTN_DPAD_UP)

func _pad_aim_press(player: int, up: bool) -> void:
	if state != State.READY_P1 and state != State.READY_P2:
		return
	var e := InputEventKey.new()
	e.keycode = (KEY_UP if player == 1 else KEY_W) if up else (KEY_DOWN if player == 1 else KEY_S)
	e.pressed = true
	_pass_aim_key(e, player, e.keycode)

func _pad_for_player(player: int) -> int:
	if gamepad == null:
		return -1
	var pads: Array = gamepad.connected_pads()
	pads.sort()
	if mode_select != null and mode_select.selected == 0:
		return int(pads[0]) if not pads.is_empty() else -1
	match input_mode:
		1, 2:
			return int(pads[0]) if not pads.is_empty() else -1
		3:
			var idx := player - 1
			return int(pads[idx]) if idx >= 0 and idx < pads.size() else -1
		4:
			return int(pads[0]) if not pads.is_empty() else -1
	return -1

func _gamepad_player_for_pad(pad: int) -> int:
	if gamepad == null or not gamepad.connected_pads().has(pad):
		return 0
	if mode_select != null and mode_select.selected == 0:
		return 1
	match input_mode:
		0:
			return 0
		1:
			return 1 if pad == _pad_for_player(1) else -1
		2:
			return 2 if pad == _pad_for_player(2) else -1
		3:
			if pad == _pad_for_player(1):
				return 1
			if pad == _pad_for_player(2):
				return 2
			return -1
		4:
			return 0
	return -1

func _set_pad_charge(player: int, pressed: bool) -> void:
	var prev: bool = _gamepad_charge_prev.get(player, false)
	if pressed == prev:
		return
	_gamepad_charge_prev[player] = pressed
	var e := InputEventKey.new()
	e.keycode = KEY_LEFT if player == 1 else KEY_RIGHT
	e.pressed = pressed
	_pass_charge_key(e, player)

func _gamepad_charge_held() -> void:
	if gamepad == null:
		return
	if mode_select != null and mode_select.selected == 0:
		var pad := _pad_for_player(1)
		if pad >= 0:
			_set_pad_charge(1, gamepad.trigger_left(pad) or gamepad.trigger_right(pad))
		return
	match input_mode:
		0:
			return
		1:
			var p1pad := _pad_for_player(1)
			if p1pad >= 0:
				_set_pad_charge(1, gamepad.trigger_left(p1pad) or gamepad.trigger_right(p1pad))
		2:
			var p2pad := _pad_for_player(2)
			if p2pad >= 0:
				_set_pad_charge(2, gamepad.trigger_left(p2pad) or gamepad.trigger_right(p2pad))
		3:
			var first := _pad_for_player(1)
			var second := _pad_for_player(2)
			if first >= 0:
				_set_pad_charge(1, gamepad.trigger_left(first) or gamepad.trigger_right(first))
			if second >= 0:
				_set_pad_charge(2, gamepad.trigger_left(second) or gamepad.trigger_right(second))
		4:
			var shared := _pad_for_player(1)
			if shared >= 0:
				_set_pad_charge(1, gamepad.trigger_left(shared))
				_set_pad_charge(2, gamepad.trigger_right(shared))

func _gamepad_aim_held(delta: float) -> void:
	if gamepad == null:
		return
	var specs: Array = []
	if mode_select != null and mode_select.selected == 0:
		var p1pad := _pad_for_player(1)
		if p1pad >= 0:
			specs.append({"player": 1, "pad": p1pad, "stick": 3})
	else:
		match input_mode:
			1:
				var p1pad := _pad_for_player(1)
				if p1pad >= 0:
					specs.append({"player": 1, "pad": p1pad, "stick": 3})
			2:
				var p2pad := _pad_for_player(2)
				if p2pad >= 0:
					specs.append({"player": 2, "pad": p2pad, "stick": 1})
			3:
				for player in [1, 2]:
					var pad := _pad_for_player(player)
					if pad >= 0:
						specs.append({"player": player, "pad": pad, "stick": 3})
			4:
				var shared := _pad_for_player(1)
				if shared >= 0:
					specs.append({"player": 1, "pad": shared, "stick": 3})
					specs.append({"player": 2, "pad": shared, "stick": 1})
	for s in specs:
		var player := int(s["player"])
		var pad := int(s["pad"])
		var stick := int(s["stick"])
		var up := gamepad.axis(pad, stick) < -GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_UP)
		var down := gamepad.axis(pad, stick) > GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_DOWN)
		for dir in [true, false]:
			var key := "%d:%s" % [player, "up" if dir else "down"]
			var held := up if dir else down
			if not held:
				_gamepad_aim_timers[key] = 0.25
				continue
			_gamepad_aim_timers[key] = float(_gamepad_aim_timers.get(key, 0.25)) - delta
			if _gamepad_aim_timers[key] <= 0.0:
				_gamepad_aim_timers[key] = 0.07
				_pad_aim_press(player, dir)

func _gamepad_menu_held(delta: float) -> void:
	if gamepad == null or _any_menu_popup_open():
		return
	var pad := -1
	var pads: Array = gamepad.connected_pads()
	if not pads.is_empty():
		pad = int(pads[0])
	if pad < 0:
		return
	var left := gamepad.axis(pad, 0) < -GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_LEFT)
	var right := gamepad.axis(pad, 0) > GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_RIGHT)
	var up := gamepad.axis(pad, 1) < -GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_UP)
	var down := gamepad.axis(pad, 1) > GamepadInput.DEADZONE or gamepad.is_button(pad, GamepadInput.BTN_DPAD_DOWN)
	for dir in [true, false]:
		var key := "%s:%s" % ["lr" if dir else "ud", "right" if dir else "left"]
		var held := right if dir else left
		if not held:
			_gamepad_menu_timers[key] = 0.0
			continue
		_gamepad_menu_timers[key] = float(_gamepad_menu_timers.get(key, 0.0)) - delta
		if _gamepad_menu_timers[key] <= 0.0:
			_gamepad_menu_timers[key] = 0.20
			_menu_change(1 if dir else -1)
	for dir in [true, false]:
		var key := "%s:%s" % ["ud" if dir else "lr", "up" if dir else "down"]
		var held := down if dir else up
		if not held:
			_gamepad_menu_timers[key] = 0.0
			continue
		_gamepad_menu_timers[key] = float(_gamepad_menu_timers.get(key, 0.0)) - delta
		if _gamepad_menu_timers[key] <= 0.0:
			_gamepad_menu_timers[key] = 0.20
			_menu_move(1 if dir else -1)

func _gamepad_held(delta: float) -> void:
	if gamepad == null:
		return
	if state == State.SELECT:
		_gamepad_menu_held(delta)
	else:
		_gamepad_charge_held()
		_gamepad_aim_held(delta)
## R40: cámara con el mando en combate — cruceta ↑/↓ zoom, stick derecho
## orbita (y su vertical también acerca/aleja). Solo en BATTLE, porque en
## READY la cruceta apunta el lanzamiento.
func _poll_camera_gamepad(delta: float) -> void:
	if camera_rig == null or gamepad == null:
		return
	if state != State.BATTLE:
		return
	for pad in gamepad.connected_pads():
		var z := 0.0
		if gamepad.is_button(pad, GamepadInput.BTN_DPAD_UP):
			z -= 1.0
		if gamepad.is_button(pad, GamepadInput.BTN_DPAD_DOWN):
			z += 1.0
		var ry: float = gamepad.axis(pad, JOY_AXIS_RIGHT_Y)
		var rx: float = gamepad.axis(pad, JOY_AXIS_RIGHT_X)
		if absf(ry) > 0.25:
			z += ry
		if absf(rx) > 0.25:
			camera_rig.orbit_by(-rx * delta * 1.8, 0.0)
		if absf(z) > 0.0:
			camera_rig.zoom_by(z * delta * 9.0)

func _process(_delta: float) -> void:
	# La camara lenta no debe alargar la espera del resultado ni el aviso:
	# los temporizadores de interfaz van con tiempo real.
	_update_slowmo()
	var ui_delta: float = _delta
	if _slowmo_until_ms > 0:
		ui_delta = _delta / maxf(Engine.time_scale, 0.05)
	if _impact_notice_timer > 0.0:
		_impact_notice_timer = maxf(0.0, _impact_notice_timer - _delta)
		if _impact_notice_timer == 0.0 and impact_notice != null:
			impact_notice.visible = false
	if _last_spin_timer > 0.0:
		_last_spin_timer = maxf(0.0, _last_spin_timer - ui_delta)
		if _last_spin_timer == 0.0 and last_spin_label != null:
			last_spin_label.visible = false
	if _guard_hint_timer > 0.0:
		_guard_hint_timer = maxf(0.0, _guard_hint_timer - _delta)
		if _guard_hint_timer == 0.0 and state == State.BATTLE:
			_update_status()
	if gamepad != null:
		_poll_gamepad()
		_gamepad_held(_delta)
		_poll_camera_gamepad(_delta)
		_update_pad_status()
		if pad_probe_layer != null and pad_probe_layer.visible:
			_update_pad_probe()
	_update_audio(_delta)
	if _exit_arm_t > 0.0:
		_exit_arm_t = maxf(0.0, _exit_arm_t - _delta)
		if _exit_arm_t == 0.0:
			_refresh_menu_chip()
	# R23: avance de la pantalla de resultado (contador, sin corrutina).
	if state == State.RESULT:
		if match_over:
			_result_wait = -1.0
		elif _result_wait < 0.0:
			# Vigilante: un resultado sin espera armada no puede quedarse colgado.
			_result_wait = 2.5
		else:
			_result_wait -= ui_delta
			if _result_wait <= 0.0:
				_result_wait = -1.0
				if _result_pending_sudden and sudden_death_restart:
					sudden_death_restart = false
				_result_pending_sudden = false
				_reset_battle()
	elif _result_wait >= 0.0:
		_result_wait = -1.0
	if p1_boost_cd > 0.0:
		p1_boost_cd = maxf(0.0, p1_boost_cd - _delta)
	if p2_boost_cd > 0.0:
		p2_boost_cd = maxf(0.0, p2_boost_cd - _delta)
	if _boost_flash_p1 > 0.0:
		_boost_flash_p1 = maxf(0.0, _boost_flash_p1 - _delta)
	if _boost_flash_p2 > 0.0:
		_boost_flash_p2 = maxf(0.0, _boost_flash_p2 - _delta)
	if camera_rig != null and camera_rig.has_method("set_setup_mode"):
		camera_rig.set_setup_mode(state == State.SELECT or state == State.READY_P1 or state == State.READY_P2 or state == State.LAUNCH)
	if camera_rig != null and camera_rig.has_method("set_focus"):
		if state == State.BATTLE:
			var mid: Vector3 = (p1.global_position + p2.global_position) * 0.5
			camera_rig.set_focus(mid * 0.32)
		else:
			camera_rig.set_focus(Vector3.ZERO)
	# R42: cámara viva — se acerca cuando los trompos se van a chocar.
	if camera_rig != null and camera_rig.has_method("set_battle_energy"):
		if state == State.BATTLE and p1 != null and p2 != null:
			var sep: float = p1.global_position.distance_to(p2.global_position)
			camera_rig.set_battle_energy(1.0 - smoothstep(0.30, 2.20, sep))
		else:
			camera_rig.set_battle_energy(0.0)
	var in_ready: bool = state == State.READY_P1 or state == State.READY_P2
	if in_ready and (p1_charging or p2_charging):
		if p1_charging:
			p1_charge_time = minf(p1_charge_time + _delta, CHARGE_TIME_MAX * CHARGE_OVER_LIMIT)
		if p2_charging:
			p2_charge_time = minf(p2_charge_time + _delta, CHARGE_TIME_MAX * CHARGE_OVER_LIMIT)
		var shown := maxf(p1_charge_time if p1_charging else 0.0, p2_charge_time if p2_charging else 0.0)
		var ratio_shown := shown / CHARGE_TIME_MAX
		status_label.text = ("¡SUELTA! %d%%" % int(ratio_shown * 100.0)) if ratio_shown >= PERFECT_CHARGE_MIN and ratio_shown <= 1.0 else ("Pasado %d%%" % int(ratio_shown * 100.0) if ratio_shown > 1.0 else "Cargando %d%%" % int(ratio_shown * 100.0))
		_refresh_charge_status()
		$UI/HUD/ChargeBar.value = clampf(ratio_shown * 100.0, 0.0, 100.0)
		_update_arrow()
		_update_launcher()
	if launcher_pulse > 0.0:
		launcher_pulse = maxf(0.0, launcher_pulse - _delta)
		_update_launcher()

func _physics_process(delta: float) -> void:
	if state == State.BATTLE:
		if mode_select != null and mode_select.selected == 0:
			_cpu_tick(delta)
		_check_result()
		_update_launcher()
	_update_hud()

func _check_result() -> void:
	if state != State.BATTLE:
		return
	if not p1.launched or not p2.launched:
		return
	var result := Rules.evaluate(_finish_data(p1), _finish_data(p2))
	var kind := str(result.get("result", "CONTINUE"))
	if kind == "CONTINUE":
		return
	_end_battle(result, "")

func _finish_data(bey: Node) -> Dictionary:
	return {
		"finish": bey.finish_type,
		"time": bey.finish_time,
		"out_of_play": bey.out_of_play,
		"contacted": bey.contacted,
		"battle_time": bey.battle_time,
	}

func _end_battle(result: Dictionary, fallback: String) -> void:
	play_sfx("result", 0.0, 1.0)
	state = State.RESULT
	# R23: cada resultado arranca con la espera desarmada; la propia función
	# la vuelve a armar al final si toca avanzar solo.
	_result_wait = -1.0
	_result_pending_sudden = false
	_result_id += 1
	# El aviso de ultima vuelta no debe taparse con el retrato del ganador.
	_last_spin_timer = 0.0
	if last_spin_label != null:
		last_spin_label.visible = false
	_update_ui_screen()
	_refresh_menu_chip()
	var winner := str(result.get("winner", ""))
	var finish := str(result.get("finish", ""))
	var points := int(result.get("points", 0))
	if finish in ["BURST", "OVER", "XTREEME"]:
		start_slowmo()
	if camera_rig != null and camera_rig.has_method("punch"):
		camera_rig.punch(0.12)
	var text := ""
	var is_draw := str(result.get("result", "")) == "DRAW"
	var p1_spin: float = p1.get_spin_speed() if p1 != null else 0.0
	var p2_spin: float = p2.get_spin_speed() if p2 != null else 0.0
	if is_draw and finish == "SPIN" and p1_spin > 0.5 and p2_spin > 0.5:
		var sd := _sudden_death_outcome(p1_spin, p2_spin)
		winner = str(sd.get("winner", ""))
		points = int(sd.get("points", 0))
		if winner == "":
			text = str(sd.get("text", ""))
			sudden_death_restart = bool(sd.get("restart", false))
		else:
			finish = "SPIN_TIEBREAK"
			text = ""
			sudden_death_restart = false
	# R30: el marcador cuenta RONDAS ganadas, no los puntos oficiales del
	# final. Cada ronda ganada suma 1 (si no, un Burst ponia 2 de golpe y
	# parecia que se habian jugado dos rondas). El tipo de final se sigue
	# anunciando en el texto, pero ya sin puntuacion.
	if winner != "":
		points = 1
	if winner == "P1":
		p1_score += points
		_record_round(winner)
		text = "¡Gana P1 · %s! %s (+%d)" % [str(models[p1_select.selected].get("name", "P1")), _finish_label(finish), points]
	elif winner == "P2":
		p2_score += points
		_record_round(winner)
		text = "¡Gana P2 · %s! %s (+%d)" % [str(models[_rival_index()].get("name", "P2")), _finish_label(finish), points]
	elif is_draw:
		if text == "":
			text = "¡Empate! Sin puntos"
	elif str(result.get("result", "")) == "RESTART":
		text = "Sin contacto: se reinicia la batalla"
	else:
		text = fallback if fallback != "" else "Sin resultado"
	# R23+: la melodía suena al terminar cada ronda (y con ella la final), no
	# solo cuando la partida se decide. Los draws/reinicio no la tocan.
	if winner != "" and str(result.get("result", "")) != "RESTART":
		_play_result_melody(winner)
	_set_scoreboard()
	if OS.get_cmdline_user_args().has("--traza-mando"):
		print("Ronda decidida: ganador='", winner, "' final=", finish, " puntos=", points,
			" -> marcador ", p1_score, "-", p2_score, " | ", text)
	# El resultado se anuncia en grande con el NOMBRE del blade ganador.
	var winner_name := ""
	var winner_blade: Dictionary = {}
	if winner == "P1":
		winner_blade = models[p1_select.selected]
		winner_name = str(winner_blade.get("name", "P1"))
	elif winner == "P2":
		winner_blade = models[_rival_index()]
		winner_name = str(winner_blade.get("name", "P2"))
	if winner_name != "":
		var accent := UiTheme.ACCENT if winner == "P1" else Color(1.0, 0.62, 0.25)
		var headline := "¡GANA " + winner + " · " + winner_name + "!\n" + _finish_label(finish) + "  (+%d)" % points
		winner_label.text = headline
		# R22: 46 px (eran 62) para que las dos líneas quepan entre el retrato
		# y la fila de ayuda sin tapar el borde del estadio.
		winner_label.add_theme_font_size_override("font_size", 46)
		winner_label.add_theme_color_override("font_color", accent)
		winner_label.offset_top = -16.0
		winner_label.offset_bottom = 120.0
		winner_label.scale = Vector2(1.12, 1.12)
		winner_label.visible = true
		var pop := winner_label.create_tween()
		pop.tween_property(winner_label, "scale", Vector2.ONE, 0.28).set_ease(Tween.EASE_OUT)
		_show_winner_portrait(winner_blade, accent)
		_victory_fx(p1 if winner == "P1" else p2)
		# R22: el titular grande ya lo dice todo; el rótulo pequeño se partía en
		# dos líneas y el «(+1)» caía detrás del retrato (texto triplicado).
		result_label.text = ""
		result_label.hide()
	else:
		winner_label.hide()
		_hide_winner_portrait()
		result_label.text = text
		result_label.show()
	status_label.text = text
	if winner != "" and (p1_score >= MATCH_TO or p2_score >= MATCH_TO):
		match_over = true
		if OS.get_cmdline_user_args().has("--traza-mando"):
			print("PARTIDA GANADA por ", winner, " ", p1_score, "-", p2_score)
		# R27: si gana P1 la partida, la melodia de ronda deja paso a la
		# fanfarria 8-bit (mismo reproductor, corta la anterior). Si gana P2 se
		# mantiene la melodia de derrota.
		if winner == "P1":
			play_melody("fanfare")
		winner_label.text = "¡GANA %s · %s!\n%s  (+%d)\nPARTIDA GANADA" % [winner, winner_name, _finish_label(finish), points]
		winner_label.add_theme_font_size_override("font_size", 40)
		winner_label.offset_top = -84.0
		winner_label.offset_bottom = 84.0
		if winner_portrait != null:
			winner_portrait.offset_top = -266.0
			winner_portrait.offset_bottom = -94.0
		_result_wait = -1.0
		_result_pending_sudden = false
		_set_hint("Enter = nueva partida · R = menú")
		return
	if sudden_death_restart:
		_set_hint("Muerte rápida: nueva ronda en " + str(Config.SUDDEN_DEATH_DELAY) + " s... Enter = seguir")
		_result_wait = Config.SUDDEN_DEATH_DELAY
		_result_pending_sudden = true
		return
	var result_delay := 2.5
	if winner != "" and melody_player != null and melody_player.stream != null:
		result_delay = maxf(result_delay, melody_player.stream.get_length())
	_set_hint("Siguiente batalla… Enter/A = seguir · R = menú")
	_result_wait = result_delay
	_result_pending_sudden = false

## Muerte rápida para SPIN 0/0: hasta N rondas sin puntos; después se decide
## con el giro restante medido y, si está empatado, empate técnico.
func _sudden_death_outcome(p1_spin: float, p2_spin: float) -> Dictionary:
	sudden_death_rounds += 1
	if sudden_death_rounds <= Config.SUDDEN_DEATH_MAX:
		return {
			"winner": "",
			"points": 0,
			"restart": true,
			"text": "Muerte rápida: SPIN 0/0 · ronda %d/%d" % [sudden_death_rounds, Config.SUDDEN_DEATH_MAX],
		}
	if absf(p1_spin - p2_spin) > Config.SUDDEN_DEATH_SPIN_EPS:
		var w := "P1" if p1_spin > p2_spin else "P2"
		return {"winner": w, "points": 1, "restart": false, "text": ""}
	return {"winner": "", "points": 0, "restart": false, "text": "Empate técnico (SPIN 0/0)"}

## Fuego artificial breve sobre el ganador, además del cartel de la HUD.
func _victory_fx(bey: Node) -> void:
	if bey == null or not is_instance_valid(bey):
		return
	var parent := get_parent()
	if parent == null:
		return
	var holder := Node3D.new()
	holder.name = "VictoryFX"
	parent.add_child(holder)
	holder.global_position = (bey as Node3D).global_position + Vector3.UP * 0.35
	var label := Label3D.new()
	label.text = "¡GANADOR!"
	label.font_size = 72
	label.pixel_size = 0.005
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.85, 0.35)
	label.outline_size = 14
	holder.add_child(label)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.78, 0.28)
	light.light_energy = 4.0
	light.omni_range = 2.2
	holder.add_child(light)
	var tween := holder.create_tween()
	tween.set_parallel(true)
	tween.tween_property(holder, "position", holder.position + Vector3.UP * 0.7, 0.9)
	tween.tween_property(light, "light_energy", 0.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	tween.set_parallel(false)
	tween.tween_callback(holder.queue_free)

func _finish_label(finish: String) -> String:
	match finish:
		"SPIN":
			return "Spin Finish"
		"SPIN_TIEBREAK":
			return "Tiebreak por giro"
		"OVER":
			return "Over Finish"
		"XTREEME":
			return "Xtreme Finish"
		"BURST":
			return "Burst"
		"OWN":
			return "Own Finish"
		_:
			return finish

