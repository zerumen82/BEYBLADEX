extends PanelContainer

const UiTheme = preload("res://ui/ui_theme.gd")
const BeybladeRules = preload("res://scripts/rules.gd")

var blade: Dictionary = {}
var accent: Color = Color(0.20, 0.85, 1.0, 1.0)
var title_label: Label
var image: TextureRect
var name_label: Label
var type_label: Label
var stat_bars: Array[ProgressBar] = []
var stat_values: Array[Label] = []
var chips_label: Label
var trick_label: Label
var detail_label: Label
var spin_arc: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()

func _build() -> void:
	theme = UiTheme.build()
	_style(accent)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	margin.add_child(vb)

	title_label = Label.new()
	title_label.add_theme_font_override("font", UiTheme.bold())
	title_label.add_theme_font_size_override("font_size", 15)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(title_label)

	var stage := CenterContainer.new()
	stage.custom_minimum_size = Vector2(240, 208)
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(stage)
	spin_arc = preload("res://ui/spin_arc.gd").new()
	spin_arc.color = accent
	spin_arc.custom_minimum_size = Vector2(228, 198)
	stage.add_child(spin_arc)
	image = TextureRect.new()
	image.custom_minimum_size = Vector2(180, 180)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(image)

	name_label = Label.new()
	name_label.add_theme_font_override("font", UiTheme.semibold())
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(name_label)

	type_label = Label.new()
	type_label.add_theme_font_override("font", UiTheme.bold())
	type_label.add_theme_font_size_override("font_size", 10)
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	type_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(type_label)

	_add_stat(vb, "ATQ", accent)
	_add_stat(vb, "DEF", accent)
	_add_stat(vb, "RES", accent)

	chips_label = Label.new()
	chips_label.add_theme_font_size_override("font_size", 10)
	chips_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chips_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chips_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(chips_label)

	trick_label = Label.new()
	trick_label.add_theme_font_size_override("font_size", 10)
	trick_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trick_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(trick_label)

	detail_label = Label.new()
	detail_label.add_theme_font_size_override("font_size", 10)
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(detail_label)

func _add_stat(vb: VBoxContainer, label_text: String, color: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(28, 0)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	row.add_child(lbl)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(150, 11)
	bar.show_percentage = false
	bar.max_value = 100.0
	bar.value = 0.0
	bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(color))
	row.add_child(bar)
	var val := Label.new()
	val.custom_minimum_size = Vector2(28, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val.add_theme_font_size_override("font_size", 11)
	row.add_child(val)
	vb.add_child(row)
	stat_bars.append(bar)
	stat_values.append(val)

func _style(color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.045, 0.06, 0.09, 0.96)
	sb.set_corner_radius_all(14)
	sb.set_border_width_all(2)
	sb.border_color = color
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)

func setup(p_blade: Dictionary, p_title: String, p_accent: Color) -> void:
	blade = p_blade
	accent = p_accent
	_style(accent)
	if spin_arc != null:
		spin_arc.color = accent
	if title_label != null:
		title_label.text = p_title
		title_label.add_theme_color_override("font_color", p_accent)
	if image != null:
		var path := str(p_blade.get("thumb", ""))
		var tex: Texture2D = null
		if path != "" and ResourceLoader.exists(path):
			tex = load(path) as Texture2D
		image.texture = tex
	if name_label != null:
		name_label.text = str(p_blade.get("name", "?")).to_upper()
	if type_label != null:
		var t := str(p_blade.get("type", ""))
		var beats: String = str(BeybladeRules.TYPE_BEATS.get(t, ""))
		type_label.text = "%s · FUERTE VS %s" % [t, beats] if beats != "" else t
		type_label.add_theme_color_override("font_color", UiTheme.type_color(t))
	if stat_bars.size() >= 3:
		stat_bars[0].value = clampf(float(p_blade.get("atk", 0.0)), 0.0, 100.0)
		stat_bars[1].value = clampf(float(p_blade.get("def", 0.0)), 0.0, 100.0)
		stat_bars[2].value = clampf(float(p_blade.get("sta", 0.0)), 0.0, 100.0)
		stat_values[0].text = str(int(round(float(p_blade.get("atk", 0.0)))))
		stat_values[1].text = str(int(round(float(p_blade.get("def", 0.0)))))
		stat_values[2].text = str(int(round(float(p_blade.get("sta", 0.0)))))
	if chips_label != null:
		chips_label.text = "Bit %s · %.1f g · Ratchet %d · Suerte %d · Giro %s" % [
			str(p_blade.get("bit", "-")),
			float(p_blade.get("mass_g", 0.0)),
			int(p_blade.get("ratchet", 0)),
			int(p_blade.get("luck", 0)),
			"+" if int(p_blade.get("spin", 1)) >= 0 else "-",
		]
	if trick_label != null:
		trick_label.text = "Truco: %s (%s)" % [
			str(p_blade.get("trick", "-")),
			str(p_blade.get("trick_kind", "-")),
		]
	if detail_label != null:
		detail_label.text = "+ %s\n- %s" % [str(p_blade.get("pro", "")), str(p_blade.get("con", ""))]
