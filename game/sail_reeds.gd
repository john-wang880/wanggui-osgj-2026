extends RefCounted

# Seed heads mark three patches of wind between the dye house and the reeds.
# Only a moving boat with a filled sail can lift them clear of the water.
const PATCHES:=[Vector2(368,192),Vector2(505,282),Vector2(664,236)]
const ALL:=7
const RADIUS:=32.
const FIBRE:=Color("#fff3cd")
const GOLD:=Color("#ffcb70")
const HAZE:=preload("res://room_light.gd")
var burst:=-1
var time:=0.

func count_mask(g)->int:
	var n=g.world.get("sail_reeds",0)
	return int(n) if n is int and n>=0 and n<=ALL else 0

func rest()->void:
	burst=-1
	time=0.

func advance(dt:float)->void:
	if burst<0:return
	time+=dt
	if time>2.6:rest()

func lift(g,b,previous:Vector2)->void:
	if not b.sail.raised or b.inside_reach or b.anchored or b.pos==previous:return
	var mask:=count_mask(g)
	if mask==ALL:return
	for i in PATCHES.size():
		if mask & (1<<i):continue
		var seed:Vector2=PATCHES[i]
		if Geometry2D.get_closest_point_to_segment(seed,previous,b.pos).distance_squared_to(seed)>RADIUS*RADIUS:continue
		if b.sail.fullness(b)<.48:return
		mask|=1<<i
		burst=i;time=0.
		g.world["sail_reeds"]=mask
		if mask==ALL:g.fact("sail_reeds")
		b.keep(g)
		return

func caption(g,b)->String:
	if b.inside_reach or not b.sail.raised:return ""
	var mask:=count_mask(g)
	if burst<0:
		if b.sail.from_bow(b)<32.:return ""
		for i in PATCHES.size():
			if mask & (1<<i):continue
			if b.pos.distance_squared_to(PATCHES[i])<75.*75. and b.sail.fullness(b)<.48:
				return "芦花贴着水面。等帆兜住风，再从旁边过去。"
		return ""
	if mask==ALL:return "三处芦花都过了帆顶。回头一看，满船是雪。"
	if mask in [1,2,4]:return "帆一鼓，芦花飞了。那边水上还有两簇。"
	return "两簇了。还有一簇，顺着风找找。"

func drift(v,at:Vector2,w:Vector2,age:float,flying:bool)->void:
	var fibres:=PackedVector2Array()
	var stems:=PackedVector2Array()
	var t:=clampf(age/1.5,0.,1.) if flying else 0.
	var shadow:=PackedVector2Array()
	for j in 8:
		var phase:=j*2.4+at.y*.34
		var r:=7.+(j%4)*3.5
		var p:=at+Vector2(cos(phase)*r,sin(phase)*r*.48)
		var gust:=sin(phase+age*3.)
		p+=w*gust*2.
		if flying:
			p+=w*(t*(58.+7.*j))+Vector2(0,-89.*t+31.*t*t+sin(phase+age*5.)*t*28.)
		var axis:=w.rotated(-.25+sin(phase)*.71+.18*gust)
		var end:=p+axis*(9.+j%4)
		shadow.append(p+Vector2(0,2))
		shadow.append(end+Vector2(0,2))
		stems.append(p-axis*4.)
		stems.append(end)
		for side in [-1,1]:
			for u in 3:
				var base:=p+axis*(u*2.5)
				fibres.append(base)
				fibres.append(base+axis*5.5+axis.orthogonal()*side*(1.92-.48*u))
		fibres.append(end)
		fibres.append(end+axis*2.3)
	v.draw_multiline(shadow,Color("#564a29",.4*(1.-t)),2.,true)
	v.draw_multiline(stems,Color(GOLD,.9*(1.-t)),1.5,true)
	v.draw_multiline(fibres,Color(FIBRE,.88*(1.-t)),1.,true)

func draw(v,g,b,frame:Transform2D)->void:
	if b.inside_reach or not b.sail.raised:return
	var mask:=count_mask(g)
	for i in PATCHES.size():
		var at:Vector2=PATCHES[i]
		var w:Vector2=b.sail.wind(at)
		if mask & (1<<i):
			if burst==i and time<1.5:drift(v,at,w,time,true)
			continue
		var beat:=.5+.5*sin(g.age*2.1+i*2.)
		v.draw_set_transform_matrix(frame*Transform2D(-.1,Vector2(1,.36),0,at))
		v.draw_arc(Vector2.ZERO,18.+beat*9.,.22,2.93,22,Color("#d9f3dcaf"),2.,true)
		v.draw_arc(Vector2.ZERO,28.+beat*6.,3.45,5.65,18,Color("#b1eccd96"),1.5,true)
		v.draw_set_transform_matrix(frame)
		HAZE.wash(v,at,Vector2(35,16),-.1,Color(GOLD,.23+.13*beat))
		drift(v,at,w,g.age,false)
