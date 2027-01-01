extends Control
class_name BattleMeter
## Una barra de giro por jugador; el riesgo de burst se muestra en texto.

var spin: Array[float] = [1.0, 1.0]
var burst: Array[float] = [0.0, 0.0]
var cooldown: Array[float] = [0.0, 0.0]
var active: Array[bool] = [false, false]

func set_values(player: int, spin_ratio: float, burst_ratio: float, recharge: float, is_active: bool) -> void:
    var i := clampi(player - 1, 0, 1)
    spin[i] = clampf(spin_ratio, 0.0, 1.0)
    burst[i] = clampf(burst_ratio, 0.0, 1.0)
    cooldown[i] = maxf(recharge, 0.0)
    active[i] = is_active
    queue_redraw()

func _draw() -> void:
    var w := size.x
    var h := size.y
    var font := ThemeDB.fallback_font
    var blue := Color(0.20, 0.85, 1.0)
    var orange := Color(1.0, 0.55, 0.15)
    var dark := Color(0.025, 0.04, 0.07, 0.96)
    var track := Color(0.12, 0.15, 0.20)
    var side_width := clampf((w - 524.0) * 0.5 - 16.0, 0.0, 230.0)
    for i in 2:
        var x := w * 0.5 - 270.0 - side_width if i == 0 else w * 0.5 + 270.0
        var col := blue if i == 0 else orange
        var align := HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
        draw_rect(Rect2(x, 0, side_width, h), dark)
        var label := "P%d · GIRO %d%%" % [i + 1, roundi(spin[i] * 100)]
        if low_spin_warning(i + 1):
            label += " · BAJO"
        draw_string(font, Vector2(x, 14), label, align, side_width, 14, col)
        draw_rect(Rect2(x, 19, side_width, 7), track)
        var filled := side_width * spin[i]
        draw_rect(Rect2(x if i == 0 else x + side_width - filled, 19, filled, 7), col)
        var risk := "PELIGRO" if burst_warning(i + 1) else "Burst"
        draw_string(font, Vector2(x, 42), "%s %d%% · Acción %s" % [risk, roundi(burst[i] * 100), _ready_text(i)], align, side_width, 13, Color.WHITE)

func _ready_text(player: int) -> String:
    return "LISTA" if cooldown[player] <= 0.0 else "%.1fs" % cooldown[player]

func low_spin_warning(player: int) -> bool:
    var i := clampi(player - 1, 0, 1)
    return active[i] and spin[i] <= GameConfig.LOW_SPIN_WARNING

func burst_warning(player: int) -> bool:
    var i := clampi(player - 1, 0, 1)
    return active[i] and burst[i] >= GameConfig.BURST_WARNING
