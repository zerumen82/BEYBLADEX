extends SceneTree

## Regression test: Iniciar partida -> cargar con ← -> soltar -> 3-2-1 ->
## combat HUD. 1P manual flow.

var main: Node
var elapsed := 0.0
var phase := 0
var ok := true
var charging := false

func _button() -> Button:
	return main.get_node("UI/Panel/VBox/LaunchButton")

func _key(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = pressed
	main._input(ev)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	elapsed += _delta
	match phase:
		0:
			if elapsed >= 0.5:
				ok = ok and main.state == main.State.SELECT
				ok = ok and main.get_node("UI/Panel").visible and not main.get_node("UI/HUD").visible
				_button().emit_signal("pressed")
				phase = 1
		1:
			if elapsed >= 1.2:
				ok = ok and main.state == main.State.READY_P1
				ok = ok and not main.get_node("UI/Panel").visible and main.get_node("UI/HUD").visible
				ok = ok and main.get_node("UI/HUD/ChargeBar").visible and main.get_node("UI/HUD/ChargeStatus").visible
				ok = ok and main.get_node("UI/HUD/LaunchFastButton").visible
				_key(KEY_LEFT, true)
				charging = true
				phase = 2
		2:
			if elapsed >= 2.2:
				_key(KEY_LEFT, false)
				charging = false
				phase = 3
		3:
			if elapsed >= 4.5:
				ok = ok and (main.state == main.State.BATTLE or main.state == main.State.RESULT)
				ok = ok and main.get_node("UI/HUD").visible and not main.get_node("UI/Panel").visible
				ok = ok and main.p1.launched and main.p2.launched
				ok = ok and not main.p1_launcher.visible and not main.p2_launcher.visible
				ok = ok and not main.get_node("UI/HUD/LaunchFastButton").visible
				print("START FLOW TEST: %s (state=%d hud=%s panel=%s p1_launched=%s p2_launched=%s launchers=%s/%s)" % [
					"PASS" if ok else "FAIL", main.state,
					main.get_node("UI/HUD").visible, main.get_node("UI/Panel").visible,
					main.p1.launched, main.p2.launched,
					main.p1_launcher.visible, main.p2_launcher.visible
				])
				quit(0 if ok else 1)
		99:
			quit(1)
	return false