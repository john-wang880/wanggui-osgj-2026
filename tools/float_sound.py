"""Build the submerged float sound using three short rising bubble resonances."""
import math
import random
import struct
import wave
from pathlib import Path


RATE = 24000
FILE = Path(__file__).resolve().parents[1] / "game/assets/float_plop.wav"


def bubble(t, pitch, decay):
    if t <= 0:
        return 0.0
    phase = math.tau * pitch * t * (1 + 2.8 * t)
    return math.sin(phase) * (1 - math.exp(-750 * t)) * math.exp(-decay * t)


def build():
    rng = random.Random(355)
    frames = bytearray()
    water = 0.0
    for i in range(int(.32 * RATE)):
        t = i / RATE
        water = .68 * water + .32 * rng.uniform(-1, 1)
        v = water * .22 * math.exp(-25 * t)
        v += .72 * bubble(t, 332, 31)
        v += .42 * bubble(t - .043, 581, 42)
        v += .24 * bubble(t - .086, 877, 46)
        frames.extend(struct.pack("<h", round(v * 25000 * min(1, t * 1500))))
    with wave.open(str(FILE), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", ""))
        output.writeframes(frames)


if __name__ == "__main__":
    build()
