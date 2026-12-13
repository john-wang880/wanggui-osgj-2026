extends RefCounted

# A short tap moves the same bowl into place. The player chooses which
# side of the rim should face the light, then taps the foot to set it down.
const WINDOW_LIGHT:=Rect2(4,0,265,75)
const WOOD:=preload("res://assets/tea_wood_tap.wav")
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
enum { NONE, MARK, TURN, BASE, GLASS, PRESS, EXIT }
var start:=Vector2.ZERO
var hand:=Vector2.INF
var hover:=NONE
var elapsed:=-1.
var duration:=0.
var from_angle:=0.
var turn:=0.
var motion:=NONE

func clear()->void:
	hand=Vector2.INF;hover=NONE;motion=NONE;elapsed=-1.

func target(b,p:Vector2)->int:
	if b.CLOSE.has_point(p):return EXIT
	if b.SET.has_point(p):return PRESS
	var gap:float=p.distance_to(b.center)
	if b.center.distance_to(b.RING)>33.:
		if p.distance_to(b.RING)<57. and gap>b.RADIUS:return MARK
		return NONE
	if WINDOW_LIGHT.has_point(p):return GLASS
	if gap>=b.RADIUS-12. and gap<=b.RADIUS+28.:return TURN
	if gap<27. and b.sun.aligned(b):return BASE
	return NONE

func begin(b,p:Vector2)->bool:
	clear()
	var code:=target(b,p)
	if code==BASE:hand=p;return false
	if code not in [MARK,TURN,GLASS]:return false
	start=b.center;from_angle=b.angle
	turn=angle_difference(b.angle,((b.WINDOW if code==GLASS else p)-b.center).angle())
	duration=clampf(start.distance_to(b.RING)/703.,.17,.61) if code==MARK else .12+absf(turn)*.093
	motion=code;elapsed=0.
	return true

func follow(p:Vector2)->void:
	if hand.distance_squared_to(p)>64.:hand=Vector2.INF

func finish(b,g,p:Vector2)->void:
	if hand.distance_squared_to(p)<=64. and target(b,p)==BASE:b.settle(g)
	clear()

func tick(b,g,dt:float)->void:
	if motion==NONE:return
	elapsed=minf(elapsed+minf(dt,.12),duration)
	var t:=smoothstep(0.,duration,elapsed)
	if motion==MARK:
		b.center=start.lerp(b.RING,t)-Vector2(0,9*sin(t*PI))
	else:b.angle=wrapf(from_angle+turn*t,-PI,PI)
	g.renderer.queue_redraw()
	if elapsed>=duration:
		g.play_foley(b.sun.TONE if b.sun.aligned(b) else WOOD)
		clear()
		g.persist()

func imprint(v,b)->void:
	var hot:=hover==MARK
	var tint:=Color("#fff0b6") if hot else Color("#ffdf99bc")
	Light.wash(v,b.RING,Vector2(69,69),0,Color("#ffcb5752") if hot else Color("#ffde7026"))
	for i in 4:
		var a:=i*PI/2.+.18
		v.draw_arc(b.RING,55.,a,a+1.19,24,Color("#46290995"),3.,true)
		v.draw_arc(b.RING,55.,a,a+1.19,24,tint,1.5,true)
		Ink.drop(v,b.RING+Vector2.from_angle(a-.18)*55.,tint,4.4)
	v.draw_arc(b.RING,21.,0,TAU,48,Color("#7e422971"),2.,true)
	v.draw_arc(b.RING-Vector2(.7,1.),21.,0,TAU,48,Color(tint,.47),1.,true)

func shine(v,b)->void:
	if motion!=NONE or b.grip!="":return
	if hover==BASE:
		Ink.ring(v,b.center,Ink.HONEY)
	if b.center.distance_to(b.RING)>33. or b.sun.aligned(b):return
	var at:Vector2=b.WINDOW+Vector2(4,22)
	Light.wash(v,at,Vector2(125,60),0,Color("#ffcf6768"))
	Ink.drop(v,at,Color("#fffbbb"),9.)
	if hover==GLASS:
		Light.wash(v,at,Vector2(108,12),-.17,Color("#fffca9cf"))
		Ink.ring(v,at,Ink.HONEY)
