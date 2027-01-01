extends SceneTree

## Checks the launch setup: spawn side, side swap, launch direction, and the
## 20 cm release height. The beys must land inside the stadium.

var main: Node
var frames := 0
var side_ok := false
var height_ok := false
var spin_ok := false
var landed := {}

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 10:
		var p1_left: bool = main.p1.global_position.z < 0.0 and main.p2.global_position.z > 0.0
		side_ok = p1_left and main._launch_dir(1) == Vector3.BACK and main._launch_dir(2) == Vector3.FORWARD
	if frames == 20:
		main.get_node("UI/Panel/VBox/ModeRow/SwapButton").pressed.emit()
		main.get_node("UI/Panel/VBox/LaunchButton").pressed.emit()
		var p1_right: bool = main.p1.global_position.z > 0.0 and main.p2.global_position.z < 0.0
		side_ok = side_ok and p1_right and main._launch_dir(1) == Vector3.FORWARD and main._launch_dir(2) == Vector3.BACK
	if frames == 30:
		main.state = 4
		main.p1.launch(Vector3.FORWARD, 3.0)
		main.p2.launch(Vector3.BACK, 3.0)
		height_ok = main.p1.global_position.y > 1.9
	if frames > 30:
		for bey in [main.p1, main.p2]:
			if not landed.has(bey) and not bey._drop_pending:
				var pos: Vector3 = bey.global_position
				landed[bey] = Vector2(pos.x, pos.z).length() <= main.stadium_node.battle_radius
	if frames == 120:
		spin_ok = main.p1.get_spin_speed() > 2.0 and main.p2.get_spin_speed() > 2.0
	if frames == 240:
		var p1_inside: bool = landed.get(main.p1, false)
		var p2_inside: bool = landed.get(main.p2, false)
		var ok: bool = side_ok and height_ok and p1_inside and p2_inside and spin_ok
		print("LAUNCH SETUP: %s side=%s height=%s inside=%s/%s spinning=%s (state=%d p1_fin=%s p2_fin=%s)" % [
			"PASS" if ok else "FAIL", side_ok, height_ok, p1_inside, p2_inside, spin_ok,
			main.state, main.p1.finish_type, main.p2.finish_type
		])
		quit(0 if ok else 1)
		return false
	return false
