extends SceneTree
## Diagnostico: mezcla de finales en 1P vs CPU con el catalogo actual (24 blades,
## 13 pistas). Una ronda por pareja; cuenta SPIN / OVER / XTREEME / BURST / OWN
## y el tiempo medio de ronda.

const CONFIGS := 39
const MAX_FRAMES := 3600

var main: Node
var idx := 0
var frames := 0
var wait := 0
var started := false
var tally := {}
var times := []
var round_frames := 0
var prev_p1 := 0
var prev_p2 := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(99)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
	if idx >= CONFIGS:
		_report()
		return true
	if not started:
		started = true
		_setup()
		return false
	frames += 1
	round_frames += 1
	if main.state == main.State.RESULT:
		_tally()
		started = false
		idx += 1
		return false
	if round_frames > MAX_FRAMES:
		tally["SIN_FINAL"] = int(tally.get("SIN_FINAL", 0)) + 1
		times.append(round_frames)
		started = false
		idx += 1
		return false
	if started and round_frames == 6:
		main._quick_launch()
	return false

func _setup() -> void:
	round_frames = 0
	var p1i := (idx * 7) % 24
	var p2i := (idx * 11 + 3) % 24
	var st := idx % 13
	main.p1_select.selected = p1i
	main._on_p1_select_item_selected(p1i)
	main.p2_select.selected = p2i
	main._on_p2_select_item_selected(p2i)
	main.stadium_select.selected = st
	main._on_stadium_selected(st)
	main._start_match()

func _tally() -> void:
	prev_p1 = main.p1_score
	prev_p2 = main.p2_score
	var f1 := str(main.p1.finish_type)
	var f2 := str(main.p2.finish_type)
	var fin := f1 if f1 != "NONE" else f2
	if f1 != "NONE" and f2 != "NONE":
		fin = f1
	times.append(round_frames)
	tally[fin] = int(tally.get(fin, 0)) + 1
	print("  ronda %2d  %-24s vs %-24s  pista %2d  %-8s %d/%d  %4d f" % [
		idx, str(main.models[main.p1_select.selected]["name"]).substr(0, 24),
		str(main.models[main.p2_select.selected]["name"]).substr(0, 24),
		main.stadium_select.selected, fin, prev_p1, prev_p2, round_frames])

func _report() -> void:
	print("FINISH MIX:")
	var total := 0
	for k in tally:
		total += int(tally[k])
	for k in tally:
		print("  %-10s %3d  %5.1f%%" % [k, int(tally[k]), 100.0 * float(tally[k]) / float(maxi(total, 1))])
	var s := 0.0
	for t in times:
		s += float(t)
	print("  media %.1f s  (%d rondas)" % [s / float(maxi(times.size(), 1)) / 60.0, total])
	quit(0)
