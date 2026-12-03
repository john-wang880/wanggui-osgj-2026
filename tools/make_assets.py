"""Pack the four idle directions of A Du and synthesize the wet wood impact."""
from pathlib import Path
import math
import struct
import sys
import wave
from PIL import Image

assets = Path(__file__).resolve().parents[1] / "game" / "assets"
source = Image.open(sys.argv[1]).convert("RGBA")
w, h = source.size
sheet = Image.new("RGBA", (384, 512))
for direction in range(4):
    cell = source.crop((direction*w//4, 0, (direction+1)*w//4, h))
    visible = cell.getchannel("A").point(lambda a: 255 if a >= 110 else 0).getbbox()
    figure = cell.crop(visible)
    figure.thumbnail((83, 115), Image.Resampling.LANCZOS)
    for phase in range(4):
        sheet.alpha_composite(figure, (96*phase+(96-figure.width)//2, 128*direction+120-figure.height))
sheet.save(assets/"adu.png")
rate = 44100
with wave.open(str(assets/"knock.wav"), "wb") as audio:
    audio.setparams((1, 2, rate, 0, "NONE", ""))
    samples = []
    for i in range(int(rate*.22)):
        t = i/rate
        body = math.sin(2*math.pi*345*t)*math.exp(-t*32) + .45*math.sin(2*math.pi*830*t)*math.exp(-t*57)
        click = .25*math.sin(2*math.pi*1400*t)*math.exp(-t*130)
        samples.append(struct.pack("<h", int(13000*(body+click)*min(1, t*1800))))
    audio.writeframes(b"".join(samples))

