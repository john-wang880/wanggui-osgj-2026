"""Build the small patches used for water, lit windows and their existing floor prints.

Run against the original WangGui 0.8.3 plates; all bounds are logical world
coordinates. Adjacent rooms in rooms.png each own half its width. Each patch
gets atlas padding so the blue and amber inks do not bleed between regions.
"""
import argparse
import json
import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

# x, y, width, height; a = broken amber reflection, w = cool current.
WATER = {
    "street": [
        (823,89,58,142,"a"), (681,271,77,153,"a"), (786,262,106,125,"w"),
        (611,614,94,90,"a"), (787,608,112,108,"a"), (699,740,150,126,"w"),
        (605,896,75,113,"a"), (725,926,102,81,"w")],
    "quay": [(300,797,156,173,"a"),(706,781,113,176,"a"),(1064,787,142,162,"a"),
             (478,850,201,151,"w"),(921,823,107,175,"w")],
    "hinge": [(731,150,70,121,"a"),(698,327,73,116,"a"),(740,580,94,125,"w"),
              (739,750,71,101,"w"),(696,884,94,132,"a")],
    "market": [(757,51,114,147,"a"),(609,209,137,113,"w"),(757,601,138,126,"w"),
               (552,700,104,133,"a"),(866,733,103,135,"a"),(642,855,195,99,"w")],
    "marsh": [(902,333,124,117,"a"),(626,422,174,113,"w"),(899,478,138,89,"w"),
              (464,490,88,80,"w")],
    "mill": [(272,813,102,142,"a"),(424,845,168,143,"w"),(991,807,121,135,"a"),
             (1135,877,157,118,"w")],
    "alley": [(396,881,74,57,"a"),(823,886,137,52,"a"),(616,879,144,79,"w")],
    "shed": [(818,457,99,40,"a"),(663,580,143,42,"w"),(791,837,139,142,"a"),
             (437,877,141,116,"w"),(976,833,153,143,"w")],
}

# Warm openings, actual fixed oil lamps, and visible blue-window floor prints.
# w = luminous panes, l = small lamp or brazier, s = existing window light on wood.
LAMPS = {
    "street":[(93,242,81,66,"w"),(282,182,81,45,"w"),(406,211,55,83,"l"),
              (1152,174,125,47,"w"),(1405,347,49,49,"l"),
              (152,729,76,58,"w"),(1314,909,111,67,"w")],
    "home":[(416,181,72,90,"l"),(215,395,225,158,"s")],
    "tea":[(187,197,67,76,"l"),(607,293,72,65,"l"),(136,387,207,158,"s")],
    "quay":[(274,123,74,82,"w"),(854,122,82,83,"w")],
    "hinge":[(68,193,94,63,"w"),(1245,194,82,49,"w"),(154,905,82,81,"w")],
    "market":[(1126,157,38,54,"l"),(1240,174,49,57,"l"),(1171,450,43,62,"l")],
    "alley":[(401,404,48,73,"l"),(925,397,85,78,"w")],
    "shed":[(907,67,62,96,"l")],
}
PLATES = {"quay":"inner_quay.png","hinge":"hinge_lane.webp","shed":"net_shed.png",
          "home":"rooms.png","tea":"rooms.png"}
AA = 3
ATLAS_WIDTH = 1024
PAD = 5


def point_taper(draw, x, y, width, thick, jog, color):
    # A cut has a sharp leading edge; the two shoulders turn at different points.
    shape = [(0,.45),(.16,-.44),(.43,-.68),(.59,-.25),(.80,-.40),(1,-.16),
             (.84,.37),(.62,.55),(.40,.31),(.21,.51)]
    draw.polygon([((x+(t-.5)*width)*AA,(y+v*thick+math.sin(t*math.pi*2+.5)*jog)*AA)
                  for t,v in shape], fill=color)


def water_patch(w, h, warm, depth, seed):
    rng = random.Random(seed)
    layer = Image.new("RGBA",(w*AA,h*AA))
    pen = ImageDraw.Draw(layer)
    body = (246,178,82) if warm else (137,204,205)
    edge = (255,223,156) if warm else (190,233,225)
    under = (84,107,121) if warm else (45,114,135)
    step = 5 + depth*3.9
    phase = rng.uniform(0,math.tau)
    y = step*.9
    while y < h-step*.65:
        t = y/h
        envelope = min(1,t*6,(1-t)*6)
        if warm:
            x = w*(.50+.11*math.sin(t*8+phase)+rng.uniform(-.055,.055))
            length = w*rng.uniform(.23,.49)*(.53+envelope*.47)*(.8+.28*t)
        else:
            x = w*rng.uniform(.31,.69)
            length = w*rng.uniform(.14,.37)
        line = (1.1+depth*1.6)*rng.uniform(.65,1.15)
        alpha = round((110 if warm else 88)*rng.uniform(.7,1.2)*envelope)
        curve = rng.uniform(.25,1.0)*(1+depth)
        point_taper(pen,x+.8,y+1.9,length*1.07,line*1.15,curve,(*under,int(alpha*.69)))
        point_taper(pen,x,y,length,line,curve,(*body,alpha))
        point_taper(pen,x-length*.07,y-.55,length*.59,line*.64,curve*.5,(*edge,min(230,round(alpha*1.75))))
        if rng.random()<.72:
            x2 = x+(length*.56+rng.uniform(2,5))*rng.choice([-1,1])
            point_taper(pen,x2,y+rng.uniform(-1.4,2),length*rng.uniform(.17,.42),
                        line*.72,curve*.48,(*edge,round(alpha*.85)))
        y += step*rng.uniform(.47,1.36)
    return layer.resize((w,h),Image.Resampling.LANCZOS)


