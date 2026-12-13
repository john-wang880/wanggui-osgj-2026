extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Quay:=preload("res://quay_ink.gd")
const ACTION:=Rect2(363,494,163,39)
const STONE:=Rect2(659,366,90,45)
const SEAT:=Vector2(674,387)
const REED:=Color("#bb8951")
const SHADE:=Color("#4f341f")
const SUN:=Color("#f5cf86")

var up:=false

func hot(p:Vector2)->bool:
	return ACTION.has_point(p) or STONE.has_point(p)

# A fork wedged between the flags lifts the rod when the fish pulls.
# The player's grip is independent and may stay down through the run.
func yields_to_fish(f)->bool:
	return up and f.running()

func toggle(g,f)->void:
	up=not up
	f.words="搁上竹叉了。鱼冲出去，它会帮我松线。" if up else "竹叉放回石阶了。这回我自己收放。"
	g.play_foley(preload("res://assets/tea_wood_tap.wav"))

static func joint(v,a:Vector2,b:Vector2,width:float)->void:
	var n:=a.direction_to(b).orthogonal()
	v.draw_line(a,b,SHADE,width+1.9,true)
	v.draw_line(a,b,REED,width,true)
	v.draw_line(a+n*.9,b+n*.9,SUN,.95,true)

func draw(v,f)->void:
	var ready:bool=f.phase==f.Phase.READY
	if not up and not ready:return
	var heel:=SEAT if up else Vector2(731,390)
	var fork:=Vector2(652,399)
	if up:
		fork=f.GRASP.bezier_interpolate(f.GRASP+Vector2(-53,-28),f.GRASP+Vector2(-126,-95),f.rod_tip(),.37)
		fork+=Vector2(0,5)
	Ink.Light.wash(v,heel+Vector2(3,2),Vector2(31,7),-.09,Color("#261810c9"))
	var length:=heel.distance_to(fork)
	var d:Vector2=heel.direction_to(fork)
	var n:Vector2=d.orthogonal()
	if not up:v.draw_line(heel+Vector2(4,3),fork+Vector2(3,3),Color("#41281599"),6.,true)
	joint(v,heel,fork,4.4)
	for side:float in [-1.,1.]:
		joint(v,fork,fork+(d+n*side*.67)*(13 if up else 9),3.2)
	for i in 3:
		var here:Vector2=heel+d*(.19+i*.31)*length
		v.draw_line(here-n*3.,here+n*3.,SHADE,2.8,true)
		v.draw_line(here-n*3.+d,here+n*3.+d,SUN,1.,true)
	var wrap:=fork-d*8.
	for i in 4:
		var here:=wrap-d*1.7*i
		v.draw_line(here-n*4.,here+n*4.+d,Color("#8b3824") if i%2 else Color("#f98551"),1.9,true)
	if ready and not f.resting:
		var mark:=SEAT if up else heel.lerp(fork,.5)
		if hot(f.hover):Ink.ring(v,mark,Quay.CREAM)
		Ink.drop(v,mark,Quay.NIGHT,6.)
		Ink.drop(v,mark,Quay.GOLD,4.)

func guide(v,f)->void:
	Ink.action(v,ACTION,"F","收起竹叉" if up else "竹叉托竿",hot(f.hover),Quay.GOLD if up else Quay.BLUE)
