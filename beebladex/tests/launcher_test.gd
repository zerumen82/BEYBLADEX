extends SceneTree

## Checks the launch flow: charge, release, countdown, and both beys in play
## after "Go Shoot". Also checks the power scale from a tap and a long hold.
## Timing uses real seconds, because the countdown runs on a SceneTree timer.

var main: Node
var elapsed := 0.0
var tap_power := 0.0
var hold_power := 0.0
var countdown_seen := false
var launch_ok := false
var charged := false
var released := false
var started := false
var finished := false

func _key(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = pressed
	main._input(ev)

func _finish() -> void:
	var resolved_ok: bool = main.state == 4 or main.state == 5
	var ok: bool = launch_ok and countdown_seen and resolved_ok and tap_power < hold_power and hold_power >= 4.0 - 0.01
	print("LAUNCHER TEST: %s (state=%d countdown=%s launched=%s/%s tap=%.2f hold=%.2f)" % [
		"PASS" if ok else "FAIL", main.state, countdown_seen, main.p1.launched, main.p2.launched, tap_power, hold_power
	])
	quit(0 if ok else 1)

func _process(delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if finished:
		return false
	elapsed += delta
	if not started and elapsed >= 0.10:
		started = true
		main._start_match()
		main._reset_battle()
	if not charged and elapsed >= 0.30:
		charged = true
		_key(KEY_LEFT, true)
	if charged and not released and elapsed >= 0.55:
		released = true
		_key(KEY_LEFT, false)
		tap_power = main._power_from_charge(0.25)
		hold_power = main._power_from_charge(1.6)
	if released and not countdown_seen and elapsed >= 0.80:
		countdown_seen = main.state == 3 and main.winner_label.visible and not main.p1.launched
	if released and not launch_ok and main.p1.launched and main.p2.launched:
		launch_ok = true
		print("LAUNCH reached at t=%.2f s state=%d" % [elapsed, main.state])
	if elapsed > 12.0 or (launch_ok and (main.state == 5 or main.state == 4)):
		finished = true
		_finish()
	return false
