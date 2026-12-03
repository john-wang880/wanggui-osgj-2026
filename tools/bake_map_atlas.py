"""Bake the walk-map illustration from the actual room plates. Run from any directory."""
from pathlib import Path
from PIL import Image

ASSETS = Path(__file__).resolve().parents[1] / "game" / "assets"
# This order matches MAP_CELLS in minimap.gd. Four world units occupy one atlas pixel.
ROOMS = ("home", "tea", "street", "alley", "market", "marsh", "mill", "shed", "quay", "hinge", "loft", "court")
FILES = {"home":"rooms.png", "tea":"rooms.png", "shed":"net_shed.png", "quay":"inner_quay.png",
         "hinge":"hinge_lane.webp", "loft":"dye_loft.png", "court":"drying_court.webp"}

def bake():
    atlas = Image.new("RGB", (1536, 768), "#294f50")
    for index, room in enumerate(ROOMS):
        with Image.open(ASSETS / FILES.get(room, room + ".png")) as source:
            painting = source.convert("RGB")
        if room in ("home", "tea"):
            half = painting.width // 2
            x = 0 if room == "home" else half
            painting = painting.crop((x, 0, x + half, painting.height))
        width = 192 if room in ("home", "tea") else 384
        tile = painting.resize((width, 256), Image.Resampling.LANCZOS)
        atlas.paste(tile, (index % 4 * 384, index // 4 * 256))
    atlas.save(ASSETS / "map_paintings.webp", quality=85, method=6)

if __name__ == "__main__":
    bake()
