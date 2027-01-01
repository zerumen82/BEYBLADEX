extends SceneTree

## Renders the real game scene and saves a PNG so the UI can be reviewed.

var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 30:
		var img := root.get_texture().get_image()
		if img == null:
			print("UI SHOT: FAIL no image")
			quit(1)
			return true
		img.save_png("res://ui_shot.png")
		print("UI SHOT: SAVED %dx%d" % [img.get_width(), img.get_height()])
		quit(0)
		return true
	return false
