"""Register generated four-direction illustrated characters on their original walking pivots."""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageFilter

PEOPLE = ("acheng", "father", "mother", "boatwoman", "teaman", "adu")
CELL = (192, 256)


def cell(image, row, column):
    w, h = image.size
    return image.crop((round(column*w/4), round(row*h/4),
                       round((column+1)*w/4), round((row+1)*h/4)))


def envelope(image):
    alpha = image.getchannel("A")
    # Full-body artwork includes weak alpha noise outside the contour. Keep soft
    # antialiasing local to the authentic silhouette, including hair and ribbons.
    solid = alpha.point(lambda v: 255 if v >= 108 else 0)
    envelope = solid.filter(ImageFilter.MedianFilter(3)).filter(ImageFilter.MaxFilter(5))
    alpha = ImageChops.multiply(alpha, envelope)
    image.putalpha(alpha.point(lambda v: min(255, round(max(0, v-10)*255/239))))
    return image


def torso_center(alpha):
    silhouette = np.array(alpha) >= 128
    ys = np.where(silhouette.any(axis=1))[0]
    top, bottom = ys[0], ys[-1]+1
    # Keep each stance under its own shoulders. Centering by its full outline
    # would pull the body back and forth as a ribbon or the leading shoe moves.
    rows = silhouette[round(top+(bottom-top)*0.39):round(top+(bottom-top)*0.57)]
    centers = [(xs[0]+xs[-1]+1)/2 for row in rows if (xs := np.where(row)[0]).size]
    return float(np.median(centers))


def opaque_box(image):
    return image.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()


def pack(reference, illustration):
    atlas = Image.new("RGBA", (CELL[0]*4, CELL[1]*4))
    for row in range(4):
        idle = cell(reference, row, 0)
        old = opaque_box(idle)
        target_base = old[3]*2
        target_height = (old[3]-old[1])*2
        target_center = torso_center(idle.getchannel("A"))*2
        for column in range(4):
            sprite = envelope(cell(illustration, row, column))
            bounds = opaque_box(sprite)
            scale = target_height / (bounds[3]-bounds[1])
            full_bounds = sprite.getbbox()
            anchor_x = (torso_center(sprite.getchannel("A"))-full_bounds[0])*scale
            anchor_y = (bounds[3]-full_bounds[1])*scale
            sprite = sprite.crop(full_bounds)
            sprite = sprite.resize(tuple(round(v*scale) for v in sprite.size), Image.Resampling.LANCZOS)
            x, y = round(target_center-anchor_x), round(target_base-anchor_y)
            assert 1 <= x and x+sprite.width < CELL[0] and 1 <= y and y+sprite.height < CELL[1]
            atlas.alpha_composite(sprite, (column*CELL[0]+x, row*CELL[1]+y))
    return atlas


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("references", type=Path)
    ap.add_argument("illustrations", type=Path)
    ap.add_argument("output", type=Path)
    args = ap.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for actor in PEOPLE:
        file = actor+".png"
        with Image.open(args.references/file) as reference, Image.open(args.illustrations/file) as illustration:
            pack(reference, illustration).save(args.output/file, optimize=True)