def trim_to_water(stamp, plate, box):
    x,y,w,h = box
    src = np.asarray(plate.crop((x,y,x+w,y+h)),dtype=np.int16)
    r,g,b = src[:,:,0],src[:,:,1],src[:,:,2]
    # Support warm reflection bands using their neighbouring water. Keep the
    # dark hull, timber posts and lotus leaves outside the printable area.
    support = ((g-r>5)&(b-r>-3)&(g-b<48)).astype("uint8")*255
    support = Image.fromarray(support).filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.MinFilter(11))
    stamp.putalpha(ImageChops.multiply(stamp.getchannel("A"),support))
    return stamp


def light_patch(plate, box, kind):
    x,y,w,h=box
    src=np.asarray(plate.crop((x,y,x+w,y+h)).convert("RGB"),dtype=np.float32)
    yy,xx=np.mgrid[0:h,0:w]
    radius=((xx-w*.5)/(w*.5))**2+((yy-h*.49)/(h*.52))**2
    feather=np.clip((1.16-radius)*2.4,0,1)
    r,g,b=src[:,:,0],src[:,:,1],src[:,:,2]
    if kind=="s":
        # Sample just the existing blue-light shapes. This leaves the shadow-side
        # floorboards, foreground chairs, and cast lattice bars untouched.
        tint=np.clip((g-r+10)/20,0,1)*np.clip((b-r+24)/31,0,1)
        light=np.clip((g-114)/63,0,1)*tint
        ink=(167,226,225);alpha=light*feather*127
    else:
        lit=np.clip((r-g-7)/43,0,1)*np.clip((g-b-3)/41,0,1)
        light=np.clip((r-132)/101,0,1)*np.clip((g-73)/77,0,1)
        alpha=lit*light*feather*(225 if kind=="l" else 183)
        ink=(255,209,121) if kind=="w" else (255,223,151)
    out=np.zeros((h,w,4),dtype=np.uint8)
    out[:,:,:3]=ink
    out[:,:,3]=np.uint8(np.clip(alpha,0,255))
    return Image.fromarray(out)


def build(source, target):
    atlas=Image.new("RGBA",(ATLAS_WIDTH,2048))
    x=y=PAD
    row_height=0; count=0
    layout={}
    for room in dict.fromkeys([*WATER,*LAMPS]):
        filename=PLATES.get(room,room+".png")
        with Image.open(source/filename) as original:
            plate=original.convert("RGB")
        if room in ("home","tea"):
            offset=0 if room=="home" else plate.width//2
            plate=plate.crop((offset,0,offset+plate.width//2,plate.height))
        specs=[("water",entry) for entry in WATER.get(room,[])]+[("light",entry) for entry in LAMPS.get(room,[])]
        for role,(wx,wy,w,h,kind) in specs:
            count+=1
            seed=7001+count*307
            depth=wy/1024
            water=role=="water"
            stamp=water_patch(w,h,kind=="a",depth,seed) if water else light_patch(plate,(wx,wy,w,h),kind)
            if water:stamp=trim_to_water(stamp,plate,(wx,wy,w,h))
            if x+w+PAD>ATLAS_WIDTH:
                x=PAD;y+=row_height+2*PAD;row_height=0
            assert y+h+PAD<atlas.height and stamp.getchannel("A").getextrema()[1]>28, (room,kind,wx,wy)
            atlas.paste(stamp,(x,y))
            layout.setdefault(room,[]).append([wx,wy,w,h,x,y,int(water),round(depth,3),(count*29)%251])
            row_height=max(row_height,h);x+=w+2*PAD
    bottom=y+row_height+PAD
    atlas=atlas.crop((0,0,atlas.width,(bottom+7)//8*8))
    atlas.save(target/"assets/lantern_shimmers.png",optimize=True)
    (target/"lantern_shimmer_layout.gd").write_text("extends RefCounted\n# Generated by tools/etch_reflections.py. Each entry is a world rectangle,\n# an atlas origin, water motion flag, depth, and phase seed.\nconst PATCHES = "+json.dumps(layout,ensure_ascii=False,indent=None).replace(']], "',']],\n\t"')+"\n",encoding="utf-8")
    print(count,"patches,",atlas.size,"atlas",(target/"assets/lantern_shimmers.png").stat().st_size,"bytes")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_assets",type=Path);parser.add_argument("target_game",type=Path)
    args=parser.parse_args()
    build(args.source_assets,args.target_game)
