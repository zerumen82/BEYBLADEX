extends SceneTree
## Regresión de audio (R20): SFX procedurales de batalla.
##  · cada efecto del banco genera un AudioStreamWAV con PCM real (0,03–1,0 s)
##  · todos los efectos son distintos entre sí y se cachean
##  · el bucle del giro es LOOP_FORWARD
##  · main crea el pool de reproductores, dispara SFX, silencia con toggle_audio
##    y el impacto bey-bey (hit_landed) suena

const AudioBank = preload("res://scripts/audio.gd")

var main: Node
var f := 0
var ok := true
var shapes: Dictionary = {}

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

## Tasa de cruces por cero (cruces por muestra): mide cuán agudo/metálico es.
func _zero_cross_rate(cue: String) -> float:
	var data: PackedByteArray = AudioBank.get_stream(cue).data
	var n: int = data.size() / 2
	var cross := 0
	var prev := 0.0
	var first := true
	for i in n:
		var v := float(data.decode_s16(i * 2))
		if not first and ((v >= 0.0) != (prev >= 0.0)):
			cross += 1
		prev = v
		first = false
	return float(cross) / float(maxi(n, 1))

## Energía relativa de la cola (último 40 %): mide cuánto "suena" el metal.
func _tail_energy(cue: String) -> float:
	var data: PackedByteArray = AudioBank.get_stream(cue).data
	var n: int = data.size() / 2
	var start := int(float(n) * 0.55)
	var acc := 0.0
	for i in range(start, n):
		var v := float(data.decode_s16(i * 2)) / 32000.0
		acc += v * v
	return acc / float(maxi(n - start, 1))

## Instante del pico de amplitud (segundos).
func _peak_time(cue: String) -> float:
	var st: AudioStreamWAV = AudioBank.get_stream(cue)
	var data: PackedByteArray = st.data
	var n: int = data.size() / 2
	var best := 0
	var best_v := 0.0
	for i in n:
		var v := absf(float(data.decode_s16(i * 2)))
		if v > best_v:
			best_v = v
			best = i
	return float(best) / float(st.mix_rate)

## Fraccion de muestras consecutivas casi iguales: una onda de pulso pasa el
## 55-95 % del tiempo plana entre flancos, un seno solo el 10 %. Es la huella
## del chip de 8 bits (R27).
func _flat_ratio(cue: String) -> float:
	var st: AudioStreamWAV = AudioBank.get_stream(cue)
	if st == null:
		return 0.0
	var d: PackedByteArray = st.data
	var n: int = d.size() / 2
	if n < 64:
		return 0.0
	var peak := 0.0
	var vals := PackedFloat32Array()
	vals.resize(n)
	for i in n:
		var v: float = float(d.decode_s16(i * 2)) / 32768.0
		vals[i] = v
		peak = maxf(peak, absf(v))
	if peak <= 0.0001:
		return 0.0
	var flat := 0
	var thr: float = peak * 0.01
	for i in range(1, n):
		if absf(vals[i] - vals[i - 1]) < thr:
			flat += 1
	return float(flat) / float(n - 1)

