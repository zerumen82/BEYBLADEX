extends SceneTree
## Regresión del splash de arranque (R18):
##  · se salta al pulsar (skip) y emite `finished`
##  · se quita solo al llegar a `duration` sin input

var ok := true
var splash: Control = null
var finished_count := 0
var f := 0
var phase := 0
var timeout := 0

func _process(_delta: float) -> bool:
	timeout += 1
	if timeout > 400:
		ok = false
		_finish()
		return true
	if splash == null:
		# El splash anterior se liberó solo: pasamos a la siguiente fase.
		if phase == 0 and started:
			ok = ok and finished_count == 1
			phase = 1
		elif phase == 1 and started:
			ok = ok and finished_count == 2
			_finish()
			return true
		f = 0
		splash = load("res://ui/splash_screen.gd").new()
		splash.duration = 5.0 if phase == 0 else 0.25
		splash.finished.connect(func(): finished_count += 1)
		root.add_child(splash)
		started = true
		return false
	f += 1
	if phase == 0:
		if f == 3:
			ok = ok and splash.visible and splash.elapsed > 0.0 and finished_count == 0
		if f == 8:
			splash.skip()
	return false

var started := false

func _finish() -> void:
	print("SPLASH TEST: %s (finished=%d)" % ["PASS" if ok else "FAIL", finished_count])
	quit(0 if ok else 1)
