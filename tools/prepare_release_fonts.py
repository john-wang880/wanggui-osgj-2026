"""Build the two Chinese body typefaces in a disposable copy of game/.

Run from the checkout before Godot imports the export project. The editor
keeps the complete source fonts. Requires fonttools (tested with 4.61.1).
"""
import argparse
from io import BytesIO
from pathlib import Path
import re

from fontTools import subset
from fontTools.pens.recordingPen import RecordingPen
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
FONTS = {
    "NotoSansSC-Regular.otf": ("Wanggui Sans", "Regular"),
    "NotoSerifSC-SemiBold.otf": ("Wanggui Serif", "SemiBold"),
}
TEXT = {".gd", ".tscn", ".tres", ".godot", ".cfg", ".csv", ".json", ".txt", ".po"}


def repertoire():
    chars = set(range(32, 127))
    for base in (ROOT / "game", ROOT / "release" / "samples"):
        for path in base.rglob("*"):
            if ".godot" in path.parts or path.suffix not in TEXT or not path.is_file():
                continue
            content = path.read_text(encoding="utf-8-sig")
            chars.update(ord(c) for c in content if ord(c) >= 32)
            for code in re.findall(r"\\u([0-9a-fA-F]{4})|\\U([0-9a-fA-F]{6})", content):
                chars.add(int(code[0] or code[1], 16))
    for face in FONTS:
        settings = (ROOT / "game/assets" / (face + ".import")).read_text()
        for group in re.findall(r'"chars"\s*:\s*\[([0-9,\s]*)\]', settings):
            chars.update(map(int, re.findall(r"\d+", group)))
        if re.search(r'"glyphs"\s*:\s*\[\s*\d', settings):
            raise ValueError(f"{face} preloads glyph indices, which change after subsetting")
    return chars


def rename(font, family, style):
    name = f"{family} {style}"
    ps = f"{family.replace(' ', '')}-{style}"
    names = {1: family, 2: style, 3: ps, 4: name, 6: ps, 16: family, 17: style}
    for record in font["name"].names:
        if record.nameID in names:
            record.string = names[record.nameID].encode(record.getEncoding())
    cff = font["CFF "].cff
    cff.fontNames[0] = ps
    top = cff.topDictIndex[0]
    top.FamilyName, top.FullName = family, name
    for index, fd in enumerate(top.FDArray):
        fd.FontName = f"{ps}-{index}"


def validate(original, packed, chars):
    for key in (0, 13, 14):
        if original["name"].getDebugName(key) != packed["name"].getDebugName(key):
            raise ValueError("Lost copyright or license metadata")
    maps = [font.getBestCmap() for font in (original, packed)]
    sets = [font.getGlyphSet() for font in (original, packed)]
    for code in sorted(chars):
        if any(code not in table for table in maps):
            raise ValueError(f"Missing glyph for U+{code:04X} {chr(code)}")
        pair = []
        for glyphs, cmap in zip(sets, maps):
            glyph = glyphs[cmap[code]]
            pen = RecordingPen()
            glyph.draw(pen)
            pair.append((glyph.width, pen.value))
        if pair[0] != pair[1]:
            raise ValueError(f"Outline or advance changed for U+{code:04X}")


def build(source, chars):
    font = TTFont(source, recalcTimestamp=False)
    options = subset.Options()
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.layout_features = ["*"]
    options.notdef_outline = True
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=chars)
    cutter.subset(font)
    rename(font, *FONTS[source.name])
    buffer = BytesIO()
    font.save(buffer)
    buffer.seek(0)
    validate(TTFont(source), TTFont(buffer), chars)
    return buffer.getvalue()


def prepare(stage):
    if not (stage / "project.godot").is_file():
        raise ValueError("Expected a staging copy of the game/ project")
    chars = repertoire()
    outputs = {}
    for face in FONTS:
        source = ROOT / "game/assets" / face
        target = stage / "assets" / face
        if not target.is_file() or target.samefile(source) or target.resolve().parent != stage / "assets":
            raise ValueError(f"Expected an independent copy of {face} in the staging project")
        outputs[target] = build(source, chars)
        print(f"{face} {len(chars)} codepoints verified, {source.stat().st_size} -> {len(outputs[target])} bytes")
    for target, data in outputs.items():
        target.write_bytes(data)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", type=Path, help="Staging project directory, including assets/")
    prepare(parser.parse_args().stage.resolve())
