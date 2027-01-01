extends SceneTree
## Captura de combate real para revisar la lectura del marcador.
var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 60:
		if main.splash != null:
			main.splash.queue_free()
			main.splash = null
		main._reset_battle()
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 2.0)
		main.p1_score = 2
		main.p2_score = 1
		main._update_status()
	if frames == 118:
		main.p1.desired_spin = main.p1.spin_speed * 0.15
		main.p2.burst_meter = main.p2.burst_resistance * 0.8
		main._update_hud()
	if frames == 120:
		var img := root.get_texture().get_image()
		var err := img.save_png("res://hud_review.png")
		print("HUD CAPTURE: ", err)
		quit(0 if err == OK else 1)
		return true
	return false
