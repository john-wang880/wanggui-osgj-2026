"""Rebuild original short foley cues for the paper mill and the west landing."""
from array import array
from pathlib import Path
import math
import random
import wave

RATE = 24000
ASSETS = Path(__file__).resolve().parents[1] / "game" / "assets"

def synthesize(name, length):
    rng = random.Random(23)
    samples = array("h")
    last = 0
    for i in range(int(length * RATE)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        hiss = noise - last
        last = noise
        if name == "paper_rustle":
            envelope = math.exp(-((t - .07) / .036) ** 2) + .44 * math.exp(-((t - .17) / .042) ** 2)
            value = hiss * envelope * (.22 + .09 * math.sin(2 * math.pi * 83 * t))
        elif name == "wood_slide":
            grain = math.sin(2 * math.pi * (129 * t + 22 * t * t)) * .32 + noise * .18
            thud = max(0, t - .24)
            value = grain * math.sin(math.pi * min(t / .28, 1)) ** 2
            value += .65 * math.sin(2 * math.pi * 141 * thud) * math.exp(-thud * 29)
        elif name == "board_settle":
            body = .55 * math.sin(2 * math.pi * 98 * t) + .24 * math.sin(2 * math.pi * 183 * t)
            value = body * math.exp(-13 * t) + .25 * hiss * math.exp(-42 * t)
        elif name == "pin_bump":
            value = (.36 * math.sin(2 * math.pi * 492 * t) + .18 * math.sin(2 * math.pi * 1003 * t)) * math.exp(-38 * t)
            value += .11 * hiss * math.exp(-90 * t)
        elif name == "lamp_glass":
            value = sum(amp * math.sin(2 * math.pi * hz * t) * math.exp(-t * decay)
                        for hz, amp, decay in [(1351, .34, 21), (2774, .17, 32), (3963, .06, 46)])
        else:
            value = sum(amp * math.sin(2 * math.pi * hz * t) * math.exp(-t * decay)
                        for hz, amp, decay in [(723, .52, 30), (1369, .24, 43), (2111, .14, 75)])
            value += .2 * hiss * math.exp(-t * 115)
        edge = min(1, t * 900, (length - t) * 160)
        samples.append(round(max(-1, min(1, value * edge)) * 23500))
    with wave.open(str(ASSETS / (name + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", ""))
        file.writeframes(samples.tobytes())

if __name__ == "__main__":
    for key, duration in [("paper_rustle", .31), ("wood_slide", .47), ("iron_clasp", .32), ("lamp_glass", .31), ("board_settle", .42), ("pin_bump", .16)]:
        synthesize(key, duration)
