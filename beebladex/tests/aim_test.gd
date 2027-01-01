extends SceneTree

## Regression test: the aim angle steers the launch without changing power.
## Default aim is straight at the opponent; ↑/↓ turn the active launcher in
## 3° steps up to ±18°; the real launch follows the aimed direction; 2P keeps
## one aim per player and the reset clears both.

var main: Node
var elapsed := 0.0
var phase := 0
var ok := true
var aimed_p1 := Vector3.ZERO

func _key(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = pressed
	main._input(ev)

func _process(delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	elapsed += delta
	match phase:
		0:
			if elapsed >= 0.30:
				# Default aim: straight at the opponent for both sides.
				ok = ok and main._launch_dir(1) == Vector3.BACK
				ok = ok and main._launch_dir(2) == Vector3.FORWARD
				main.get_node("UI/Panel/VBox/LaunchButton").pressed.emit()
				phase = 1
		1:
			if elapsed >= 0.55:
				for i in 6:
					_key(KEY_UP, true)
				ok = ok and is_equal_approx(main.p1_aim_deg, 18.0)
				_key(KEY_UP, true)
				ok = ok and is_equal_approx(main.p1_aim_deg, 18.0)
				var turned: Vector3 = main._launch_dir(1)
				ok = ok and absf(turned.x) > 0.25 and turned.dot(Vector3.BACK) > 0.9
				for i in 14:
					_key(KEY_DOWN, true)
				ok = ok and is_equal_approx(main.p1_aim_deg, -18.0)
				for i in 10:
					_key(KEY_UP, true)
				ok = ok and is_equal_approx(main.p1_aim_deg, 12.0)
				aimed_p1 = main._launch_dir(1)
				ok = ok and aimed_p1.length() > 0.999
				main.get_node("UI/HUD/LaunchFastButton").pressed.emit()
				phase = 2
		2:
			if main.p1.launched:
				# Same quick-launch power, but the launch direction follows the aim.
				ok = ok and is_equal_approx(main.p1_power, 2.5)
				ok = ok and main.p1._drop_velocity.normalized().dot(aimed_p1) > 0.999
				phase = 3
		3:
			# Reset clears the aim; 2P is simultaneous (P2 aims with W/S).
			main._reset_battle()
			ok = ok and is_equal_approx(main.p1_aim_deg, 0.0) and is_equal_approx(main.p2_aim_deg, 0.0)
			ok = ok and main._launch_dir(1) == Vector3.BACK
			main.mode_select.selected = 1
			main._on_mode_select_item_selected(1)
			ok = ok and main.state == main.State.READY_P1
			for i in 3:
				_key(KEY_UP, true)
			ok = ok and is_equal_approx(main.p1_aim_deg, 9.0)
			for i in 4:
				_key(KEY_S, true)
			ok = ok and is_equal_approx(main.p2_aim_deg, -12.0)
			ok = ok and is_equal_approx(main.p1_aim_deg, 9.0)
			var d1: Vector3 = Vector3.BACK.rotated(Vector3.UP, deg_to_rad(9.0))
			var d2: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(-12.0))
			ok = ok and main._launch_dir(1).dot(d1) > 0.999
			ok = ok and main._launch_dir(2).dot(d2) > 0.999
			main.get_node("UI/HUD/LaunchFastButton").pressed.emit()
			phase = 4
		4:
			if main.p2.launched:
				var d1: Vector3 = Vector3.BACK.rotated(Vector3.UP, deg_to_rad(9.0))
				var d2: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(-12.0))
				ok = ok and main.p1._drop_velocity.normalized().dot(d1) > 0.999
				ok = ok and main.p2._drop_velocity.normalized().dot(d2) > 0.999
				ok = ok and is_equal_approx(main.p1_power, 2.5) and is_equal_approx(main.p2_power, 2.5)
				print("AIM TEST: %s (p1_aim=%.0f p2_aim=%.0f dir1=%s dir2=%s)" % [
					"PASS" if ok else "FAIL", main.p1_aim_deg, main.p2_aim_deg,
					main._launch_dir(1), main._launch_dir(2)
				])
				quit(0 if ok else 1)
	return false
