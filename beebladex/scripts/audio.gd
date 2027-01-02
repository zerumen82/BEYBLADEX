extends RefCounted
## Efectos procedurales y melodías 8-bit de resultado.
## Los efectos se generan y cachean en PCM mono a 22.050 Hz; las melodías
## (victoria, derrota y fanfarria) son WAV chiptune importados del proyecto
## y regenerables con tools/gen_chiptune.py.

const RATE := 22050

static var _cache: Dictionary = {}

## Efectos disponibles (los tests recorren esta lista).
static func cue_names() -> PackedStringArray:
	return PackedStringArray([
		"countdown", "go", "launch", "hit_light", "hit_heavy", "x_dash",
		"boost", "burst", "out", "trick", 		"spin_loop", "ui_tick", "result",
		"victory", "defeat", "fanfare",
	])


## Stream del efecto pedido; null si el nombre no existe.
static func get_stream(cue: String) -> AudioStreamWAV:
	if _cache.has(cue):
		return _cache[cue]
	var out: AudioStreamWAV = _build(cue)
	if out != null:
		_cache[cue] = out
	return out

static func clear_cache() -> void:
	_cache.clear()

## True si el efecto es un bucle (el giro de fondo).
static func is_loop(cue: String) -> bool:
	return cue == "spin_loop"

static func _build(cue: String) -> AudioStreamWAV:
	match cue:
		"countdown":
			return _synth_beep(880.0, 0.16, 0.45)
		"go":
			return _synth_go()
		"launch":
			return _synth_launch()
		"hit_light":
			return _synth_hit(0.18, 2750.0, 0.6)
		"hit_heavy":
			return _synth_hit(0.46, 1320.0, 1.0)
		"wall_hit":
			# R44: plastico del muro — golpe hueco y sordo, distinto del metal.
			return _synth_wall_hit()
		"x_dash":
			return _synth_x_dash()
		"boost":
			return _synth_boost()
		"burst":
			return _synth_burst()
		"out":
			return _synth_out()
		"trick":
			return _synth_trick()
		"spin_loop":
			return _synth_spin_loop()
		"ui_tick":
			return _synth_beep(1550.0, 0.045, 0.28)
		"result":
			return _synth_result()
		"victory":
			return load("res://audio/victory.wav") as AudioStreamWAV
		"defeat":
			return load("res://audio/defeat.wav") as AudioStreamWAV
		"fanfare":
			# R27: fanfarria 8-bit de partida ganada.
			return load("res://audio/fanfare.wav") as AudioStreamWAV
	return null

# --- utilidades de síntesis ------------------------------------------------

static func _buf(dur: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(maxf(dur, 0.01) * RATE))
	b.fill(0.0)
	return b

