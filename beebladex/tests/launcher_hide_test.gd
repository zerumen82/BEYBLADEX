extends SceneTree

## Checks that a launcher hides when its blades fall (burst) and comes back
## when the battle resets, and that the menu/ready screen vs combat HUD switch
## correctly. Runs headless against the real main scene.

var main: Node
var elapsed := 0.0
var phase := 0
var ok := true

func _node(path: String) -> Node:
	return main.get_node(path)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	elapsed += _delta
	match phase:
		0:
			if elapsed >= 0.5:
				ok = ok and main.state == main.State.SELECT
				ok = ok and _node("UI/Panel").visible and not _node("UI/HUD").visible
				main._start_match()
				main._reset_battle()
				phase = 1
		1:
			if elapsed >= 0.7:
				main.p1._burst()
				ok = ok and not main.p1_launcher.visible and main.p2_launcher.visible
				ok = ok and _node("UI/HUD").visible and not _node("UI/Panel").visible and _node("UI/HUD/ChargeBar").visible
				ok = ok and _node("UI/HUD/LaunchFastButton").visible
				print("LAUNCHER HIDE TEST: %s (p1_visible=%s p2_visible=%s)" % [
					"PASS" if ok else "FAIL", main.p1_launcher.visible, main.p2_launcher.visible
				])
				phase = 2
		2:
			if elapsed >= 0.9:
				main._reset_battle()
				phase = 3
		3:
			if elapsed >= 1.1:
				ok = ok and main.p1_launcher.visible and main.p2_launcher.visible
				ok = ok and _node("UI/HUD").visible and not _node("UI/Panel").visible and _node("UI/HUD/ChargeBar").visible
				ok = ok and _node("UI/HUD/LaunchFastButton").visible
				main._launch_both()
				# The muzzle flash belongs to the launch itself and lives outside
				# the launcher root, so it must show while the launcher is gone.
				var ring: Node3D = main.p1_launcher_fx.get_node("MuzzleRing")
				ok = ok and ring.visible and not main.p1_launcher.visible
				phase = 4
		4:
			if elapsed >= 1.3:
				ok = ok and _node("UI/HUD").visible and not _node("UI/Panel").visible
				ok = ok and not _node("UI/HUD/LaunchFastButton").visible
				ok = ok and not main.p1_launcher.visible and not main.p2_launcher.visible
				print("SCREEN/LAUNCH TEST: %s (hud=%s panel=%s p1_launcher=%s p2_launcher=%s)" % [
					"PASS" if ok else "FAIL", _node("UI/HUD").visible, _node("UI/Panel").visible,
					main.p1_launcher.visible, main.p2_launcher.visible
				])
				quit(0 if ok else 1)
		99:
			quit(1)
	return false