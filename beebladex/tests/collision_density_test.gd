extends SceneTree

## Regression test: a 3.0/2.0 battle must produce real blade-to-blade
## contacts resolved by the physics solver, not just proximity passes.
## Counts real contact events (bey.contacts). A single clean hit can already
## ring the opponent out, so one real contact is enough.

var main: Node
var frame := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frame += 1
	if frame == 30:
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 2.0)
	if main.state == main.State.RESULT or frame >= 2400:
		var touches: int = main.p1.contacts
		var ok: bool = main.state == main.State.RESULT and touches >= 1
		print("COLLISION DENSITY TEST: %s contacts=%d state=%d score=%d/%d fin=%s/%s frames=%d" % [
			"PASS" if ok else "FAIL", touches, main.state,
			main.p1_score, main.p2_score, main.p1.finish_type, main.p2.finish_type, frame
		])
		quit(0 if ok else 1)
		return false
	return false