static func _wav(b: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	if not loop:
		_fade_edges(b, 48)
	var bytes := PackedByteArray()
	bytes.resize(b.size() * 2)
	for i in b.size():
		var s := clampi(int(round(clampf(b[i], -1.0, 1.0) * 32000.0)), -32768, 32767)
		bytes.encode_s16(i * 2, s)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = b.size()
	return w

static func _fade_edges(b: PackedFloat32Array, n: int) -> void:
	var total := b.size()
	if total == 0:
		return
	var k := mini(n, total / 2)
	for i in k:
		var g := float(i) / float(k)
		b[i] *= g
		b[total - 1 - i] *= g

## Añade un tono con envolvente de caída. kind: 0 seno, 1 metálico (3
## armónicos), 2 sierra suave, 3 cuadrada (pitido). Si f_end > 0 barre de
## freq a f_end.
static func _add_tone(b: PackedFloat32Array, t0: float, dur: float, freq: float, amp: float, decay: float = 4.0, kind: int = 0, f_end: float = -1.0) -> void:
	var i0 := int(t0 * RATE)
	var n := int(dur * RATE)
	if n <= 0:
		return
	var f_to := freq if f_end <= 0.0 else f_end
	var ph := 0.0
	for i in n:
		var idx := i0 + i
		if idx < 0:
			continue
		if idx >= b.size():
			break
		var u := float(i) / float(n)
		var f := lerpf(freq, f_to, u)
		ph += TAU * f / float(RATE)
		var s := 0.0
		match kind:
			1:
				s = sin(ph) + 0.35 * sin(2.0 * ph) + 0.18 * sin(3.0 * ph)
			2:
				for h in range(1, 6):
					s += sin(ph * float(h)) / float(h)
				s *= 0.55
			3:
				s = 1.0 if sin(ph) >= 0.0 else -1.0
			_:
				s = sin(ph)
		var env := pow(clampf(1.0 - u, 0.0, 1.0), decay) * minf(1.0, float(i) / 24.0)
		b[idx] += s * amp * env

## Añade ruido pasado por un pasa-bajos de un polo cuyo corte barre de cut0 a
## cut1. Es el cuerpo de golpes, lanzamientos y explosiones.
static func _add_noise(b: PackedFloat32Array, t0: float, dur: float, amp: float, cut0: float, cut1: float, decay: float, rng: RandomNumberGenerator) -> void:
	var i0 := int(t0 * RATE)
	var n := int(dur * RATE)
	var y := 0.0
	for i in n:
		var idx := i0 + i
		if idx < 0:
			continue
		if idx >= b.size():
			break
		var u := float(i) / float(n)
		var cut := lerpf(cut0, cut1, u)
		var a := clampf(cut / (cut + float(RATE) * 0.5), 0.0, 0.99)
		y += a * (rng.randf_range(-1.0, 1.0) - y)
		var env := pow(clampf(1.0 - u, 0.0, 1.0), decay)
		b[idx] += y * amp * env

# --- efectos ---------------------------------------------------------------

static func _synth_beep(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var b := _buf(dur)
	_add_tone(b, 0.0, dur, freq, amp, 2.5, 3)
	_add_tone(b, 0.0, dur, freq * 0.5, amp * 0.25, 2.0, 0)
	return _wav(b)

static func _synth_go() -> AudioStreamWAV:
	var b := _buf(0.34)
	_add_tone(b, 0.0, 0.34, 1320.0, 0.42, 2.0, 3)
	_add_tone(b, 0.0, 0.34, 1760.0, 0.24, 2.4, 0)
	_add_tone(b, 0.0, 0.34, 660.0, 0.22, 1.6, 0)
	return _wav(b)

## Lanzamiento: soplido de aire + trinquete del lanzador (clics).
static func _synth_launch() -> AudioStreamWAV:
	var b := _buf(0.55)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	_add_noise(b, 0.0, 0.52, 0.85, 320.0, 3800.0, 1.3, rng)
	_add_tone(b, 0.0, 0.46, 190.0, 0.32, 1.8, 2, 560.0)
	for i in 8:
		_add_tone(b, 0.015 + float(i) * 0.032, 0.02, 2700.0 + float(i) * 90.0, 0.22, 2.0, 0)
	# Chasquido del mecanismo al soltar.
	_add_noise(b, 0.30, 0.10, 0.55, 5200.0, 1400.0, 2.4, rng)
	return _wav(b)

## Impacto metálico (R21b): clic seco de ataque, parciales inarmónicos de
## placa de metal (proporciones 1 / 1,58 / 2,24 / 2,93 / 3,71 / 5,13) y, en
## los golpes fuertes, cuerpo grave con cola larga y chispas agudas.
## R44: rebote contra el muro de plastico: hueco, sordo y corto.
static func _synth_wall_hit() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90417
	var b := _buf(0.30)
	# cuerpo hueco (seno grave que cae) + golpe de plastico + roce breve
	_add_tone(b, 0.0, 0.22, 168.0, 0.62, 3.2, 0, 104.0)
	_add_tone(b, 0.0, 0.10, 320.0, 0.22, 6.0, 2, 180.0)
	_add_noise(b, 0.0, 0.045, 0.50, 1800.0, 620.0, 3.4, rng)
	_add_noise(b, 0.055, 0.16, 0.16, 900.0, 380.0, 2.0, rng)
	return _wav(b)

static func _synth_hit(dur: float, base_freq: float, weight: float) -> AudioStreamWAV:
	var b := _buf(dur)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7717
	# Clic de ataque metal-metal (ruido muy agudo y muy corto).
	_add_noise(b, 0.0, 0.013, 0.62 * weight, 7000.0, 11000.0, 2.2, rng)
	# Parciales inarmónicos: dan el timbre de peonza metálica, no de tambor.
	var ratios := [1.0, 1.58, 2.24, 2.93, 3.71, 5.13]
	var amps := [0.36, 0.27, 0.20, 0.15, 0.10, 0.07]
	var decs := [2.6, 3.2, 3.8, 4.6, 5.4, 6.2]
	for i in ratios.size():
		var f: float = base_freq * float(ratios[i])
		if f > 9200.0:
			continue
		_add_tone(b, float(i) * 0.0014, dur, f, float(amps[i]) * weight, float(decs[i]), 0)
		_add_tone(b, float(i) * 0.0014, minf(dur, 0.05), f * 0.5, float(amps[i]) * 0.28 * weight, 6.0, 1)
	if weight >= 0.9:
		# Golpe grave del choque fuerte, aire desplazado y cola que "canta".
		_add_tone(b, 0.0, dur, 152.0, 0.55, 2.6, 0, 64.0)
		_add_noise(b, 0.0, 0.09, 0.34, 2800.0, 700.0, 2.6, rng)
		_add_tone(b, 0.006, dur * 0.92, base_freq * 0.70, 0.15, 2.0, 1, base_freq * 0.64)
		for i in 4:
			var fs := rng.randf_range(3300.0, 7800.0)
			_add_tone(b, 0.004 + float(i) * 0.003, dur * 0.55, fs, 0.055, 6.5, 0)
	return _wav(b)

## X-Dash (R21b): sin cremallera. Latigazo metálico: enganche grave al entrar
## en el carril, soplido que sube mientras acelera y un filo que barre agudo.
static func _synth_x_dash() -> AudioStreamWAV:
	var b := _buf(0.36)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091
	_add_tone(b, 0.0, 0.11, 230.0, 0.50, 2.0, 0, 90.0)
	_add_noise(b, 0.0, 0.06, 0.42, 2800.0, 700.0, 3.0, rng)
	_add_noise(b, 0.010, 0.33, 0.55, 650.0, 5600.0, 1.5, rng)
	_add_tone(b, 0.020, 0.30, 520.0, 0.34, 2.4, 1, 2100.0)
	_add_tone(b, 0.030, 0.24, 1650.0, 0.14, 3.0, 0, 4300.0)
	_add_tone(b, 0.050, 0.20, 3300.0, 0.10, 3.4, 0)
	return _wav(b)

## X-Impulso manual (R21b): tirón corto, más grave y con cuerpo.
static func _synth_boost() -> AudioStreamWAV:
	var b := _buf(0.28)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	_add_tone(b, 0.0, 0.14, 260.0, 0.55, 2.0, 0, 82.0)
	_add_noise(b, 0.0, 0.26, 0.50, 700.0, 4200.0, 1.8, rng)
	_add_tone(b, 0.010, 0.22, 700.0, 0.30, 2.6, 1, 2350.0)
	_add_tone(b, 0.020, 0.16, 2400.0, 0.12, 3.2, 0, 3600.0)
	return _wav(b)

static func _synth_burst() -> AudioStreamWAV:
	var b := _buf(0.85)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	_add_noise(b, 0.0, 0.82, 1.0, 7000.0, 280.0, 1.9, rng)
	_add_tone(b, 0.0, 0.80, 440.0, 0.62, 2.4, 0, 58.0)
	_add_tone(b, 0.0, 0.40, 1750.0, 0.24, 4.0, 1, 620.0)
	# Chispas metálicas dispersas.
	for i in 5:
		_add_tone(b, 0.10 + float(i) * 0.09, 0.09, 2600.0 + float(i) * 420.0, 0.14, 4.0, 1)
	return _wav(b)

static func _synth_out() -> AudioStreamWAV:
	var b := _buf(0.58)
	_add_tone(b, 0.0, 0.54, 560.0, 0.42, 1.5, 0, 120.0)
	_add_tone(b, 0.0, 0.54, 280.0, 0.28, 1.6, 0, 60.0)
	_add_tone(b, 0.34, 0.22, 96.0, 0.50, 3.0, 0, 52.0)
	return _wav(b)

static func _synth_trick() -> AudioStreamWAV:
	var b := _buf(0.34)
	var notes := [1046.5, 1318.5, 1568.0]
	for i in notes.size():
		_add_tone(b, float(i) * 0.07, 0.11, float(notes[i]), 0.34, 2.4, 0)
	return _wav(b)

## Bucle corto del giro: soplo filtrado + zumbido; la frecuencia base está
## entera en 0,40 s para que el bucle no chasquee.
static func _synth_spin_loop() -> AudioStreamWAV:
	var dur := 0.40
	var b := _buf(dur)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var n := b.size()
	var y := 0.0
	for i in n:
		var u := float(i) / float(n)
		var cut := 900.0 + 260.0 * sin(TAU * u * 2.0)
		var a := clampf(cut / (cut + float(RATE) * 0.5), 0.0, 0.99)
		y += a * (rng.randf_range(-1.0, 1.0) - y)
		var flutter := 0.75 + 0.25 * sin(TAU * u * 14.0)
		var t := float(i) / float(RATE)
		b[i] = (y * 0.32 + 0.20 * sin(TAU * 190.0 * t) + 0.09 * sin(TAU * 380.0 * t)) * flutter
	return _wav(b, true)

static func _synth_result() -> AudioStreamWAV:
	var b := _buf(0.62)
	_add_tone(b, 0.0, 0.60, 523.25, 0.28, 2.4, 1)
	_add_tone(b, 0.0, 0.60, 659.25, 0.24, 2.4, 1)
	_add_tone(b, 0.0, 0.60, 783.99, 0.22, 2.6, 1)
	_add_tone(b, 0.0, 0.24, 130.8, 0.35, 2.0, 0)
	return _wav(b)

## Melodía de victoria (2,0 s): arpegio ascendente Do-Mi-Sol-Do, respuesta y
## acorde final. Tono sine con un segundo armónico suave para que no sea un
## pitido aislado; sin percusión para no competir con los SFX de combate.
static func _synth_victory() -> AudioStreamWAV:
	var b := _buf(2.0)
	var notes := [
		{"f": 523.25, "t": 0.00, "d": 0.20, "a": 0.26},
		{"f": 659.25, "t": 0.14, "d": 0.20, "a": 0.26},
		{"f": 783.99, "t": 0.28, "d": 0.22, "a": 0.28},
		{"f": 1046.50, "t": 0.44, "d": 0.36, "a": 0.30},
		{"f": 783.99, "t": 0.90, "d": 0.18, "a": 0.22},
		{"f": 659.25, "t": 1.06, "d": 0.18, "a": 0.22},
		{"f": 523.25, "t": 1.22, "d": 0.55, "a": 0.26},
	]
	for n in notes:
		_add_tone(b, float(n["t"]), float(n["d"]), float(n["f"]), float(n["a"]), 2.2, 0)
		_add_tone(b, float(n["t"]), minf(float(n["d"]), 0.10), float(n["f"]) * 2.0, float(n["a"]) * 0.16, 4.0, 1)
	for f in [523.25, 659.25, 783.99]:
		_add_tone(b, 1.22, 0.60, f, 0.10, 2.0, 0)
	return _wav(b)

## Melodía de derrota (1,8 s): línea descendente Do-Sol-Mi-Do, con un final
## grave para cerrar. Misma sintetización que la victoria, con inventario
## negativo y menos armónicos, para que se distinga de inmediato.
static func _synth_defeat() -> AudioStreamWAV:
	var b := _buf(1.8)
	var notes := [
		{"f": 523.25, "t": 0.00, "d": 0.22, "a": 0.24},
		{"f": 392.00, "t": 0.18, "d": 0.22, "a": 0.24},
		{"f": 329.63, "t": 0.36, "d": 0.24, "a": 0.24},
		{"f": 261.63, "t": 0.54, "d": 0.40, "a": 0.26},
		{"f": 196.00, "t": 1.02, "d": 0.50, "a": 0.22},
	]
	for n in notes:
		_add_tone(b, float(n["t"]), float(n["d"]), float(n["f"]), float(n["a"]), 2.6, 0)
	_add_tone(b, 1.02, 0.65, 130.81, 0.20, 2.4, 0)
	_add_tone(b, 1.02, 0.40, 65.41, 0.16, 3.0, 0)
	return _wav(b)
