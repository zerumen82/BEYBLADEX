#!/usr/bin/env python
# R27: genera las melodias 8-bit de resultado (victoria, derrota y fanfarria
# de partida ganada) como WAV PCM 16 bits mono 44100 Hz.
#
# Sintesis de consola de 8 bits:
#   - lead: onda de pulso con duty 25 % / 50 % y vibrato
#   - bajo: onda triangular
#   - percusion: ruido blanco con envolvente (caja / aro / choque)
# Uso:  python tools/gen_chiptune.py     (escribe en beebladex/audio/)

import struct
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "audio"


def save(name, buf):
    data = np.clip(buf, -1.0, 1.0)
    pcm = (data * 32767.0).astype("<i2")
    path = OUT / ("%s.wav" % name)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(path.name, len(buf) / SR, "s")


def buf(seconds):
    return np.zeros(int(SR * seconds), dtype=np.float64)


def pulse(dur, freq, duty=0.25, amp=0.30, decay=3.0, attack=0.004, vib=0.0, vib_hz=6.0, glide=0.0):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = freq * (1.0 + glide * (t / max(dur, 1e-6)))
    if vib > 0.0:
        f = f * (1.0 + vib * np.sin(2 * np.pi * vib_hz * t))
    phase = np.cumsum(f) / SR
    wave_ = np.where((phase % 1.0) < duty, 1.0, -1.0)
    env = np.exp(-decay * t)
    env[: int(attack * SR)] *= np.linspace(0.0, 1.0, int(attack * SR))
    tail = int(0.006 * SR)
    env[-tail:] *= np.linspace(1.0, 0.0, tail)
    return wave_ * env * amp


def triangle(dur, freq, amp=0.30, decay=1.6):
    n = int(SR * dur)
    t = np.arange(n) / SR
    phase = np.cumsum(np.full(n, freq)) / SR
    tri = 2.0 * np.abs(2.0 * (phase % 1.0) - 1.0) - 1.0
    env = np.exp(-decay * t)
    tail = int(0.006 * SR)
    env[-tail:] *= np.linspace(1.0, 0.0, tail)
    return tri * env * amp


def noise(dur, amp=0.22, decay=28.0, lp=0.55, seed=1):
    rng = np.random.default_rng(seed)
    n = int(SR * dur)
    t = np.arange(n) / SR
    raw = rng.uniform(-1.0, 1.0, n)
    # filtro paso bajo de un polo: da el ruido "de consola" en vez de hiss
    out = np.empty(n)
    acc = 0.0
    for i in range(n):
        acc += lp * (raw[i] - acc)
        out[i] = acc
    env = np.exp(-decay * t)
    return out * env * amp


def place(dst, src, at):
    i = int(at * SR)
    end = min(len(dst), i + len(src))
    if end > i:
        dst[i:end] += src[: end - i]


