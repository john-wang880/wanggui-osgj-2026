extends RefCounted

# A second pair of hands can stop the pole sliding back between strokes.
# Only the recovered lamp belongs to the save. The grip is temporary.
const Ink:=preload("res://glance_ink.gd")
const BUTTON:=Rect2(665,459,234,43)
const HALF:=.45
const STEP:=177.
const RED:=Color("#ff785f")
const GOLD:=Color("#ffe29a")
const SCRAPE:=preload("res://assets/hemp_smooth.wav")
var active:=false
var second:=false
var grasp:=Vector2.INF
var start:=0.

func reset()->void:
	active=false
	second=false
	grasp=Vector2.INF
	start=0.

func offered(g,h)->bool:
	return h.latch=="ring" and h.pull==0. and h.tap.elapsed<0. and g.mother_walk.hand.joined(g)

func limit()->float:
	return HALF*2. if second else HALF

# Project the centre line of the bamboo, not the iron tip, through rod.paint.
func grip(g,h)->Vector2:
	var a:Vector2=h.canvas(g,h.butt(g,h.tip))
	var b:Vector2=h.canvas(g,h.tip)
	var slope:float=(b-a).angle()-(h.POINT-h.GRIP).angle()+Vector2(246,-297).angle()
	var x:float=329.-(h.pull-(HALF if second else 0.))*STEP/HALF
	return Vector2(x,a.y+(x-a.x)*tan(slope))

func handoff(g,h)->void:
	grasp=Vector2.INF
	if not second and h.pull>=HALF-.0001:
		second=true
		g.play_foley(g.landing.WOOD)
		h.message="娘稳住了。换手，再收一节。"
	else:
		h.message="娘托着钩竿。握住绳结，往岸上收。"

func pull(g,h,to:float)->void:
	var amount:=clampf(to,h.pull,limit())
	if amount<=h.pull:return
	var origin:Vector2=h.ring(g)
	# A little travel beyond the catch keeps a float-to-pixel round trip
	# from stopping just shy of the landing threshold.
	h.reach(g,origin.lerp(h.SHORE,.901 if amount>=.90 else amount))

func input(g,h,e:InputEvent)->bool:
	var key:Key=KEY_NONE
	if e is InputEventKey and e.pressed:key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
	var click:bool=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	var at:Vector2=g.renderer.make_input_local(e).position if e is InputEventMouse else Vector2.ZERO
	if not active:
		if not offered(g,h):return false
		if not ((key==KEY_U and not e.echo) or (click and e.pressed and BUTTON.has_point(at))):return false
		h.tap.reset()
		h.held=false
		active=true
		h.message="娘接住钩竿。「你攥红结，往左拉。」"
		g.play_foley(SCRAPE)
		return true
	if key in [KEY_ESCAPE,KEY_SPACE,KEY_Q,KEY_N]:return false
	if key in [KEY_LEFT,KEY_A]:
		if not grasp.is_finite():
			pull(g,h,h.pull+.08)
			if active and h.pull>=limit()-.0001:handoff(g,h)
	elif click and e.pressed:
		if at.distance_to(grip(g,h))<=48.:
			grasp=at
			start=h.pull
			g.play_foley(SCRAPE)
		else:h.message="攥住竹竿上的结，往左收。"
	elif grasp.is_finite() and (e is InputEventMouseMotion or click):
		pull(g,h,start+(grasp.x-at.x)*HALF/STEP)
		if active and click:handoff(g,h)
	return true

func draw(v,g,h)->void:
	if not active:
		if offered(g,h):
			Ink.wash(v,BUTTON.get_center(),Vector2(167,45))
			Ink.action(v,BUTTON,"U","请娘帮我稳住钩竿",false,Ink.HONEY)
		return
	var p:=grip(g,h)
	var dye:=GOLD if second else RED
	var a:Vector2=h.canvas(g,h.butt(g,h.tip))
	var axis:=a.direction_to(p)
	Ink.Light.wash(v,p,Vector2(66,46),0.,Color(dye,.23))
	v.draw_set_transform(p,axis.angle())
	# Cord wraps narrow with the pole as the leading end comes ashore.
	var radius:=clampf(a.distance_to(h.canvas(g,h.tip))*.014,6.,12.)
	for i in 7:
		var skew:=1.6 if i<3 else -1.6
		var end:=Vector2(-13+i*4.5+skew,-radius)
		var tail:=Vector2(end.x-skew*2,radius)
		v.draw_line(end,tail,Color("#49251b"),6,true)
		v.draw_line(end,tail,dye.darkened(.46),4,true)
		v.draw_line(end.lerp(tail,.11),end.lerp(tail,.68),dye,2.4,true)
		v.draw_line(end.lerp(tail,.26),end.lerp(tail,.36),Color("#ffe6a0"),1.7,true)
	for side in [-1,1]:
		var loop:=PackedVector2Array()
		for i in 17:
			var t:=float(i)/16.
			loop.append(Vector2(side*18*sin(t*PI),radius+16*sin(t*PI)+5*sin(t*TAU)))
		v.draw_polyline(loop,Color("#50241c"),4.,true)
		v.draw_polyline(loop,dye,2.,true)
	v.draw_circle(Vector2(0,radius+1),4.,GOLD,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)
	Ink.ring(v,p,dye)
	if not second and h.pull>=HALF-.0001:
		Ink.wash(v,p-Vector2(0,59),Vector2(72,25))
		v.center(p-Vector2(0,54),"松手",17,GOLD,true)
	else:
		var target:=p-Vector2(115,35)
		Ink.wash(v,target+Vector2(42,0),Vector2(78,22),.65)
		h.Water.tug(v,p-Vector2(29,35),target,g.age)
