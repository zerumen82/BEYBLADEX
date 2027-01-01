extends SceneTree

## Forces a burst on P2 and saves a PNG so the burst effect can be reviewed.

var main: Node
var frames := 0
var burst_frame := -1

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 30:
		main._reset_battle()
	if frames == 60:
		main.state = 4
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 2.0)
		main._update_status()
	if burst_frame < 0 and main.p2.contacted and main.state == main.State.BATTLE:
		main.p2.call("_burst")
		burst_frame = frames
	if burst_frame < 0 and frames > 600:
		push_error("Burst capture timed out waiting for physical contact")
		quit(1)
		return true
	if burst_frame >= 0 and frames == burst_frame + 10:
		var img := root.get_texture().get_image()
		if img == null:
			print("BURST SHOT: FAIL no image")
			quit(1)
			return true
		if img.save_png("res://burst_shot.png") != OK:
			quit(1)
			return true
		print("BURST SHOT: SAVED %dx%d (hud=%s panel=%s p2_launcher=%s)" % [
			img.get_width(), img.get_height(),
			main.get_node("UI/HUD").visible, main.get_node("UI/Panel").visible,
			main.p2_launcher.visible
		])
		quit(0)
		return true
	return false