def victory():
    b = buf(2.60)
    # Fanfarria de 4 notas rapidas, quinta arriba y resolucion en Do mayor.
    stinger = [("C5", 523.25, 0.00), ("E5", 659.25, 0.075), ("G5", 783.99, 0.15), ("C6", 1046.50, 0.225)]
    for _, f, at in stinger:
        place(b, pulse(0.16, f, 0.25, 0.30, 6.0), at)
        place(b, pulse(0.16, f * 2.0, 0.50, 0.06, 8.0), at)
    place(b, pulse(0.55, 1046.50, 0.25, 0.28, 2.0, vib=0.012), 0.40)
    place(b, pulse(0.55, 783.99, 0.25, 0.16, 2.4), 0.40)
    # Respuesta aguda: la-la-sol-do
    reply = [("A5", 880.00, 0.98, 0.14), ("G5", 783.99, 1.12, 0.14), ("E5", 659.25, 1.26, 0.14),
             ("C6", 1046.50, 1.40, 0.30)]
    for _, f, at, d in reply:
        place(b, pulse(d, f, 0.25, 0.28, 4.5), at)
        place(b, pulse(d, f * 0.5, 0.50, 0.10, 4.0), at)
    # Acorde final C6 + E6 + G6 con cola.
    for f, a in [(1046.50, 0.20), (1318.51, 0.16), (1567.98, 0.13)]:
        place(b, pulse(1.00, f, 0.125, a, 2.2, vib=0.008), 1.76)
    # Bajo triangular: Do-Sol-Do-Sol.
    for f, at, d in [(130.81, 0.00, 0.36), (98.00, 0.40, 0.50), (130.81, 0.98, 0.40), (196.00, 1.40, 0.34),
                     (65.41, 1.76, 0.80)]:
        place(b, triangle(d, f, 0.34, 1.2), at)
    # Percusion: choque al entrar, caja en los golpes fuertes.
    place(b, noise(0.30, 0.20, 14.0, 0.75, 3), 0.00)
    for at in (0.40, 0.98, 1.40, 1.76):
        place(b, noise(0.12, 0.16, 34.0, 0.40, 5), at)
    return b


def defeat():
    b = buf(2.30)
    # Linea descendente con vibrato ancho y final grave.
    line = [(392.00, 0.00, 0.30), (329.63, 0.26, 0.30), (261.63, 0.52, 0.34), (220.00, 0.80, 0.36),
            (196.00, 1.24, 0.95)]
    for f, at, d in line:
        place(b, pulse(d, f, 0.50, 0.26, 2.6, vib=0.01 if d > 0.5 else 0.0), at)
        place(b, pulse(d, f * 0.5, 0.25, 0.12, 3.0), at)
    # Bajo: Do2 - Sol1 - Fa1 - Do1 largo.
    for f, at, d in [(65.41, 0.00, 0.50), (49.00, 0.52, 0.50), (43.65, 1.04, 0.30), (32.70, 1.24, 1.00)]:
        place(b, triangle(d, f, 0.36, 1.0), at)
    # Golpe seco y caida de ruido.
    place(b, noise(0.14, 0.18, 30.0, 0.35, 9), 0.00)
    place(b, noise(0.55, 0.12, 7.0, 0.12, 11), 1.24)
    return b


def fanfare():
    b = buf(3.20)
    # Doble stinger ascendente + arpejo largo + acorde abierto.
    seq = [(523.25, 0.00, 0.09), (523.25, 0.09, 0.09), (523.25, 0.18, 0.09), (659.25, 0.27, 0.13),
           (783.99, 0.40, 0.13), (1046.50, 0.53, 0.26), (1318.51, 0.79, 0.20), (1567.98, 0.99, 0.20),
           (1046.50, 1.19, 0.26), (1318.51, 1.45, 0.20), (1567.98, 1.65, 0.20), (2093.00, 1.85, 0.30)]
    for f, at, d in seq:
        place(b, pulse(d, f, 0.25, 0.28, 4.0), at)
        place(b, pulse(d, f * 0.5, 0.50, 0.11, 3.6), at)
    for f, a in [(523.25, 0.20), (659.25, 0.16), (783.99, 0.14), (1046.50, 0.12)]:
        place(b, pulse(1.20, f, 0.125, a, 1.6, vib=0.01), 2.15)
    for f, at, d in [(130.81, 0.00, 0.40), (174.61, 0.40, 0.39), (196.00, 0.79, 0.40), (261.63, 1.19, 0.66),
                     (65.41, 2.15, 1.00)]:
        place(b, triangle(d, f, 0.34, 1.2), at)
    place(b, noise(0.35, 0.22, 12.0, 0.80, 13), 0.00)
    for at in (0.40, 0.79, 1.19, 1.85, 2.15):
        place(b, noise(0.12, 0.17, 34.0, 0.42, 17), at)
    return b


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    save("victory", victory())
    save("defeat", defeat())
    save("fanfare", fanfare())
