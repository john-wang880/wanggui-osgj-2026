"""Synthesize the soft rising note of a reed bending against a fishing line."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 24000
FILE = Path(__file__).resolve().parents[1] / "game/assets/reed_tug.wav"


def build():
    noise = random.Random(371)
    length = round(.42 * RATE)
    breath = 0.
    frames = bytearray()
    phase = 0.
    for index in range(length):
        u = index / length
        t = index / RATE
        phase += math.tau * (315 + 135 * u + 5 * math.sin(69 * t)) / RATE
        breath = .75 * breath + .25 * noise.uniform(-1, 1)
        reed = math.sin(phase) + .32 * math.sin(phase * 2.009) + .16 * math.sin(phase * 3.035)
        env = (1 - math.exp(-72 * t)) * math.exp(-6 * t) * min(1, (length-index) / 720)
        signal = env * (.55 * reed + .24 * breath)
        frames.extend(struct.pack("<h", round(signal * 17000)))
    with wave.open(str(FILE), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", ""))
        output.writeframes(frames)


if __name__ == "__main__":
    build()
