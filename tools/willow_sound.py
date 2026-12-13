"""Make a short gust, a vibrating kite string and two flutters of paper."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 24000
FILE = Path(__file__).resolve().parents[1] / "game/assets/willow_wind.wav"


def build():
    rng = random.Random(421)
    samples = []
    low = air = bright = phase = 0.
    for i in range(3 * RATE):
        t = i / RATE
        rise = math.exp(-((t - 1.28) / .72) ** 2)
        gust = rise + .45 * math.exp(-((t - 2.12) / .43) ** 2)
        flutter = (math.exp(-((t - .52) / .22) ** 2)
                   + .7 * math.exp(-((t - 2.3) / .19) ** 2))
        noise = rng.uniform(-1, 1)
        low += .024 * (noise - low)
        air += (.071 + .036 * rise) * (noise - air)
        bright += .49 * (noise - bright)
        breeze = (air - low) * gust * (1.1 + .12 * math.sin(11 * t))
        paper = (bright - air) * flutter * (.13 + .1 * math.sin(65 * t))
        phase += math.tau * (306 + 83 * rise + 3 * math.sin(13 * t)) / RATE
        string = .046 * rise ** 2 * (math.sin(phase) + .29 * math.sin(phase * 2.008))
        envelope = min(1., t / .36, (3. - t) / .48)
        samples.append((breeze + paper + string) * envelope)
    gain = 25500 / max(map(abs, samples))
    with wave.open(str(FILE), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", ""))
        output.writeframes(b"".join(struct.pack("<h", round(s * gain)) for s in samples))


if __name__ == "__main__":
    build()
