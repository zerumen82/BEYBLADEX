extends SceneTree

## Real-contact test: the Jolt solver resolves blade-to-blade collisions.
## A head-on hit must register contact and fill both burst meters; a bey
## launched alone must never report contact.

var main: Node
var frame := 0
var phase := 0
var hit_ok := false
var miss_ok := false
var hit_frame := -1

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frame += 1
	if phase == 0:
		# Miss: only P1 is launched, straight across the empty stadium.
		if frame == 10:
			main.state = main.State.BATTLE
			main.p1.launch(Vector3.BACK, 2.0)
		if frame == 120:
			miss_ok = not main.p1.contacted and main.p1.burst_meter == 0.0
			main._reset_battle()
			phase = 1
	elif phase == 1:
		if frame == 140:
			main.state = main.State.BATTLE
			# Potencia 4.0: el reglamento de primer toque (R10b) convierte un
			# choque flojo (< 6.0 m/s de cierre) en "toque" sin daño; a 4.0 el
			# cruce frontal cierra a ~8.6 m/s y siempre golpea.
			main.p1.launch(Vector3.BACK, 4.0)
			main.p2.launch(Vector3.FORWARD, 4.0)
		if hit_frame < 0 and main.p1.contacted and main.p2.contacted:
			hit_frame = frame
		if frame == 220:
			hit_ok = hit_frame > 0 and main.p1.burst_meter > 0.0 and main.p2.burst_meter > 0.0
			var ok: bool = miss_ok and hit_ok
			print("CONTACT TEST: %s miss=%s hit=%s (frame=%d meters=%.1f/%.1f)" % [
				"PASS" if ok else "FAIL", miss_ok, hit_ok, hit_frame,
				main.p1.burst_meter, main.p2.burst_meter
			])
			quit(0 if ok else 1)
	return false
