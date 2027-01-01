extends SceneTree
## Regresión del X-Impulso en combate (R21): Espacio para P1 (y Enter para P2
## en 2P local) da un tirón hacia el rival pagado con giro, con recarga de
## 2,5 s, sonido y medidor. Sin giro suficiente no se aplica.

var main: Node
var f := 0
var ok := true
var spin_before := 0.0
var v_before := Vector3.ZERO
var dir_to_enemy := Vector3.ZERO
var events_before := 0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 30:
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 3.0)
	if f == 31:
		# Colocar ambas beys separadas y quietas para medir el tirón exacto.
		main.p1.global_position = Vector3(-1.4, main.stadium_node.surface_height_at(-1.4, 0.0) + 0.03, 0.0)
		main.p2.global_position = Vector3(1.4, main.stadium_node.surface_height_at(1.4, 0.0) + 0.03, 0.0)
		main.p1.linear_velocity = Vector3.ZERO
		main.p2.linear_velocity = Vector3.ZERO
		main.p1.desired_spin = main.p1.spin_speed
		main.p2.desired_spin = main.p2.spin_speed
		main.p1._drop_pending = false
		main.p2._drop_pending = false
	if f == 32:
		# Medidores creados y visibles solo en combate.
		chk(main.boost_label_p1 != null and main.boost_bar_p1 != null, "B_METERS")
		chk(main.boost_label_p2 != null and main.boost_bar_p2 != null, "B_METERS_P2")
		main._update_boost_meters()
		chk(main.boost_label_p1.visible == true and main.boost_bar_p1.visible == true, "B_METERS_VISIBLE")
		chk(main.boost_label_p2.visible == false, "B_P2_HIDDEN_1P")
		chk(str(main.boost_label_p1.text).contains("ESPACIO"), "B_LABEL")
		# Preparar estado limpio y pulsar Espacio.
		main.p1.global_position = Vector3(-1.4, main.stadium_node.surface_height_at(-1.4, 0.0) + 0.03, 0.0)
		main.p2.global_position = Vector3(1.4, main.stadium_node.surface_height_at(1.4, 0.0) + 0.03, 0.0)
		main.p1.linear_velocity = Vector3.ZERO
		main.p1.desired_spin = main.p1.spin_speed
		main.p1_boost_cd = 0.0
		spin_before = absf(main.p1.desired_spin)
		dir_to_enemy = main.p2.global_position - main.p1.global_position
		dir_to_enemy.y = 0.0
		dir_to_enemy = dir_to_enemy.normalized()
		v_before = main.p1.linear_velocity
		events_before = main.sfx_events
		main._input(_key(KEY_SPACE))
	if f == 33:
		chk(main.p1.boost_uses == 1, "B_USED")
		chk(main.sfx_events == events_before + 1, "B_SFX")
		chk(main.p1_boost_cd > 1.5 and main.p1_boost_cd <= main.BOOST_COOLDOWN, "B_COOLDOWN")
		var spin_after := absf(main.p1.desired_spin)
		# ~12 % del giro pagado (margen por el decaimiento de un frame).
		chk(spin_after <= spin_before * 0.90, "B_SPIN_PAID")
		chk(spin_after >= spin_before * 0.84, "B_SPIN_NOT_OVERPAID")
		var v_after: Vector3 = main.p1.linear_velocity - v_before
		v_after.y = 0.0
		var toward: float = v_after.dot(dir_to_enemy)
		chk(toward > 1.2, "B_IMPULSE_DIR")
		chk(absf(v_after.cross(dir_to_enemy).length()) < 1.5, "B_IMPULSE_STRAIGHT")
		# En 1P, Enter no da impulso a la CPU.
		var p2_uses: int = main.p2.boost_uses
		main._input(_key(KEY_ENTER))
		chk(main.p2.boost_uses == p2_uses, "B_P2_ENTER_1P")
		# En recarga no se puede repetir.
		main._input(_key(KEY_SPACE))
		chk(main.p1.boost_uses == 1, "B_COOLDOWN_BLOCK")
		# El medidor marca la recarga y el aviso.
		main._update_boost_meters()
		chk(main.boost_bar_p1.value < 99.0, "B_BAR_COOLDOWN")
		# Nada más usarlo el rótulo avisa con el destello; luego marca la recarga.
		chk(str(main.boost_label_p1.text).contains("X-IMPULSO"), "B_LABEL_FLASH")
		main._boost_flash_p1 = 0.0
		main._update_boost_meters()
		chk(str(main.boost_label_p1.text).contains("RECARGANDO"), "B_LABEL_CD")
		# Pasada la recarga vuelve a estar listo.
		main.p1_boost_cd = 0.0
		main._update_boost_meters()
		chk(main.boost_bar_p1.value > 99.0, "B_BAR_READY")
		chk(str(main.boost_label_p1.text).contains("LISTO"), "B_LABEL_READY")
		main.p1.desired_spin = main.p1.spin_speed
		main.p1.linear_velocity = Vector3.ZERO
		main._input(_key(KEY_SPACE))
		chk(main.p1.boost_uses == 2, "B_SECOND_USE")
		# Con poco giro no se aplica (no regala el impulso).
		main.p1_boost_cd = 0.0
		main.p1.desired_spin = main.p1.spin_speed * 0.08
		main._input(_key(KEY_SPACE))
		chk(main.p1.boost_uses == 2, "B_LOW_SPIN_BLOCK")
		main.p1.desired_spin = main.p1.spin_speed
		# 2P: Enter da impulso a P2 y su medidor es visible.
		main.mode_select.selected = 1
		main.p2_boost_cd = 0.0
		main.p2.desired_spin = main.p2.spin_speed
		main._update_boost_meters()
		chk(main.boost_label_p2.visible == true, "B_P2_VISIBLE_2P")
		var p2_spin_before := absf(main.p2.desired_spin)
		main._input(_key(KEY_ENTER))
		chk(main.p2.boost_uses == 1, "B_P2_ENTER_2P")
		chk(absf(main.p2.desired_spin) <= p2_spin_before * 0.90, "B_P2_SPIN_PAID")
		chk(main.p2_boost_cd > 1.5, "B_P2_COOLDOWN")
		main.p1_boost_cd = 0.0
		main.p1.desired_spin = main.p1.spin_speed
		var guard_spin: float = main.p1.desired_spin
		main._input(_key(KEY_Q))
		chk(main.p1.guard_until > main.p1.battle_time, "GUARD_ACTIVE")
		chk(main.p1.desired_spin < guard_spin, "GUARD_COST")
		chk(main.p1_boost_cd > 0.0 and not main._try_boost(1), "GUARD_SHARED_COOLDOWN")
		print("  p1_boost_uses=", main.p1.boost_uses, " p2_boost_uses=", main.p2.boost_uses, " spin_ratio=", snappedf(absf(main.p1.desired_spin) / main.p1.spin_speed, 0.01))
	if f == 36:
		print("BOOST TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
