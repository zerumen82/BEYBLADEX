extends SceneTree

## Regression test: "Lanzar rápido" must deliver START_POWER (2.5), not the
## 4.0 it used to give when the button value was read as charge seconds.

var main: Node
var elapsed := 0.0
var phase := 0
var power_ok := false
var launched_ok := false

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	elapsed += _delta
	match phase:
		0:
			if elapsed >= 0.30:
				main.get_node("UI/Panel/VBox/LaunchButton").pressed.emit()
				phase = 1
		1:
			if elapsed >= 0.55:
				var fast: Button = main.get_node("UI/HUD/LaunchFastButton")
				fast.pressed.emit()
				power_ok = absf(main.p1_power - 2.5) < 0.01 and main.state == main.State.LAUNCH
				phase = 2
		2:
			if elapsed >= 3.40:
				launched_ok = main.p1.launched and main.p2.launched
				var ok: bool = power_ok and launched_ok
				print("QUICK LAUNCH TEST: %s (p1_power=%.2f launched=%s/%s state=%d)" % [
					"PASS" if ok else "FAIL", main.p1_power, main.p1.launched, main.p2.launched, main.state
				])
				quit(0 if ok else 1)
	return false
