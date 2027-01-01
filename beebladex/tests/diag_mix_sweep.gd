extends SceneTree
## Barrido de la mezcla de finales: mismo catalogo (24 blades x 13 pistas) con
## distintos valores de resistencia a BURST y de asentamiento en el carril.

const COMBOS := [
	[1.00, 0.65],
	[1.00, 0.85],
]
const ROUNDS := 30
const MAX_FRAMES := 3600

var main: Node
var batch := 0
var idx := 0
var frames := 0
var started := false
var tally := {}
var times := []
var round_frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(99)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
	if batch >= COMBOS.size():
		quit(0)
		return true
	if not started:
		started = true
		_setup()
		return false
	round_frames += 1
	if main.state == main.State.RESULT or round_frames > MAX_FRAMES:
		_tally()
		started = false
		idx += 1
		if idx >= ROUNDS:
			_report()
			batch += 1
			idx = 0
			tally = {}
			times = []
		return false
	if round_frames == 6:
		main._quick_launch()
	return false

func _setup() -> void:
	round_frames = 0
	var p1i := (idx * 7 + batch) % 24
	var p2i := (idx * 11 + 3) % 24
	main.p1_select.selected = p1i
	main._on_p1_select_item_selected(p1i)
	main.p2_select.selected = p2i
	main._on_p2_select_item_selected(p2i)
	main.stadium_select.selected = (idx + batch) % 13
	main._on_stadium_selected((idx + batch) % 13)
	main._start_match()
	var c: Array = COMBOS[batch]
	for bey in [main.p1, main.p2]:
		bey.set("burst_resistance", float(bey.get("burst_resistance")) * float(c[0]))
		bey.set("zone_settle_time", float(c[1]))

func _tally() -> void:
	var f1 := str(main.p1.finish_type)
	var f2 := str(main.p2.finish_type)
	var fin := f1 if f1 != "NONE" else f2
	if round_frames > MAX_FRAMES:
		fin = "SIN_FINAL"
	times.append(round_frames)
	tally[fin] = int(tally.get(fin, 0)) + 1

func _report() -> void:
	var c: Array = COMBOS[batch]
	var s := 0.0
	for t in times:
		s += float(t)
	print("burst x%.2f  settle %.2f  ->  %s   (%.1f s)" % [
		float(c[0]), float(c[1]), str(tally), s / float(maxi(times.size(), 1)) / 60.0])