## Energía cuadrática media (RMS): detecta silencios y melodías demasiado
## débiles.
func _rms(cue: String) -> float:
	var data: PackedByteArray = AudioBank.get_stream(cue).data
	var n: int = data.size() / 2
	var acc := 0.0
	for i in n:
		var v := float(data.decode_s16(i * 2)) / 32000.0
		acc += v * v
	return sqrt(acc / float(maxi(n, 1)))

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 1:
		# --- banco de efectos ---
		var names := AudioBank.cue_names()
		chk(names.size() >= 10, "L_NAMES")
		var keys := {}
		for cue in names:
			var st: AudioStreamWAV = AudioBank.get_stream(str(cue))
			chk(st != null, "L_STREAM_" + str(cue))
			if st == null:
				continue
			chk(st.format == AudioStreamWAV.FORMAT_16_BITS, "L_FMT_" + str(cue))
			var dur := st.get_length()
			if cue in ["victory", "defeat", "fanfare"]:
				# R27: melodias 8-bit nuevas: victoria 2,6 s, derrota 2,3 s y
				# fanfarria de partida ganada 3,2 s.
				chk(dur >= 2.0 and dur <= 3.4, "L_DUR_MELODY_" + str(cue))
			else:
				chk(st.mix_rate == 22050, "L_RATE_" + str(cue))
				chk(dur >= 0.03 and dur <= 1.0, "L_DUR_" + str(cue))
			chk(_rms(cue) > 0.0005, "L_NOT_SILENT_" + str(cue))
			var key := "%d:%d" % [st.data.size(), hash(st.data)]
			chk(not keys.has(key), "L_UNIQUE_" + str(cue))
			keys[key] = true
			if AudioBank.is_loop(str(cue)):
				chk(st.loop_mode == AudioStreamWAV.LOOP_FORWARD, "L_LOOP_" + str(cue))
				chk(st.loop_end == st.data.size() / 2, "L_LOOPLEN_" + str(cue))
		# El banco cachea: mismo objeto la segunda vez.
		chk(AudioBank.get_stream("hit_heavy") == AudioBank.get_stream("hit_heavy"), "L_CACHE")
		# Melodías de victoria/derrota distintas, no silenciosas y sin bucle;
		# las dos sintonías electrónicas actuales duran 3 s.
		var victory: AudioStreamWAV = AudioBank.get_stream("victory")
		var defeat: AudioStreamWAV = AudioBank.get_stream("defeat")
		chk(victory != null and defeat != null, "L_MELODY_STREAMS")
		if victory != null and defeat != null:
			chk(hash(victory.data) != hash(defeat.data), "L_MELODY_DISTINCT")
			chk(victory.data.size() != AudioBank.get_stream("result").data.size(), "L_MELODY_VS_RESULT")
			chk(not AudioBank.is_loop("victory") and not AudioBank.is_loop("defeat"), "L_MELODY_NO_LOOP")
			chk(_rms("victory") > 0.002 and _rms("defeat") > 0.002, "L_MELODY_NOT_SILENT")
			# R27: las melodias son chiptune (pulso + triangulo + ruido): la
			# muestra se queda plana entre flancos. Un seno da ~0,10.
			var flat_v := _flat_ratio("victory")
			var flat_d := _flat_ratio("defeat")
			var flat_f := _flat_ratio("fanfare")
			chk(flat_v > 0.55, "L_CHIPTUNE_VICTORY flat=%.2f" % flat_v)
			chk(flat_d > 0.55, "L_CHIPTUNE_DEFEAT flat=%.2f" % flat_d)
			chk(flat_f > 0.55, "L_CHIPTUNE_FANFARE flat=%.2f" % flat_f)
			chk(AudioBank.get_stream("fanfare") != null, "L_FANFARE_STREAM")
			chk(not AudioBank.is_loop("fanfare"), "L_FANFARE_NO_LOOP")
			print("  chiptune flat victory=%.2f defeat=%.2f fanfare=%.2f" % [flat_v, flat_d, flat_f])
			print("  melody rms victory=", snappedf(_rms("victory"), 0.0001), " defeat=", snappedf(_rms("defeat"), 0.0001))
		# El metal ligero y el pesado no duran lo mismo.
		chk(AudioBank.get_stream("hit_light").data.size() < AudioBank.get_stream("hit_heavy").data.size(), "L_HIT_SIZE")
		# R21b: sin cremallera; impactos metálicos (timbre agudo y cola que
		# suena) y X-Dash/Impulso como latigazo (soplido que sube).
		chk(not AudioBank.cue_names().has("ratchet"), "L_NO_RATCHET")
		var zc_light := _zero_cross_rate("hit_light")
		var zc_heavy := _zero_cross_rate("hit_heavy")
		chk(zc_light > 0.20, "L_HIT_LIGHT_METAL")
		chk(zc_heavy > 0.08 and zc_heavy < zc_light, "L_HIT_HEAVY_METAL")
		chk(_tail_energy("hit_heavy") > _tail_energy("hit_light"), "L_HIT_HEAVY_RING")
		var xd_peak_t := _peak_time("x_dash")
		var b_peak_t := _peak_time("boost")
		chk(xd_peak_t > 0.02 and xd_peak_t < 0.30, "L_XDASH_SHAPE")
		chk(b_peak_t > 0.005 and b_peak_t < 0.20, "L_BOOST_SHAPE")
		chk(_zero_cross_rate("x_dash") > 0.13, "L_XDASH_BRIGHT")
		chk(_zero_cross_rate("boost") > 0.13, "L_BOOST_BRIGHT")
		print("  metal zcr light=", snappedf(zc_light, 0.001), " heavy=", snappedf(zc_heavy, 0.001), " ring=", snappedf(_tail_energy("hit_heavy"), 0.0001), " xd_peak=", snappedf(xd_peak_t, 0.01))

		# --- director de audio en main ---
		chk(main.sfx_players.size() == 6, "L_POOL")
		chk(main.spin_player != null and main.spin_player.stream != null, "L_SPIN_NODE")
		var before: int = main.sfx_events
		main.play_sfx("hit_heavy", 1.0, 1.0)
		chk(main.sfx_events == before + 1, "L_PLAY_COUNT")
		var got: AudioStream = null
		for p in main.sfx_players:
			if p.stream == AudioBank.get_stream("hit_heavy"):
				got = p.stream
		chk(got != null, "L_PLAY_ASSIGN")
		# Silenciar y reactivar.
		main.toggle_audio()
		chk(main.audio_muted == true, "L_MUTE_ON")
		chk(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")) == true, "L_MUTE_BUS")
		main.toggle_audio()
		chk(main.audio_muted == false, "L_MUTE_OFF")
		# R23: la partida reproduce victoria/derrota en un reproductor propio.
		var before_melody: int = main.melody_events
		main.play_melody("victory")
		chk(main.melody_events == before_melody + 1, "L_MELODY_PLAY")
		chk(main.melody_player != null and main.melody_player.stream == AudioBank.get_stream("victory"), "L_MELODY_STREAM")
		main.play_melody("defeat")
		chk(main.melody_events == before_melody + 2, "L_MELODY_SWITCH")
		chk(main.melody_player.stream == AudioBank.get_stream("defeat"), "L_MELODY_SWITCH_STREAM")
		# El impacto real de la bey dispara sonido (señal hit_landed).
		var before2: int = main.sfx_events
		main.p1.hit_landed.emit(main.p1, 9.4)
		chk(main.sfx_events == before2 + 1, "L_HIT_SIGNAL")
		# El burst y la salida suenan, y el giro no se rompe fuera de combate.
		main._on_bey_bursted(main.p1)
		chk(main.sfx_events == before2 + 2, "L_BURST_SFX")
		main._update_audio(0.1)
		chk(main.spin_player.playing == false, "L_SPIN_IDLE")
		print("  sfx_events=", main.sfx_events, " bank=", names.size())
	if f == 3:
		print("AUDIO TEST: ", "PASS" if ok else "FAIL", " (cue=", AudioBank.cue_names().size(), ")")
		quit(1 if not ok else 0)
		return true
	return false
