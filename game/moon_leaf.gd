extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const CHAPTER:="moon_crossing"
const SEED:="blue_sail"
const TITLE:="水底半轮月"
const SPOT:=Vector2(856,256)
const LIGHT:=Rect2(SPOT-Vector2(39,27),Vector2(78,54))
const LABEL:=Rect2(SPOT+Vector2(-71,22),Vector2(137,38))
const GOLD:=Color("#ffdfa0")
const WATER:=Color("#afefdf")
const NIGHT:=Color("#0c2c30")

static func idle(tow)->bool:
	return not (tow.dragging or tow.pulling or tow.settled)

static func pick(g,e:InputEvent)->bool:
	if not idle(g.dusk_lamp.tow):return false
	if e is InputEventKey:
		if not e.pressed or e.echo or e.keycode!=KEY_X:return false
	elif e is InputEventMouseButton:
		if not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
		var at:Vector2=g.renderer.make_input_local(e).position
		if not (LIGHT.has_point(at) or LABEL.has_point(at)):return false
	else:return false
	g.Samples.browse(g)
	g.focus=g.Samples.SEEDS.find(SEED)
	g.Samples.change_start(g)
	g.play_foley(preload("res://assets/water_dip.wav"))
	return true

# A broken silver reflection, paired with the amber lamp already on the river.
static func water(lamp)->void:
	if not idle(lamp.tow):return
	var p:=SPOT+Vector2(0,1.4*sin(lamp.age*1.72))
	var light:=.64+.2*cos(lamp.age*2.3)
	Light.wash(lamp,p,Vector2(54,29),0.,Color("#84f5e7",.39*light))
	for i in 2:
		var t:=fposmod(lamp.age*.48+i*.5,1.)
		lamp.ring(p,20.+t*36.,.66*(1.-t),WATER)
	# Leave a crescent in the water, broken below by reflected threads of light.
	lamp.draw_set_transform(p,-.21,Vector2(1.,.84))
	var lip:=PackedVector2Array()
	for i in 39:
		var t:=i*PI/38.
		lip.append(Vector2(cos(t)*19.,sin(t)*18.-7.))
	var crescent:=lip.duplicate()
	for i in 39:
		var t:=PI-i*PI/38.
		crescent.append(Vector2(cos(t)*18.95,sin(t)*11.4-7.))
	lamp.draw_colored_polygon(crescent,Color("#c9f7e5",light+.12))
	lamp.draw_polyline(lip,Color("#ecffed",light+.14),1.3,true)
	lamp.draw_set_transform(Vector2.ZERO)
	for i in 7:
		var t:=i/7.
		var at:=p+Vector2(sin(i*4.52+lamp.age*1.7)*(13.-6.*t),10.+1.96*i)
		var span:=Vector2((1.-t)*7.+sin(lamp.age*2.+i),0)
		lamp.draw_line(at-span,at+span,Color(WATER,.68*(1.-t)),1.2,true)
	Ink.drop(lamp,p+Vector2(0,-5),Color(GOLD,light+.1),4.)
	var caption:=SPOT+Vector2(0,41)
	Ink.wash(lamp,caption,Vector2(106,30),.65)
	var key:=caption-Vector2(54,0)
	lamp.draw_arc(key,10.,0.,TAU,24,Color(GOLD,.84),1.,true)
	lamp.draw_string(lamp.get_parent().SERIF,key-Vector2(10,-5),"X",HORIZONTAL_ALIGNMENT_CENTER,20,13,GOLD)
	lamp.draw_string(lamp.get_parent().SERIF,caption-Vector2(36,-6),TITLE,HORIZONTAL_ALIGNMENT_LEFT,94,16,Color("#e4f3e5"))

static func cover(v)->void:
	v.draw_rect(Rect2(244,0,716,412),Color("#08273864"))
	var c:=Vector2(633,171)
	for i in 6:
		v.draw_set_transform(c,0.,Vector2(1.,.23))
		var a:=.13+sin(i*9.)*.08
		for t in [0.,PI]:
			v.draw_arc(Vector2.ZERO,122.+i*33,t+a,PI+t-.18,64,Color(WATER,.52-i*.06),3.,true)
	v.draw_set_transform(Vector2.ZERO)
	Light.wash(v,c,Vector2(271,224),0.,Color("#092931d9"))
	var loop:=c-Vector2(0,115)
	v.draw_arc(loop,14.,0.,TAU,44,NIGHT,7.,true)
	v.draw_arc(loop,14.,0.,TAU,44,GOLD,3.2,true)
	for layer in [[Vector2(3,7),111.,Color("#01121698")],[Vector2(0,3),109.,Color("#745431")],[Vector2.ZERO,107.,GOLD],[Vector2.ZERO,104.,Color("#a67239")],[Vector2.ZERO,101.,Color("#eed59e")],[Vector2.ZERO,98.,NIGHT]]:
		v.draw_circle(c+layer[0],layer[1],layer[2],true,-1,true)
	for rad in [95.,63.,56.,23.]:
		v.draw_arc(c,rad,0.,TAU,96,Color(GOLD,.64),1.,true)
	for i in 64:
		var n:=Vector2.UP.rotated(i*TAU/64.)
		v.draw_line(c+n*92.,c+n*(84. if i%4==0 else 89.),GOLD,1.4 if i%4==0 else .9,true)
		if i%16==0:
			v.center(c+n*75.+Vector2(0,6),"北东南西"[i/16],15,GOLD,true)
		elif i%8==0:Ink.drop(v,c+n*75.,WATER,4.)
	for i in 8:
		var n:=Vector2.UP.rotated(i*PI/4.)
		var d:=n.orthogonal()
		var tip:=c+n*(56. if i%2==0 else 42.)
		for sign_ in [-1.,1.]:
			v.draw_colored_polygon(PackedVector2Array([c+d*9.*sign_,tip,c]),Color(WATER,.59 if sign_==1. else .28))
	Light.wash(v,c,Vector2(84,82),0.,Color("#ace2bb68"))
	for i in 2:
		var n:=Vector2.UP.rotated(.62+i*PI)
		var tip:=c+n*70.
		var wing:=n.orthogonal()*9.
		var ink:=Color("#fd754c") if i==0 else WATER
		v.draw_colored_polygon(PackedVector2Array([c-wing,tip,c+wing]),ink)
		v.draw_colored_polygon(PackedVector2Array([c,tip,c+wing]),Color("#fff2c293"))
	v.draw_circle(c,10.,NIGHT,true,-1,true)
	v.draw_circle(c,6.8,GOLD,true,-1,true)
	v.draw_circle(c-Vector2(1,1),3.3,Color("#fff4dd"),true,-1,true)
