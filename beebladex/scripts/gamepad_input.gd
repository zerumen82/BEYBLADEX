extends Node
class_name GamepadInput

const DEADZONE := 0.35
const TRIGGER_THRESHOLD := 0.5
const BTN_A := JOY_BUTTON_A
const BTN_B := JOY_BUTTON_B
const BTN_X := JOY_BUTTON_X
const BTN_Y := JOY_BUTTON_Y
const BTN_LB := JOY_BUTTON_LEFT_SHOULDER
const BTN_RB := JOY_BUTTON_RIGHT_SHOULDER
const BTN_BACK := JOY_BUTTON_BACK
const BTN_START := JOY_BUTTON_START
const BTN_LSTICK := JOY_BUTTON_LEFT_STICK
const BTN_RSTICK := JOY_BUTTON_RIGHT_STICK
const BTN_DPAD_UP := JOY_BUTTON_DPAD_UP
const BTN_DPAD_DOWN := JOY_BUTTON_DPAD_DOWN
const BTN_DPAD_LEFT := JOY_BUTTON_DPAD_LEFT
const BTN_DPAD_RIGHT := JOY_BUTTON_DPAD_RIGHT

## Dispositivo HID DragonRise sin perfil reconocido por Godot: índices HID
## observados en el perfil previo del proyecto, traducidos a botones Godot.
const DRAGONRISE_BUTTONS := {
	0: BTN_X, 1: BTN_Y, 2: BTN_A, 3: BTN_B,
	4: BTN_LB, 5: BTN_RB, 8: BTN_BACK, 9: BTN_START,
	10: BTN_LSTICK,
	11: BTN_DPAD_UP, 12: BTN_DPAD_DOWN, 13: BTN_DPAD_LEFT, 14: BTN_DPAD_RIGHT,
}

var _manual := false
var _manual_buttons := {}
var _manual_axes := {}
var _buttons := {}
var _axes := {}
var _prev_triggers := {}
var _events: Array = []

func _ready() -> void:
	set_process(true)

func _process(_delta: float) -> void:
	if _manual:
		_poll_manual()
	else:
		_poll_real()

func _key(pad: int, id: int) -> String:
	return "%d:%d" % [pad, id]

func _poll_real() -> void:
	var pads: Array = Input.get_connected_joypads()
	for pad in pads:
		var dragonrise := not Input.is_joy_known(pad) and Input.get_joy_name(pad).to_lower().contains("dragonrise")
		if dragonrise:
			for raw in DRAGONRISE_BUTTONS:
				_set_button(pad, DRAGONRISE_BUTTONS[raw], Input.is_joy_button_pressed(pad, raw))
		else:
			for b in range(0, 20):
				_set_button(pad, b, Input.is_joy_button_pressed(pad, b))
		for a in range(0, 10):
			var value := Input.get_joy_axis(pad, a)
			if dragonrise and (a == 4 or a == 5):
				# En este HID el eje 4 es compartido; usarlo como gatillo
				# mantendría la carga activa al mover otro control.
				value = 1.0 if Input.is_joy_button_pressed(pad, 6 if a == 4 else 7) else 0.0
			_set_axis(pad, a, value)

func _poll_manual() -> void:
	# Las inyecciones de test se procesan aquí; los eventos ya se encolan.
	pass

func inject_button(pad: int, button: int, pressed: bool) -> void:
	_manual = true
	_manual_buttons[_key(pad, button)] = pressed
	_set_button(pad, button, pressed)

func inject_axis(pad: int, axis: int, value: float) -> void:
	_manual = true
	_manual_axes[_key(pad, axis)] = value
	_set_axis(pad, axis, value)

func clear_inject() -> void:
	_manual = false
	_manual_buttons.clear()
	_manual_axes.clear()
	_buttons.clear()
	_axes.clear()
	_prev_triggers.clear()
	_events.clear()

func _set_button(pad: int, button: int, pressed: bool) -> void:
	var k := _key(pad, button)
	var old: bool = _buttons.get(k, false)
	if old == pressed:
		return
	_buttons[k] = pressed
	_events.append({"type": "button", "pad": pad, "button": button, "pressed": pressed})

func _set_axis(pad: int, axis: int, value: float) -> void:
	var k := _key(pad, axis)
	var old: float = _axes.get(k, 0.0)
	if is_equal_approx(old, value):
		return
	_axes[k] = value
	if axis == 4 or axis == 5:
		_check_trigger(pad, axis == 4)

func _check_trigger(pad: int, left: bool) -> void:
	var on := _trigger_left(pad) if left else _trigger_right(pad)
	var prev: bool = _prev_triggers.get(_key(pad, 1 if left else 2), false)
	if on == prev:
		return
	_prev_triggers[_key(pad, 1 if left else 2)] = on
	_events.append({"type": "trigger", "pad": pad, "side": "left" if left else "right", "pressed": on})

func _trigger_left(pad: int) -> bool:
	return _axes.get(_key(pad, 4), 0.0) > TRIGGER_THRESHOLD

func _trigger_right(pad: int) -> bool:
	return _axes.get(_key(pad, 5), 0.0) > TRIGGER_THRESHOLD

func drain() -> Array:
	var out := _events
	_events = []
	return out

func is_button(pad: int, button: int) -> bool:
	return _buttons.get(_key(pad, button), false)

func axis(pad: int, axis: int) -> float:
	return _axes.get(_key(pad, axis), 0.0)

func trigger_left(pad: int) -> bool:
	return _trigger_left(pad)

func trigger_right(pad: int) -> bool:
	return _trigger_right(pad)

func connected_pads() -> Array:
	if _manual:
		var out: Array = []
		for k in _manual_buttons.keys():
			var p := int(str(k).split(":")[0])
			if not out.has(p):
				out.append(p)
		for k in _manual_axes.keys():
			var p := int(str(k).split(":")[0])
			if not out.has(p):
				out.append(p)
		return out
	return Input.get_connected_joypads()

func pad_name(pad: int) -> String:
	if _manual:
		return "Mando %d" % pad
	if pad >= 0 and Input.get_connected_joypads().has(pad):
		return Input.get_joy_name(pad)
	return "Mando %d" % pad

func dead_zone_axis(axis_value: float) -> float:
	return absf(axis_value) > DEADZONE
