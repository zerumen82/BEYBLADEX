extends SceneTree

## R5: launch height setting (real rule: 20 cm maximum above the bowl) and
## 2P simultaneous charging (both players charge at the same time; the
## countdown starts when both have released).

var main: Node
var timer := 0.0
var phase := 0
var ok := true
var launch_y := 0.0
var expected_y := 0.0
var p1_power_2p := 0.0
var p2_power_2p := 0.0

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
	timer += delta
	match phase:
		0:
			if timer >= 0.30:
				ok = ok and main.launch_height_cm == 20
				ok = ok and main.get_node_or_null("UI/Panel/VBox/HeightRow/HeightSelect") != null
				main._on_height_selected(1)  # 10 cm
				ok = ok and main.launch_height_cm == 10
				main.get_node("UI/Panel/VBox/LaunchButton").pressed.emit()
				phase = 1
		1:
			if main.state == main.State.READY_P1:
				# In 1P the right arrow must not charge the CPU player.
				_key(KEY_RIGHT, true)
				ok = ok and not main.p2_charging
				_key(KEY_RIGHT, false)
				main.get_node("UI/HUD/LaunchFastButton").pressed.emit()
				phase = 2
		2:
			if main.p1.launched and main.p2.launched:
				launch_y = main.p1.global_position.y
				var spawn: Vector3 = main._spawn_for(1)
				expected_y = main.stadium_node.surface_height_at(spawn.x, spawn.z) + 1.0
				ok = ok and absf(main.p1.launch_height - 1.0) < 0.001
				ok = ok and absf(launch_y - expected_y) < 0.05
				ok = ok and main.stadium_node.surface_height_at(spawn.x, spawn.z) + main.p1.launch_height <= 2.0 + main.stadium_node.surface_height_at(spawn.x, spawn.z)
				# 2P simultaneous: P1 holds <- and P2 holds -> at the same time.
				main._reset_battle()
				main.mode_select.selected = 1
				main._on_mode_select_item_selected(1)
				_key(KEY_LEFT, true)
				_key(KEY_RIGHT, true)
				ok = ok and main.p1_charging and main.p2_charging
				timer = 0.0
				phase = 3
		3:
			if timer >= 0.80:
				_key(KEY_LEFT, false)
				_key(KEY_RIGHT, false)
				ok = ok and main.state == main.State.LAUNCH
				ok = ok and main.p1_power > 0.7 and absf(main.p1_power - main.p2_power) < 0.15
				p1_power_2p = main.p1_power
				p2_power_2p = main.p2_power
				phase = 4
		4:
			if main.p1.launched and main.p2.launched:
				ok = ok and main.state == main.State.BATTLE
				ok = ok and absf(main.p1.launch_height - 1.0) < 0.001
				print("LAUNCH RULES TEST: %s height=%.1f cm y=%.2f (expected %.2f) 2p_power=%.2f/%.2f" % [
					"PASS" if ok else "FAIL", main.p1.launch_height * 10.0, launch_y, expected_y, p1_power_2p, p2_power_2p
				])
				quit(0 if ok else 1)
	return false
