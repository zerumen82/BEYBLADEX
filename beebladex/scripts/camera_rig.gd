extends Node3D
## Cámara de BEYBLADEX.
## Por defecto: modo automático del lado de P1 (el jugador siempre queda
## delante, con su lanzador más cerca). Der/Izq del ratón orbitan a mano;
## rueda acerca/aleja; C cambia entre automática, jugador, cenital y frontal.

@export var rotation_speed: float = 0.005
@export var zoom_speed: float = 0.4
@export var min_distance: float = 2.5
@export var max_distance: float = 16.0
@export var min_pitch_deg: float = -80.0
@export var max_pitch_deg: float = -15.0

const AUTO_PITCH_DEG := -42.0
const SETUP_PITCH_DEG := -47.0
const AUTO_DISTANCE := 8.9
const SETUP_DISTANCE := 9.6
const AUTO_MAX_FOCUS := 0.28

var _yaw: float = deg_to_rad(210.0)
var _pitch: float = deg_to_rad(AUTO_PITCH_DEG)
var _distance: float = AUTO_DISTANCE
var _dragging: bool = false
var mode: String = "auto" # auto, player, top, front, free
var _base_yaw: float = deg_to_rad(210.0)
var _auto_t: float = 0.0
var _focus: Vector3 = Vector3.ZERO
var _focus_target: Vector3 = Vector3.ZERO
var _setup_mode: bool = true
var _stadium_scale: float = 1.0
## R28: empujon de acercamiento en los golpes fuertes (se desvanece solo).
var _punch: float = 0.0
const PUNCH_DECAY := 3.4
## R42: cámara viva — se acerca cuando los trompos se buscan y se aleja
## cuando orbitan separados. `_energy` 1 = pegados, 0 = lejos.
@export_range(0.0, 0.6) var dynamic_zoom: float = 0.22
var _energy: float = 0.0

func set_battle_energy(k: float) -> void:
	_energy = clampf(k, 0.0, 1.0)
const BASE_FOOTPRINT := 4.306856

@onready var _camera: Camera3D = $Camera3D

func _ready() -> void:
	set_player_side(true)
	set_preset("auto")

## Coloca la cámara en el lado de P1 para que su lanzador sea el más cercano.
## P1 a la izquierda (z negativa) -> cámara en -Z (yaw 210°);
## P1 a la derecha (z positiva) -> cámara en +Z (yaw 30°).
func set_player_side(p1_left: bool) -> void:
	_base_yaw = deg_to_rad(210.0 if p1_left else 30.0)
	if mode == "auto" or mode == "player":
		set_preset(mode)

func set_preset(name: String) -> void:
	mode = name
	match name:
		"auto":
			_yaw = _base_yaw
			_pitch = deg_to_rad(SETUP_PITCH_DEG if _setup_mode else AUTO_PITCH_DEG)
			_distance = (SETUP_DISTANCE if _setup_mode else AUTO_DISTANCE) * _stadium_scale
		"player":
			_yaw = _base_yaw
			_pitch = deg_to_rad(-30.0)
			_distance = 8.4 * _stadium_scale
		"top":
			_yaw = deg_to_rad(-90.0)
			_pitch = deg_to_rad(-75.0)
			_distance = 10.5 * _stadium_scale
		"free":
			# conserva la orientación actual
			pass
		"front":
			_yaw = 0.0
			_pitch = deg_to_rad(-28.0)
			_distance = 9.0 * _stadium_scale
	_apply_transform()

## Punto al que mira la cámara (centro del combate). Se limita el
## desplazamiento para que el estadio nunca se salga del encuadre.
## R28: acercamiento breve tras un impacto fuerte. `amount` es la fraccion de
## distancia que se recorta (0,06 = 6 %).
func punch(amount: float) -> void:
	_punch = maxf(_punch, clampf(amount, 0.0, 0.30))

func _decay_punch(delta: float) -> void:
	if _punch > 0.0:
		_punch = maxf(0.0, _punch - PUNCH_DECAY * _punch * delta - 0.0005)

func set_focus(point: Vector3) -> void:
	var flat := Vector3(point.x, 0.0, point.z)
	if flat.length() > AUTO_MAX_FOCUS:
		flat = flat.normalized() * AUTO_MAX_FOCUS
	_focus_target = flat

