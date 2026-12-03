"""Progress-critical close-ups and props of Blue Print Riverside.
python print_details.py SOURCE_ASSETS DETAIL_OUTPUT [net_knots meal ...]
Reuses the room print inks. All alpha-bearing plates retain source coverage.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageFilter

from print_plates import gray_image, indexed_ink, mix, PIGMENTS, smooth, woodcut


STILLS = ("meal.png","mill_fit.webp","quay_window.png","quay_lamp_seat.png","landing_view.png",
          "lamp_eddy.png","hinge_lock.webp","net_knots.png","return_views.png","swallow_cloth.png")
PROPS = ("lamp_float.png","lamp_body.webp","channel_wood.png","supper_table.webp","rice_bench.webp","newboat.png")
VERMILION = np.asarray([ImageColor.getrgb("#"+v) for v in
        "2a2944 513249 733c44 984838 b7593c cd6a42 dd8552 e6a26d ebc68d f2d9ab".split()],np.float32)


def fill_transparent(image, alpha):
    # Extend the painting about two pixels beyond the cut edge before filtering.
    # Straight-alpha output then keeps antialiased hairline rope and glass edges.
    rgb = np.asarray(image.convert('RGB'),np.float32)
    a = alpha.astype(np.float32)/255
    soft = np.asarray(gray_image(alpha).filter(ImageFilter.GaussianBlur(2)),np.float32)/255
    extended = np.empty_like(rgb)
    for i in range(3):
        premul = gray_image(rgb[...,i]*a).filter(ImageFilter.GaussianBlur(2))
        extended[...,i]=np.asarray(premul,np.float32)/np.maximum(soft,.001)
    rgb=np.where((alpha>90)[...,None],rgb,extended)
    neutral=np.median(rgb[alpha>180],axis=0)
    rgb=np.where((soft>.013)[...,None],rgb,neutral)
    return Image.fromarray(np.clip(rgb,0,255).astype('uint8'))


def detail_image(source,name):
    alpha=np.array(source.getchannel('A')) if 'A' in source.getbands() else None
    ref=source.convert('RGB') if alpha is None else fill_transparent(source,alpha)
    plate=np.asarray(woodcut(ref,name,alpha),np.float32)
    rgb=np.asarray(ref,np.float32)
    r,g,b=rgb.transpose(2,0,1)
    lum=.257*r+.598*g+.145*b
    yy,xx=np.ogrid[:ref.height,:ref.width]
    x=(xx+.5)/ref.width
    y=(yy+.5)/ref.height
    def oval(cx,cy,rx,ry):
        return 1-smooth(.21,1.0,((x-cx)/rx)**2+((y-cy)/ry)**2)
    warm=smooth(6,33,r-g)*smooth(14,47,r-b)
    tone=np.clip(lum*1.03+6,0,251)

    if name=='net_knots':
        # Hemp is yellow (R-G about G-B); the two loose repair ends are red.
        # Restrict this ink to the damaged knot in the right hand third.
        repair = smooth(3,19,r+b-2*g)*smooth(11,32,r-g)*smooth(.73,.80,x)
        plate=mix(plate,indexed_ink(VERMILION,np.clip(lum*.90+46,45,182)),repair*.97)
        hemp=smooth(6,36,g-b)*smooth(8,39,r-g)
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],tone+6),hemp*.21*(1-repair))
    elif name=='swallow_cloth':
        # Indigo cloth, reserve-printed birds and continuous branch. Preserve
        # the white weave and the fine tips of the two wings at reduced size.
        reserve=smooth(86,174,lum)*(1-smooth(4,42,b-r))
        deep=smooth(12,68,b-r)*(1-smooth(80,158,lum))
        plate=mix(plate,indexed_ink(PIGMENTS['indigo'],np.clip(lum*.87+7,0,130)),deep*.72)
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],np.clip(tone*.56+113,155,245)),reserve*.87)
    elif name=='meal':
        lantern=oval(.790,.553,.081,.190)
        plate=mix(plate,indexed_ink(PIGMENTS['amber'],np.minimum(250,tone+40)),
                  lantern*warm*.96)
        table=oval(.708,.679,.29,.157)
        plate=mix(plate,indexed_ink(PIGMENTS['amber'],np.minimum(246,tone+11)),warm*table*.49)
        faces=np.maximum.reduce([oval(.458,.318,.095,.122),oval(.672,.169,.083,.121),
                                 oval(.888,.333,.073,.132)])
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],np.minimum(250,tone+19)),faces*warm*.66)
        jacket=oval(.687,.414,.148,.218)*smooth(6,28,r+b-2*g)*smooth(7,49,r-g)
        plate=mix(plate,indexed_ink(VERMILION,tone),jacket*.56)
    elif name in ('lamp_eddy','quay_window'):
        # The open water must stay quiet enough to notice the game-drawn object.
        water=oval(.57,.57,.61,.45)*smooth(-19,15,g-r)
        plate=mix(plate,indexed_ink(PIGMENTS['water'],np.clip(tone*.87+9,28,195)),water*.58)
    elif name=='quay_lamp_seat':
        # This is the independent brass lantern painted on the moored boat.
        # The player's unlit carried lamp is a separate transparent plate.
        wick=oval(.745,.408,.080,.164)
        plate=mix(plate,indexed_ink(PIGMENTS['amber'],np.minimum(251,tone+34)),wick*warm*.92)
        wood=oval(.29,.62,.30,.38)
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],tone),wood*warm*.25)
    elif name=='landing_view':
        coat=oval(.138,.890,.168,.230)*smooth(11,42,r-g)
        plate=mix(plate,indexed_ink(VERMILION,tone+4),coat*.81)
    elif name=='hinge_lock':
        panel=smooth(.49,.55,x)*warm
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],tone+8),panel*.45)
    elif name in ('lamp_float','lamp_body'):
        # Keep the unlit glass visibly cool and the wick-shaped dark silhouette.
        # The light patch and flame are painted in Godot only when lit.
        glass=(oval(.466,.444,.132,.232) if name=='lamp_float' else
               oval(.505,.531,.363,.296))
        smoky_tone=np.clip(tone*.73+2,16,148)
        shade=mix(indexed_ink(PIGMENTS['indigo'],smoky_tone),
                  indexed_ink(PIGMENTS['wood'],smoky_tone),np.full(lum.shape,.27,np.float32))
        plate=mix(plate,shade,glass*(1-smooth(190,238,lum))*.92)
    elif name in ('channel_wood','rice_bench','supper_table','newboat'):
        plate=mix(plate,indexed_ink(PIGMENTS['wood'],tone+9),warm*.40)
        if name=='supper_table':
            greens=smooth(3,34,g-r)*smooth(18,64,g-b)
            plate=mix(plate,indexed_ink(PIGMENTS['water'],tone+6),greens*.62)
    out=Image.fromarray(np.clip(plate,0,255).astype('uint8'))
    if alpha is not None:
        out.putalpha(Image.fromarray(alpha))
    return out


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('output',type=Path)
    parser.add_argument('stems',nargs='*')
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    for filename in STILLS+PROPS:
        name=Path(filename).stem
        if args.stems and name not in args.stems:continue
        src=args.source/filename
        dst=args.output/filename
        if src.resolve()==dst.resolve():raise ValueError("Use a separate output directory.")
        with Image.open(src) as im:
            printed=detail_image(im,name)
        if dst.suffix=='.webp':printed.save(dst,method=6,quality=96,alpha_quality=100,exact=True)
        else:printed.save(dst,compress_level=6)
        print(filename,printed.size,printed.mode,dst.stat().st_size,flush=True)


if __name__=='__main__':
    main()
