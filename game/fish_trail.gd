extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Quay:=preload("res://quay_ink.gd")
const POST:="witness_post"
const TRACK:=Rect2(494,489,153,45)
const FIRST:=Vector2(816,813)
const LAST:=Vector2(617,698)
const RUN:=3.1
var last:Dictionary={}
var time:=-1.
var at:=Vector2.ZERO
var angle:=0.

func offered(g)->bool:
	return not last.is_empty() and g.room=="street" and g.local_spots.has(POST) and not g.egret_run.active()

func invite(v,g,p)->void:
	var hot:bool=TRACK.has_point(p.finger) or p.outside(p.finger)
	Ink.action(v,TRACK,"T","跟上它",hot,Quay.CREAM)
	for i in 2:
		var u:=fposmod(p.age*.8+.5*i,1.)
		g.fishing.rings(v,p.OUTLET,6.+u*24.,.94*(1.-u))

func begin(g,p)->void:
	if not offered(g):return
	p.leave(g)
	last=last.duplicate()
	last.size=float(last.size)*.30
	time=0.
	at=FIRST
	angle=2.9
	g.alert("那尾%s还在。点水光或按 T，沿岸跟过去。"%p.NAMES[int(last.kind)],3.1)

func swimming(g)->bool:
	return time>=0. and g.screen=="walk" and offered(g)

func near(g,place:Vector2)->bool:
	return swimming(g) and place.distance_squared_to(at)<26.*26.

func step(g,dt:float)->void:
	if not swimming(g) or g.hero.distance_to(g.fish_pen.FOOT)>335.:
		time=-1.
		return
	time+=dt
	var old:=at
	# Clear the curved bow, then turn in the channel below the post.
	if time<RUN:
		at=FIRST.bezier_interpolate(Vector2(694,859),Vector2(747,691),LAST,time/RUN)
	else:
		var loop:=(time-RUN)*2.1
		at=LAST+Vector2(-sin(loop)*13.,(1.-cos(loop))*3.)
	if old.distance_squared_to(at)>.0001:angle=lerp_angle(angle,(at-old).angle(),1.-exp(-10.*dt))

func draw(v,g,p)->void:
	if not swimming(g):return
	var s:={"at":at,"fish":last,"angle":angle,"speed":104. if time<RUN else 45.}
	p.fish_art(v,s,time,.11)
	p.Sight.wake(v,s,time)
	var dot:=at+Vector2(0,-19.+sin(time*5.)*2.)
	Ink.Light.wash(v,dot,Vector2(27,23),0.,Color("#ffcf66",.48))
	Ink.drop(v,dot,Quay.NIGHT,6.)
	Ink.drop(v,dot,Quay.CREAM,4.)
	if time>=RUN:
		var top:Vector2=g.testimony.PROP.get_center()
		Ink.Light.wash(v,top,Vector2(18,31),0.,Color("#ffe995",.43+.15*sin(time*4.)))
		Ink.drop(v,top-Vector2(0,26),Quay.CREAM,4.)
