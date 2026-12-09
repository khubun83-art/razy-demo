"""Makes the app's short sound effects (assets/sounds/*.wav) from scratch.

Plain sine and square waves, so there is no outside sound to license.
Run: py -3.11 tool/gen_sounds.py
"""
import math
import struct
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds"


def tone(freq, seconds, volume=0.5, square=False, decay=4.0):
    samples = []
    for i in range(int(RATE * seconds)):
        t = i / RATE
        wave_value = math.sin(2 * math.pi * freq * t)
        if square:
            wave_value = 1.0 if wave_value >= 0 else -1.0
        # A short fade in avoids a click; the decay makes it ring out.
        fade_in = min(1.0, t / 0.005)
        samples.append(wave_value * volume * fade_in * math.exp(-decay * t / seconds))
    return samples


def write(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    # Make every effect as loud as a 16-bit file allows (peak at 97%), then
    # soften the peaks a little so the average level is higher still.
    peak = max(abs(v) for v in samples) or 1.0
    samples = [math.tanh(1.6 * v / peak) / math.tanh(1.6) * 0.97 for v in samples]
    with wave.open(str(OUT / name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))


def mix(parts):
    """parts: (start seconds, samples)."""
    length = max(int(RATE * start) + len(s) for start, s in parts)
    out = [0.0] * length
    for start, s in parts:
        offset = int(RATE * start)
        for i, v in enumerate(s):
            out[offset + i] += v
    return out


# Right answer: two quick rising notes.
write("correct.wav", mix([(0, tone(880, 0.16)), (0.11, tone(1318.5, 0.3))]))
# Wrong answer: a low, short buzz.
write("wrong.wav", mix([(0, tone(196, 0.28, 0.35, square=True, decay=3)), (0.0, tone(185, 0.28, 0.25, square=True, decay=3))]))
# Lesson finished: a rising arpeggio ending on a held chord.
notes = [523.25, 659.25, 783.99, 1046.5]
parts = [(i * 0.12, tone(f, 0.28, 0.4)) for i, f in enumerate(notes)]
parts += [(0.5, tone(f, 0.7, 0.28, decay=3)) for f in (523.25, 659.25, 783.99, 1046.5)]
write("complete.wav", mix(parts))
# XP / bonus: a bright coin ping.
write("coin.wav", mix([(0, tone(987.8, 0.08, 0.4)), (0.07, tone(1318.5, 0.35, 0.4))]))
