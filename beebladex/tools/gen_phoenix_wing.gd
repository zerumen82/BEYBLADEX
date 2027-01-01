extends SceneTree
## R36: hornea el modelo de Phoenix Wing 9-60GF a res://assets/models/phoenix_wing.scn
## Uso: godot --headless --path beebladex --script res://tools/gen_phoenix_wing.gd

const Builder = preload("res://tools/blade_builder.gd")
const OUT := "res://assets/models/phoenix_wing.scn"

func _initialize() -> void:
	var model := Builder.build("phoenix_wing")
	if model == null:
		print("GEN PHOENIX: FAIL (builder nulo)")
		quit(1)
		return
	_own(model)
	var ps := PackedScene.new()
	var err := ps.pack(model)
	if err != OK:
		print("GEN PHOENIX: FAIL pack ", err)
		quit(1)
		return
	err = ResourceSaver.save(ps, OUT)
	print("GEN PHOENIX: %s -> %s (%d piezas)" % ["OK" if err == OK else "FAIL", OUT, model.get_child_count()])
	model.free()
	quit(0 if err == OK else 1)

func _own(n: Node) -> void:
	for c in n.get_children():
		c.owner = n.get_parent() if false else n
		if c.owner == null:
			c.owner = n
		_own(c)
