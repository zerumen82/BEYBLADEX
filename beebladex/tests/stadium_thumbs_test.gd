extends SceneTree
## Regresión de las miniaturas de estadio (R24): cada pista del catálogo tiene
## su PNG generado desde la forma real, la lista desplegable muestra iconos y la
## vista previa junto al selector cambia al elegir o al pasar por la lista.

var main: Node
var f := 0
var step := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f < 3:
		return false
	match step:
		0:
			var total: int = main.StadiumDefs.THEMES.size()
			for i in total:
				var path := "res://ui/stadiums/st_%d.png" % i
				chk(ResourceLoader.exists(path), "T_FILE_%d" % i)
				var tex := load(path) as Texture2D
				chk(tex != null and tex.get_width() >= 128 and tex.get_height() >= 128, "T_SIZE_%d" % i)
			# La lista: un icono por estadio.
			var btn: OptionButton = main.stadium_select
			chk(btn != null and btn.item_count == total, "T_ITEM_COUNT")
			var icons := 0
			for i in btn.item_count:
				if btn.get_item_icon(i) != null:
					icons += 1
			chk(icons == total, "T_ICONS %d/%d" % [icons, total])
			# Vista previa junto al selector.
			chk(main.stadium_thumb != null and main.stadium_thumb.visible, "T_PREVIEW_VISIBLE")
			step = 1
			f = 0
		1:
			# Cambiar de estadio cambia la vista previa.
			main._on_stadium_selected(3)
			var t3: Texture2D = main.stadium_thumb.texture
			chk(t3 != null, "T_PREVIEW_3")
			main._on_stadium_selected(5)
			var t5: Texture2D = main.stadium_thumb.texture
			chk(t5 != null and t5 != t3, "T_PREVIEW_CHANGES")
			# Pasar por la lista (hover) enseña la del estadio señalado.
			main._preview_selector("stadium", 1)
			chk(main.stadium_thumb.texture != null and main.stadium_thumb.texture != t5, "T_HOVER_PREVIEW")
			# Y al cerrar la lista vuelve a la del estadio elegido.
			main._preview_selector("stadium", 5)
			chk(main.stadium_thumb.texture == t5, "T_HOVER_RESTORE")
			# La vista previa no se sale de pantalla.
			var rect: Rect2 = main.stadium_thumb.get_global_rect()
			var vp := root.get_visible_rect().size
			chk(rect.position.x >= 0.0 and rect.end.x <= vp.x and rect.position.y >= 0.0 and rect.end.y <= vp.y, "T_PREVIEW_INSIDE %s" % rect)
			print("STADIUM THUMBS TEST: %s" % ["PASS", "FAIL"][0 if ok else 1])
			quit(0 if ok else 1)
			return true
	return false