## Durante la carga/lanzamiento la cámara sube un poco para que el borde
## cercano no tape a los beys; en combate baja a un ángulo más cinematográfico.
func set_setup_mode(on: bool) -> void:
	_setup_mode = on

## Ajusta la distancia al tamaño de la huella del estadio activo (óvalo,
## velódromo, búnker…) para que las 4 esquinas sigan cabiendo en pantalla.
func set_stadium_scale(scale_factor: float) -> void:
	_stadium_scale = clampf(scale_factor, 1.0, 1.35)
	if mode != "free":
		set_preset(mode)

func reset_focus() -> void:
	_focus = Vector3.ZERO
	_focus_target = Vector3.ZERO
	if mode == "auto":
		_auto_t = 0.0
		_yaw = _base_yaw
		_pitch = deg_to_rad(SETUP_PITCH_DEG if _setup_mode else AUTO_PITCH_DEG)
		_distance = (SETUP_DISTANCE if _setup_mode else AUTO_DISTANCE) * _stadium_scale
	_apply_transform()

func _process(delta: float) -> void:
	_decay_punch(delta)
	if mode != "auto":
		if _focus != _focus_target:
			_focus = _focus.lerp(_focus_target, clampf(delta * 1.8, 0.0, 1.0))
			_apply_transform()
		return
	_auto_t += delta
	_focus = _focus.lerp(_focus_target, clampf(delta * 1.8, 0.0, 1.0))
	# Vaivén muy suave: la cámara respira sin perder el estadio entero.
	var target_pitch := deg_to_rad((SETUP_PITCH_DEG if _setup_mode else AUTO_PITCH_DEG) + 0.6 * sin(_auto_t * 0.27 + 1.1))
	var target_dist := ((SETUP_DISTANCE if _setup_mode else AUTO_DISTANCE) + 0.10 * sin(_auto_t * 0.22)) * _stadium_scale
	if not _setup_mode:
		target_dist *= GameConfig.BATTLE_CAMERA_DISTANCE_FACTOR
		# R42: zoom dinámico según lo cerca que estén los trompos.
		target_dist *= 1.0 - dynamic_zoom * _energy
	var ease := clampf(delta * 2.0, 0.0, 1.0)
	_yaw = _base_yaw + deg_to_rad(2.4) * sin(_auto_t * 0.33)
	_pitch = lerp(_pitch, target_pitch, ease)
	_distance = lerp(_distance, target_dist, ease)
	_apply_transform()

## R40: control de cámara para mando (zoom y órbita suaves).
func zoom_by(amount: float) -> void:
	mode = "free"
	_distance = clampf(_distance + amount, min_distance, max_distance)
	_apply_transform()

func orbit_by(dyaw: float, dpitch: float) -> void:
	mode = "free"
	_yaw += dyaw
	_pitch = clampf(_pitch + dpitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	_apply_transform()

## Cambia de preset (misma secuencia que la tecla C).
func cycle_preset() -> void:
	match mode:
		"auto":
			set_preset("player")
		"player":
			set_preset("top")
		"top":
			set_preset("front")
		_:
			set_preset("auto")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_EQUAL or kc == KEY_PLUS or kc == KEY_KP_ADD:
			zoom_by(-zoom_speed * 0.6)
			get_viewport().set_input_as_handled()
			return
		if kc == KEY_MINUS or kc == KEY_KP_SUBTRACT:
			zoom_by(zoom_speed * 0.6)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_C:
		cycle_preset()
		get_viewport().set_input_as_handled()
		return
	# Orbit only in free mode (or allow always with right drag and switch to free)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = event.pressed
			if event.pressed:
				mode = "free"
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			mode = "free"
			_distance = clamp(_distance - zoom_speed, min_distance, max_distance)
			_apply_transform()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			mode = "free"
			_distance = clamp(_distance + zoom_speed, min_distance, max_distance)
			_apply_transform()
	elif event is InputEventMouseMotion and _dragging:
		_yaw -= event.relative.x * rotation_speed
		_pitch -= event.relative.y * rotation_speed
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_apply_transform()
	elif event is InputEventScreenDrag:
		_yaw -= event.relative.x * rotation_speed
		_pitch -= event.relative.y * rotation_speed
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_apply_transform()

func _apply_transform() -> void:
	position = _focus
	rotation = Vector3(_pitch, _yaw, 0.0)
	if _camera:
		_camera.position = Vector3(0.0, 0.0, _distance * (1.0 - _punch))
