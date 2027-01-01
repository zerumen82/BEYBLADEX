extends SceneTree
## Regresión del preview grande de blades en el menú: texturas reales, valores
## y nombre al cambiar de blade, hover/preview y vuelta al elegido, y que las
## dos tarjetas quepan en la pantalla sin tapar el panel ni solaparse.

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
	if f == 2:
		chk(main.previews_root != null, "P_ROOT")
		chk(main.previews_root != null and main.previews_root.visible, "P_VISIBLE_MENU")
		chk(main.p1_preview != null and main.p2_preview != null, "P_CARDS")
		if main.p1_preview == null or main.p2_preview == null:
			quit(1 if not ok else 0)
			return true
		chk(main.p1_preview.image.texture != null, "P_P1_TEX")
		chk(main.p2_preview.image.texture != null, "P_P2_TEX")
		chk(main.p1_preview.blade == main.models[0], "P_P1_BLADE")
		chk(abs(main.p1_preview.stat_bars[0].value - float(main.models[0]["atk"])) < 0.01, "P_P1_ATK")
		chk(abs(main.p1_preview.stat_bars[1].value - float(main.models[0]["def"])) < 0.01, "P_P1_DEF")
		chk(abs(main.p1_preview.stat_bars[2].value - float(main.models[0]["sta"])) < 0.01, "P_P1_STA")
		chk(str(main.p1_preview.name_label.text).contains(str(main.models[0]["name"]).to_upper()), "P_P1_NAME")
		chk(main.p1_preview.spin_arc != null and main.p1_preview.spin_arc.color == main.p1_preview.accent, "P_P1_SPIN")
		var vp := Rect2(0, 0, 1280, 720)
		var r1: Rect2 = main.p1_preview.get_global_rect()
		var r2: Rect2 = main.p2_preview.get_global_rect()
		chk(vp.has_point(r1.position) and vp.has_point(r1.end), "P_LAYOUT_P1")
		chk(not main.p2_preview.visible, "P_RANDOM_HIDES_RIVAL")

		var panel: Rect2 = main.get_node("UI/Panel").get_global_rect()
		chk(not r1.intersects(panel) and not r2.intersects(panel), "P_NO_PANEL")
		main.p1_select.selected = 3
		main._apply_models()
		chk(main.p1_preview.blade == main.models[3], "P_P1_UPDATE")
		chk(str(main.p1_preview.name_label.text).contains(str(main.models[3]["name"]).to_upper()), "P_P1_NAME_UPDATE")
		chk(abs(main.p1_preview.stat_bars[1].value - float(main.models[3]["def"])) < 0.01, "P_P1_DEF_UPDATE")
		main._preview_selector("p1", 12)
		chk(main.p1_preview.blade == main.models[12], "P_HOVER")
		chk(str(main.p1_preview.title_label.text).contains("PREVISUALIZAR"), "P_HOVER_TITLE")
		main._preview_selector("p1", main.p1_select.selected)
		chk(main.p1_preview.blade == main.models[3], "P_REVERT")
		main.mode_select.selected = 1
		main._on_mode_select_item_selected(1)
		chk(main.p2_preview.blade == main.models[main.p2_select.selected], "P_P2_UPDATE")
		main.p2_select.selected = 8
		main._on_p2_select_item_selected(8)
		chk(main.p2_preview.blade == main.models[8], "P_P2_SELECT")
		chk(str(main.p2_preview.name_label.text).contains(str(main.models[8]["name"]).to_upper()), "P_P2_NAME_UPDATE")
		main.state = main.State.READY_P1
		main._update_ui_screen()
		chk(not main.previews_root.visible, "P_HIDE_READY")
		main.state = main.State.SELECT
		main._update_ui_screen()
		chk(main.previews_root.visible, "P_SHOW_MENU")
		chk(main.p1_preview.blade != main.p2_preview.blade or main.p1_select.selected == main.p2_select.selected, "P_P1_P2")
	if f == 4:
		var r2 := (main.p2_preview as Control).get_global_rect()
		chk(main.p2_preview.visible and root.get_visible_rect().encloses(r2), "P_LAYOUT_P2")
		chk(not main.p1_preview.get_global_rect().intersects(r2), "P_NO_OVERLAP")
		print("MENU PREVIEW TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
