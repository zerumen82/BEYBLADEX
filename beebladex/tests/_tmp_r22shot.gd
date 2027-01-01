extends SceneTree
var main: Node
var f := 0
var t := 0.0
var phase := 0
func _process(delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	t += delta
	if f < 14:
		return false
	if phase == 0:
		if main.splash != null:
			main.splash.skip()
		main.p2_select.selected = 0
		main._apply_models()
		phase = 1; t = 0.0
	elif phase == 1 and t > 0.4:
		_save("res://_r22_menu.png")
		main._start_match()
		phase = 2; t = 0.0
	elif phase == 2 and t > 0.4:
		_save("res://_r22_ready.png")
		main._quick_launch()
		phase = 3; t = 0.0
	elif phase == 3 and main.state == main.State.BATTLE and t > 1.5:
		_save("res://_r22_battle.png")
		main.p1_score = 0
		main.p2_score = 0
		main._end_battle({"winner": "P1", "finish": "BURST", "points": 2}, "")
		phase = 4; t = 0.0
	elif phase == 4 and t > 0.8:
		_save("res://_r22_result.png")
		main.p1_score = main.MATCH_TO
		main._end_battle({"winner": "P1", "finish": "XTREME", "points": 2}, "")
		phase = 5; t = 0.0
	elif phase == 5 and t > 0.8:
		_save("res://_r22_over.png")
		print("r22 shots done")
		quit(0)
		return true
	if t > 20.0 and phase >= 2:
		print("TIMEOUT phase=", phase, " state=", main.state)
		quit(1)
		return true
	return false
func _save(path: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(path)
