class_name UiTheme
## Builds the game UI theme at runtime: Rajdhani typography, dark panels,
## cyan accents and consistent sizing. No need to edit resources by hand.

const FONT_REGULAR := preload("res://ui/fonts/Rajdhani-Regular.ttf")
const FONT_SEMIBOLD := preload("res://ui/fonts/Rajdhani-SemiBold.ttf")
const FONT_BOLD := preload("res://ui/fonts/Rajdhani-Bold.ttf")

const BG := Color(0.045, 0.055, 0.08, 0.94)
const BG_ROW := Color(0.10, 0.12, 0.16, 0.9)
const ACCENT := Color(0.20, 0.85, 1.0, 1.0)
const ACCENT_DIM := Color(0.15, 0.45, 0.60, 1.0)
const TEXT := Color(0.92, 0.95, 1.0, 1.0)
const TEXT_MUTED := Color(0.62, 0.68, 0.78, 1.0)
const WARN := Color(1.0, 0.55, 0.15, 1.0)

# Colours by Beyblade X type.
const TYPE_COLORS := {
	"ATAQUE": Color(1.0, 0.62, 0.22, 1.0),
	"DEFENSA": Color(0.30, 0.62, 1.0, 1.0),
	"RESISTENCIA": Color(0.35, 0.85, 0.45, 1.0),
	"EQUILIBRIO": Color(1.0, 0.80, 0.20, 1.0),
}

static func type_color(type_name: String) -> Color:
	return TYPE_COLORS.get(type_name, TEXT_MUTED)

static func regular() -> Font:
	return FONT_REGULAR

static func semibold() -> Font:
	return FONT_SEMIBOLD

static func bold() -> Font:
	return FONT_BOLD

static func _panel_style(color: Color, radius: int, border: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(1)
	sb.border_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.55)
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	if border > 0:
		sb.set_border_width_all(border)
	return sb

static func _button_style(color: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(8)
	sb.set_border_width_all(1)
	sb.border_color = border
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb

static func build() -> Theme:
	var t := Theme.new()
	t.default_font = FONT_REGULAR
	t.default_font_size = 20

	# Labels
	t.set_color("font_color", "Label", TEXT)
	t.set_font_size("font_size", "Label", 20)

	# Panels and popups
	t.set_stylebox("panel", "PanelContainer", _panel_style(BG, 12, 1))
	t.set_color("font_color", "OptionButton", TEXT)
	t.set_font_size("font_size", "OptionButton", 19)
	t.set_font_size("font_size", "PopupMenu", 19)
	t.set_color("font_color", "PopupMenu", TEXT)

	# Settings panel and buttons
	t.set_stylebox("normal", "Button", _button_style(Color(0.12, 0.15, 0.20, 0.95), Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.35)))
	t.set_stylebox("hover", "Button", _button_style(Color(0.16, 0.22, 0.30, 1.0), ACCENT))
	t.set_stylebox("pressed", "Button", _button_style(Color(0.10, 0.30, 0.40, 1.0), ACCENT))
	t.set_stylebox("focus", "Button", _button_style(Color(0.16, 0.22, 0.30, 0.4), ACCENT))
	t.set_stylebox("disabled", "Button", _button_style(Color(0.10, 0.11, 0.13, 0.8), Color(1, 1, 1, 0.1)))
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color(1, 1, 1, 1))
	t.set_color("font_pressed_color", "Button", Color(1, 1, 1, 1))
	t.set_font("font", "Button", FONT_SEMIBOLD)
	t.set_font_size("font_size", "Button", 21)

	# OptionButton base
	t.set_stylebox("normal", "OptionButton", _button_style(Color(0.12, 0.15, 0.20, 0.95), Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.35)))
	t.set_stylebox("hover", "OptionButton", _button_style(Color(0.16, 0.22, 0.30, 1.0), ACCENT))
	t.set_stylebox("pressed", "OptionButton", _button_style(Color(0.10, 0.30, 0.40, 1.0), ACCENT))
	t.set_stylebox("focus", "OptionButton", _button_style(Color(0.16, 0.22, 0.30, 0.4), ACCENT))
	t.set_color("font_color", "OptionButton", TEXT)
	t.set_font("font", "OptionButton", FONT_SEMIBOLD)

	# Progress bars
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.02, 0.03, 0.05, 0.9)
	bar_bg.set_corner_radius_all(6)
	bar_bg.set_border_width_all(1)
	bar_bg.border_color = Color(1, 1, 1, 0.12)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = ACCENT
	bar_fill.set_corner_radius_all(6)
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", bar_fill)
	t.set_font("font", "ProgressBar", FONT_SEMIBOLD)
	t.set_font_size("font_size", "ProgressBar", 15)
	t.set_color("font_color", "ProgressBar", TEXT)

	return t

static func bar_fill(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(6)
	return sb
