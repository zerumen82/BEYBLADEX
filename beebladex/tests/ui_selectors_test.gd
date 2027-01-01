extends SceneTree
## Regresión de UI de selección (R18/R19):
##  · al listar estadio/lanzador/blade sale el nombre del elemento en el status
##  · el selector de estadio queda sincronizado aunque venga de código
##  · el chip dorado "R · MENÚ" aparece en la arena y se oculta en el menú

var main: Node
var f := 0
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
	if f == 5:
		var sel_info: String = str(main._blade_line(main.models[0], "P1"))
		chk(str(sel_info).contains("Sol Eclipse"), "L1")
		chk(str(main.models[0]["name"]) != "", "L2")
		# Estado inicial: chip oculto en el menú.
		chk(main.menu_chip != null and main.menu_chip_label != null, "L3")
		chk(main.menu_chip.visible == false, "L4")
		# Nombre del elemento al listar (estadio / lanzador / blade).
		main._show_selector_info("stadium", 1)
		chk(str(main.status_label.text).contains("Clásico"), "L5")
		main._show_selector_info("launcher", 1)
		chk(str(main.status_label.text).contains("Turbo"), "L6")
		main._show_selector_info("p1", 2)
		chk(str(main.status_label.text).contains(str(main.models[2]["name"])), "L7")
		# Hover real dentro de la lista desplegable.
		main.stadium_select.get_popup().emit_signal("id_focused", 2)
		chk(str(main.status_label.text).contains("Óvalo"), "L8")
		main.launcher_select.get_popup().emit_signal("id_focused", 2)
		chk(str(main.status_label.text).contains("Precisión"), "L9")
		main.p1_select.get_popup().emit_signal("id_focused", 4)
		chk(str(main.status_label.text).contains(str(main.models[4]["name"])), "L10")
		# Selección de estadio por código sincroniza el OptionButton.
		main._on_stadium_selected(3)
		chk(main.stadium_select.selected == 3, "L11")
		chk(str(main.stadium_node.get_theme()["name"]).contains("Octágono"), "L12")
		# Elegir blade también inspecciona el nombre (OptionButton ya cambió selected).
		main.p1_select.selected = 1
		main._on_p1_select_item_selected(1)
		chk(str(main.status_label.text).contains(str(main.models[1]["name"])), "L13")
		# Thumbnail en la lista: cada blade y lanzador lleva su icono.
		var icons_ok := true
		for mi in main.models.size():
			if main.p1_select.get_item_icon(mi) == null:
				icons_ok = false
		for li in main.LAUNCHER_TYPES.size():
			if main.launcher_select.get_item_icon(li) == null:
				icons_ok = false
		chk(icons_ok, "L_ICONS")
		# Vista previa: al pasar por la lista cambia el thumbnail grande y al
		# cerrarla vuelve al de la blade seleccionada.
		main.p1_select.selected = 0
		main._apply_models()
		var shown_before: Texture2D = main.p1_thumb.texture
		main.p1_select.get_popup().emit_signal("id_focused", 3)
		chk(main.p1_thumb.texture != shown_before, "L_PREVIEW")
		chk(main.p1_thumb.texture == load(str(main.models[3]["thumb"])), "L_PREVIEW_ICON")
		chk(str(main.status_label.text).contains(str(main.models[3]["name"])), "L_PREVIEW_STATUS")
		main.p1_select.get_popup().emit_signal("popup_hide")
		chk(main.p1_thumb.texture == shown_before, "L_PREVIEW_RESTORE")
		main.launcher_select.selected = 0
		main._apply_launcher_thumb()
		var lthumb_before: Texture2D = main.launcher_thumb.texture
		main.launcher_select.get_popup().emit_signal("id_focused", 2)
		chk(main.launcher_thumb.texture != lthumb_before, "L_PREVIEW_LAUNCHER")
		main.launcher_select.get_popup().emit_signal("popup_hide")
		# El hint se almacena tal cual (el R destaca en el chip dorado).
		main._set_hint("C = cámara · R = menú.")
		chk(main.hint_label.text == "C = cámara · R = menú.", "L14")
		# LEGADO también muestra nombre.
		var legacy_idx := -1
		for i in main.models.size():
			if str(main.models[i]["type"]) == "LEGADO":
				legacy_idx = i
				break
		if legacy_idx >= 0:
			main._show_selector_info("p2", legacy_idx)
			chk(str(main.status_label.text).contains("LEGADO"), "L15")
	if f == 8:
		# A la arena: chip dorado visible con la tecla R.
		main._start_match()
		chk(main.state == main.State.READY_P1, "L16")
		chk(main.menu_chip.visible == true, "L17")
		chk(str(main.menu_chip_label.text).contains("MENÚ"), "L18")
		chk(main.get_node_or_null("UI/HUD/MenuChip") != null, "L19")
	if f == 10:
		# Resultado: el chip sigue indicando la vuelta al menú.
		main.state = main.State.RESULT
		main._update_status()
		chk(str(main.menu_chip_label.text).contains("MENÚ"), "L20")
		# De vuelta al menú: chip oculto otra vez.
		main._reset_match()
		chk(main.menu_chip.visible == false, "L21")
		print("UI SELECTORS TEST: %s (chip=%s status=%s)" % [
			"PASS" if ok else "FAIL", main.menu_chip.visible, main.status_label.text.substr(0, 40)
		])
		quit(0 if ok else 1)
		return true
	return false
