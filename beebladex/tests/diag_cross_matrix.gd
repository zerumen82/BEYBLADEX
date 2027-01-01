extends SceneTree

## Temporary diagnostic: cross matrix of sides, models and powers.

const SCENARIOS := [
	{"label": "Sol/Sol 2/2 P1-izq", "m1": 0, "m2": 0, "p1": 2.0, "p2": 2.0, "left": true},
	{"label": "Sol/Sol 2/2 P1-der", "m1": 0, "m2": 0, "p1": 2.0, "p2": 2.0, "left": false},
	{"label": "Sol/Sol 4/4 P1-izq", "m1": 0, "m2": 0, "p1": 4.0, "p2": 4.0, "left": true},
	{"label": "Sol/Sol 4/4 P1-der", "m1": 0, "m2": 0, "p1": 4.0, "p2": 4.0, "left": false},
	{"label": "Sol/Drake 2/2 P1-izq", "m1": 0, "m2": 1, "p1": 2.0, "p2": 2.0, "left": true},
	{"label": "Sol/Drake 2/2 P1-der", "m1": 0, "m2": 1, "p1": 2.0, "p2": 2.0, "left": false},
	{"label": "Drake/Sol 2/2 P1-izq", "m1": 1, "m2": 0, "p1": 2.0, "p2": 2.0, "left": true},
	{"label": "Drake/Sol 2/2 P1-der", "m1": 1, "m2": 0, "p1": 2.0, "p2": 2.0, "left": false},
	{"label": "Sol/Sol 1/3 P1-izq", "m1": 0, "m2": 0, "p1": 1.0, "p2": 3.0, "left": true},
	{"label": "Sol/Sol 3/1 P1-izq", "m1": 0, "m2": 0, "p1": 3.0, "p2": 1.0, "left": true},
	{"label": "Sol/Sol 2/3 P1-izq", "m1": 0, "m2": 0, "p1": 2.0, "p2": 3.0, "left": true},
	{"label": "Sol/Sol 3/2 P1-izq", "m1": 0, "m2": 0, "p1": 3.0, "p2": 2.0, "left": true},
]

const FRAME_LIMIT := 2400

var main: Node
var scenario := 0
var frames := 0

func _load_scenario() -> void:
	seed(1234)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var s: Dictionary = SCENARIOS[scenario]
	main.p1_select.selected = int(s["m1"])
	main.p2_select.selected = int(s["m2"])
	main.p1_left = bool(s["left"])
	main._apply_models()
	main._reset_battle()
	frames = 0

func _process(_delta: float) -> bool:
	if main == null:
		if scenario >= SCENARIOS.size():
			print("CROSS MATRIX DONE")
			quit(0)
			return false
		_load_scenario()
		return false
	frames += 1
	var s: Dictionary = SCENARIOS[scenario]
	if frames == 30:
		main.state = main.State.BATTLE
		main.p1.launch(main._launch_dir(1), float(s["p1"]))
		main.p2.launch(main._launch_dir(2), float(s["p2"]))
	if main.state == main.State.RESULT or frames >= FRAME_LIMIT:
		var done: bool = main.state == main.State.RESULT
		print("%-22s %-5s frame=%4d t=%5.1fs score=%d/%d p1_fin=%-7s p2_fin=%-7s" % [
			s["label"], "DONE" if done else "TIME", frames, frames / 60.0,
			main.p1_score, main.p2_score, main.p1.finish_type, main.p2.finish_type
		])
		main.queue_free()
		main = null
		scenario += 1
	return false
