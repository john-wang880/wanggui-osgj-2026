extends RefCounted

# Only a press directly on a working joint can become a two-tap gesture.
# A shaft drag still has the same spring and release as before.
const Ink:=preload("res://glance_ink.gd")
var start:=Vector2.INF
var waiting:=false
var elapsed:=-1.

func reset()->void:
	start=Vector2.INF
	waiting=false
	elapsed=-1.

func goal(h)->Vector2:
	return h.TWIG+h.LEVER if h.latch=="twig" else h.SHORE

func press(g,h,at:Vector2)->bool:
	if elapsed>=0.:return true
	if not waiting:return false
	if at.distance_to(h.canvas(g,goal(h)))<=43.:
		waiting=false
		elapsed=0.
		h.message="顺着枝叉，慢慢拨开。" if h.latch=="twig" else "木托靠过来了。"
		return true
	h.loosen(g)
	return false

func drifted(at:Vector2)->bool:
	if start.distance_squared_to(at)>81.:start=Vector2.INF
	return not start.is_finite()

func rest(h,at:Vector2)->bool:
	if h.latch=="" or drifted(at):return false
	start=Vector2.INF
	h.held=false
	waiting=true
	h.message="点上方的水纹，拨开枝叉。" if h.latch=="twig" else "点岸边的水纹，把木托拉回来。"
	return true

func tick(g,h,dt:float)->void:
	elapsed+=minf(.1,dt)
	var from:Vector2=h.TWIG if h.latch=="twig" else h.ring(g)
	var t:=smoothstep(0.,.58 if h.latch=="twig" else .96,elapsed)
	h.reach(g,from.lerp(goal(h),t))
	if h.latch=="":reset()

func draw(v,g,h)->void:
	var at:Vector2=h.canvas(g,goal(h))
	Ink.Light.wash(v,at,Vector2(47,35),0.,Color("#f6d4874e"))
	Ink.ring(v,at,Ink.HONEY)
	h.Water.ripple(v,at,39.,g.age,Ink.HONEY)
