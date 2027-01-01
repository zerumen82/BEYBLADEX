extends SceneTree

## Regression test: every power matchup must resolve in a reasonable time.
## A simultaneous burst is a legal draw (0/0) but must not stall the battle.

const SCENARIOS := [
	[2.0, 1.0],
	[3.0, 2.0],
	[4.0, 3.0],
	[4.0, 1.0],
	[4.0, 2.0],
]

const FRAME_LIMIT := 2400

var main: Node
var scenario := 0
var frames := 0
var failed := false

func _start_scenario() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	frames = 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		if scenario >= SCENARIOS.size():
			var status := "FAIL" if failed else "PASS"
			print("BATTLE MATRIX: %s (%d matchups)" % [status, SCENARIOS.size()])
			quit(1 if failed else 0)
			return false
		_start_scenario()
		return false
	frames += 1
	if frames == 30:
		main.state = 4
		main.p1.launch(Vector3.BACK, SCENARIOS[scenario][0])
		main.p2.launch(Vector3.FORWARD, SCENARIOS[scenario][1])
	if main.state == 5:
		print("POWER %.1f/%.1f -> finish frame=%d score=%d/%d p1=%s p2=%s" % [
			SCENARIOS[scenario][0], SCENARIOS[scenario][1], frames,
			main.p1_score, main.p2_score, main.p1.finish_type, main.p2.finish_type
		])
		main.queue_free()
		main = null
		scenario += 1
		return false
	if frames >= FRAME_LIMIT:
		print("POWER %.1f/%.1f -> TIMEOUT frame=%d score=%d/%d p1(fin=%s spin=%.0f) p2(fin=%s spin=%.0f)" % [
			SCENARIOS[scenario][0], SCENARIOS[scenario][1], frames,
			main.p1_score, main.p2_score, main.p1.finish_type, main.p1.get_spin_speed(),
			main.p2.finish_type, main.p2.get_spin_speed()
		])
		main.queue_free()
		main = null
		failed = true
		scenario += 1
		return false
	return false