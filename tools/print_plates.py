"""Bake the Blue Print Riverside plates from the original WangGui paintings.

python print_plates.py SOURCE_ASSETS OUTPUT_ASSETS [street rooms ...]
Requires Pillow and NumPy. Processing is offline; no random state or GPU is used.
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageDraw, ImageFilter


ROOMS = ("street.png", "rooms.png", "alley.png", "market.png", "marsh.png",
         "mill.png", "net_shed.png", "inner_quay.png", "hinge_lane.webp",
         "dye_loft.png", "drying_court.webp")
# Measured from the original 1536 x 1024 plates. Each light only selects ink in
# its own neighbourhood, preserving the location of the light in the painting.
LIGHTS = {
    "street": [(434,249,65,80),(323,455,61,130),(1223,344,105,120),
               (1210,461,83,127),(1432,363,55,63),(666,661,49,90),(738,321,45,78)],
    "rooms": [(449,252,77,99),(980,250,78,101),(1407,303,82,90)],
    "alley": [(441,414,78,124),(977,465,69,99),(450,574,72,130)],
    "market": [(185,190,131,80),(1278,242,111,73),(173,807,62,100),
               (1138,362,76,115),(1321,551,74,124)],
    "marsh": [(1035,335,80,75)],
    "mill": [(430,430,62,80),(940,451,80,130)],
    "net_shed": [(936,105,79,67),(918,362,62,124),(907,861,56,92)],
    "inner_quay": [(535,159,170,76),(404,807,62,88)],
    "hinge_lane": [(236,166,116,90),(211,872,110,84),(1345,821,119,112)],
    "dye_loft": [(374,200,135,80),(928,201,132,72)],
    "drying_court": [(1406,369,98,115)],
}
# Open paving gets fewer short cuts than masonry faces and weathered roof tiles.
# These are print-density masks, not collision geometry or new shapes in the art.
PAVING = {
    "street": [[(20,425),(546,413),(550,523),(506,810),(458,811),(416,602),(20,580)],
               [(544,486),(941,486),(941,547),(544,547)],
               [(931,427),(1495,418),(1513,571),(1289,593),(1054,831),(974,817)]],
    "rooms": [[(226,402),(594,417),(698,900),(67,919),(143,575)],
              [(961,407),(1394,403),(1453,922),(832,921)]],
    "alley": [[(50,506),(1482,504),(1485,722),(55,730)]],
    "market": [[(144,366),(425,226),(539,228),(504,547),(341,798),(248,989),(102,968)],
               [(1022,228),(1422,236),(1462,944),(1219,955),(1085,596)],
               [(486,358),(1068,355),(1068,486),(486,492)]],
    "mill": [[(183,420),(494,374),(1111,362),(1102,467),(1327,486),(1321,639),(228,670)]],
    "net_shed": [[(92,314),(1428,312),(1418,425),(1067,440),(1053,646),(1435,639),
                  (1427,717),(78,706),(77,640),(505,635),(506,421),(89,425)]],
    "inner_quay": [[(30,324),(1506,319),(1505,405),(31,402)],
                  [(86,646),(1445,646),(1447,737),(84,737)]],
    "hinge_lane": [[(18,353),(640,354),(650,655),(24,646)],
                   [(891,352),(1497,350),(1506,654),(888,660)]],
    "dye_loft": [[(97,307),(1424,313),(1434,756),(92,755)]],
    "drying_court": [[(47,343),(1482,345),(1480,771),(48,774)]],
}
TINTS = {
    # The four inks share the deepest contour and the paper stock; the middle
    # tones differ. Mixing takes place between colour plates, never per channel.
    "indigo": "142647 23395f 304e77 456a92 64879f 89a1ac b5c1bd d8d6bd eee4c9 f9efd8",
    "water":  "152b43 203f55 27556a 356d78 55898c 7ba49c a5bcb0 cad1b9 e3dec0 f5ead0",
    "wood":   "282b45 3a3d50 55505a 776a66 978674 b5a18a cbb99a e1cda8 f0dfbd f9edd0",
    "amber":  "312e41 503d47 7c5141 a86b3e c6883b e3a444 eabe56 f5cf78 fbe2a3 fcf0c5",
    "seal":   "272c45 44394f 654954 865455 a56453 c18260 d6a278 e5bf91 eed6aa f5e4bf",
}
PIGMENTS = {name: np.array([ImageColor.getrgb("#"+h) for h in v.split()], np.float32)
            for name,v in TINTS.items()}
STEPS = np.array([0,29,53,79,104,131,155,182,211,243],np.float32)


def smooth(low, high, x):
    t = np.clip((x-low)/(high-low), 0, 1)
    return t*t*(3-2*t)


def gray_image(values):
    return Image.fromarray(np.clip(values,0,255).astype("uint8"))


def blurred(values, radius):
    return np.asarray(gray_image(values).filter(ImageFilter.GaussianBlur(radius)),np.float32)


def mix(a, b, weight):
    return a + (b-a)*weight[...,None]


def indexed_ink(palette, tone):
    # Sharp transitions give each block a distinct printing face; part of the
    # original value is retained near boundaries so tiny roof tiles remain legible.
    index = np.clip(np.searchsorted(STEPS,tone,side="right")-1,0,len(STEPS)-2)
    part = np.clip((tone-STEPS[index])/(STEPS[index+1]-STEPS[index]),0,1)
    coverage = .25*part + .75*smooth(.31,.69,part)
    return mix(palette[index],palette[index+1],coverage)


def local_light(x,y,name):
    glow = np.zeros(np.broadcast_shapes(x.shape,y.shape),np.float32)
    for cx,cy,rx,ry in LIGHTS.get(name,[]):
        d = ((x-cx)/rx)**2 + ((y-cy)/ry)**2
        np.maximum(glow,1-smooth(.12,1.18,d),out=glow)
    return glow


def rest_areas(kind, shape, scale):
    # Feather the density change rather than introducing a second visible outline.
    paper = Image.new('L',shape)
    cutter = ImageDraw.Draw(paper)
    for vertices in PAVING.get(kind,[]):
        cutter.polygon([(round(px*scale),round(py*scale)) for px,py in vertices],fill=255)
    return np.asarray(paper.filter(ImageFilter.GaussianBlur(18*scale)),np.float32)/255


def woodcut(source, kind):
    # Keep matte foliage and water in contiguous islands of blue-green ink.
    # The median applies to the block separations only. Fine lines are measured
    # independently on the original painting and cut back into the blocks below.
    scale = source.width/1536
    base = np.asarray(source.filter(ImageFilter.MedianFilter(3)).filter(
        ImageFilter.GaussianBlur(.72*scale)),np.float32)
    orig = np.asarray(source,np.float32)
    lum = np.dot(base,[.257,.598,.145]).astype('float32')
    orig_l = np.dot(orig,[.257,.598,.145]).astype('float32')
    low,high = np.percentile(lum,[1.1,98.9])
    tone = np.clip((lum-low)*217/max(84.,high-low)+13,0,250)
    # A restrained local value lift keeps figures readable against dark eaves.
    broad = blurred(lum,9*scale)
    tone = np.clip(tone + .17*(lum-broad),0,254)
    h,w = lum.shape
    y,x = np.ogrid[:h,:w]
    x = x.astype(np.float32)/scale
    y = y.astype(np.float32)/scale
    r,g,b = base.transpose(2,0,1)
    rb=r-b
    cool = np.maximum(smooth(-2,19,g-r),smooth(2,21,g-b)*smooth(-1,17,g-r+3))
    warm = smooth(6,52,rb)*smooth(-3,26,r-g)
    red = smooth(24,64,r-g)*smooth(0,26,b-g+18)
    lit = local_light(x,y,kind)
    room = kind in {"rooms","dye_loft"}
    open_ground = rest_areas(kind,source.size,scale)
    # Only the flame, reflected amber and festive seal colours take the top-up ink.
    amber = warm * np.maximum(.29*smooth(57,100,rb)*smooth(104,178,lum),
                                lit*(.52+.48*smooth(74,170,lum)))
    clay = red*(.85-.34*lit)
    indigo = indexed_ink(PIGMENTS['indigo'],tone)
    ink = mix(indigo,indexed_ink(PIGMENTS['water'],tone),cool*.90)
    ink = mix(ink,indexed_ink(PIGMENTS['wood'],tone),warm*(.84 if room else .74))
    ink = mix(ink,indexed_ink(PIGMENTS['amber'],np.minimum(251,tone + lit*21)),amber)
    ink = mix(ink,indexed_ink(PIGMENTS['seal'],tone),clay)
    lamp_plate = lit*warm*smooth(48,109,rb)*smooth(68,123,lum)
    ink = mix(ink,indexed_ink(PIGMENTS['amber'],np.minimum(251,tone+23)),lamp_plate*.70)

    # Positive and negative edges are pulled separately from the source. A dark
    # incision follows the shadow side, and a narrow paper edge follows the light.
    detail = blurred(orig_l,.58*scale)
    middle = blurred(orig_l,2.3*scale)
    wide = blurred(orig_l,5.5*scale)
    engrave = smooth(2.9,20.,.81*(middle-detail)+.33*(wide-detail))
    highlight = smooth(4.6,23.,.85*(detail-middle)+.25*(detail-wide))
    engrave *= 1 - open_ground*.55*(1-smooth(15,39,wide-detail))
    highlight *= 1 - open_ground*.45*(1-smooth(16,44,detail-wide))
    deep = np.array([19.,41.,60.],np.float32)
    warm_deep = np.array([47.,45.,56.],np.float32)
    ink = mix(ink,mix(deep,warm_deep,warm),engrave*(.72-.19*smooth(142,228,tone)))
    paper = np.array([241.,229.,197.],np.float32)
    ink = mix(ink,paper,highlight*(.36+.21*smooth(112,205,tone)))

    # Small islands of hand-cut strokes emerge from broad half tones. A water
    # stroke is almost horizontal. The tile/wood cuts are oblique and broken.
    # No pass adds noise to the complete image.
    relief = np.abs(middle-wide)
    mids = smooth(18,61,tone)*(1-smooth(139,202,tone))
    strokes = mids*(1-smooth(4,14,relief))*(1-.72*engrave)
    water = smooth(-.03,.64,cool)*smooth(14,80,b-r+44)
    wave = .90*np.sin(x*.031+y*.005)+.43*np.sin(x*.079-y*.011)
    water_groove = smooth(.77,.995,np.cos((y+wave)*.83))
    cuts = smooth(.74,.985,np.cos(x*.29+y*.83+.63*np.sin(x*.026-y*.017)))
    broken = smooth(-.69,.51,np.sin(x*.092+y*.043)+.64*np.sin(x*.029-y*.057))
    carve = strokes*broken*(1-.67*open_ground)*(cuts*(1-water)*.27 + water_groove*water*.34)
    ink = mix(ink,paper,carve)
    # A separate saffron impression keeps key navigational landmarks visible
    # when downsampled. Limit it to existing coloured paint (not the paper).
    if kind == 'rooms':
        fruit = 1 - smooth(.23,1.0,((x-677)/35)**2+((y-465)/20)**2)
        varnish = 1 - smooth(.06,1.0,((x-455)/122)**2+((y-315)/83)**2)
        fruit *= smooth(49,100,rb)*smooth(10,64,r-g)
        ink = mix(ink,indexed_ink(PIGMENTS['amber'],np.clip(tone+25,80,218)),fruit*.98)
        ink = mix(ink,indexed_ink(PIGMENTS['amber'],tone),varnish*warm*.39)
    if kind == 'street':
        wet_wicks = 1 - smooth(.15,1.0,((x-314)/25)**2 + ((y-463)/112)**2)
        wet_wicks += 1 - smooth(.15,1.0,((x-1225)/32)**2 + ((y-463)/109)**2)
        warm_stone = np.minimum(wet_wicks,1)*smooth(2,47,rb)*smooth(105,179,lum)
        ink = mix(ink,indexed_ink(PIGMENTS['amber'],np.minimum(tone+12,222)),warm_stone*.63)
    return Image.fromarray(np.clip(ink,0,255).astype('uint8'))


def bake(infile, outfile):
    with Image.open(infile) as im:
        plate = woodcut(im.convert('RGB'),infile.stem)
    if outfile.suffix=='.webp':
        plate.save(outfile,method=5,quality=94)
    else:
        plate.save(outfile,compress_level=6)
    print(f"{outfile.name}: {plate.width}x{plate.height} / {outfile.stat().st_size:,} B",flush=True)


def map_atlas(folder):
    # The map always uses the same printed landscape as the walker, at 1:4.
    names = ("home","tea","street","alley","market","marsh","mill","net_shed",
             "inner_quay","hinge_lane","dye_loft","drying_court")
    atlas = Image.new("RGB",(1536,768),"#294f50")
    for idx,name in enumerate(names):
        key = 'rooms' if name in ('home','tea') else name
        path = next(folder/n for n in ROOMS if Path(n).stem==key)
        with Image.open(path) as im:
            tile = im.convert("RGB")
        if name in ('home','tea'):
            half=tile.width//2
            x=0 if name=='home' else half
            tile=tile.crop((x,0,x+half,tile.height))
        width=192 if name in ('home','tea') else 384
        tile=tile.resize((width,256),Image.Resampling.LANCZOS)
        atlas.paste(tile,(idx%4*384,idx//4*256))
    atlas.save(folder/'map_paintings.webp',quality=89,method=6)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('output',type=Path)
    parser.add_argument('rooms',nargs='*')
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    selected=set(args.rooms)
    for name in ROOMS:
        if selected and Path(name).stem not in selected:
            continue
        dest=args.output/name
        if (args.source/name).resolve()==dest.resolve():
            raise ValueError("Use a separate output folder for the new printing.")
        bake(args.source/name,dest)
    if all((args.output/name).is_file() for name in ROOMS):
        map_atlas(args.output)


if __name__=='__main__':
    main()
