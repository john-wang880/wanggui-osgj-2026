extends RefCounted

# Draw the working end of the hook in the same space as the hit tests.
# No scene props or street actors are needed under this painting.
const Ink := preload("res://glance_ink.gd")
const Light := preload("res://room_light.gd")
const GOLD := Color("#ffe4a4")
const FOAM := Color("#cceae0")
static var WILLOW: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/washed_willow.svg")

static func ripple(v, at: Vector2, width: float, age: float, tint: Color) -> void:
	v.draw_set_transform(at,0,Vector2(1,.34))
	for i in 2:
		var t := fmod(age*.60+i*.5,1.)
		var r := width*(.45+t*.69)
		var c := Color(tint,(1.-t)*.8)
		v.draw_arc(Vector2.ZERO,r,.14,2.41,26,c,2.-t,true)
		v.draw_arc(Vector2.ZERO,r,2.7,3.50,16,c,1.6,true)
	v.draw_set_transform(Vector2.ZERO)

static func water(v,g, box: Rect2) -> void:
	v.draw_texture_rect(g.landing.WATER,Rect2(0,0,960,540),false)
	# Short broken strokes in the downstream reflection.
	var foot := box.get_center()+Vector2(-9,box.size.y*.44)
	var next := Rect2(foot-Vector2(box.size.x*.46,0),Vector2(box.size.x*.92,6))
	var src := Rect2(0,0,box.size.x,11)
	var size: Vector2 = g.landing.FLOAT.get_size()
	for i in 10:
		var t := i / 10.
		next.position.y = foot.y+8+i*6.8
		next.position.x = foot.x-next.size.x*.5 + 6*sin(i*2.+g.age*2.6)
		src.position.y = (1.-(i+1)*.09)*size.y
		src.size = Vector2(size.x,size.y*.078)
		v.draw_texture_rect_region(g.landing.FLOAT,next,src,Color(.65,.84,.88,.27*(1.-t)))
	Light.wash(v,foot,Vector2(225,54),-.04,Color("#0b292881"))
	ripple(v,foot,193,g.age,FOAM)
	v.draw_texture_rect(g.landing.FLOAT,box,false)

static func branch(v, at: Vector2, free: float, age: float, near_post:=false) -> void:
	var scale_:=.81 if near_post else 1.
	var turn:=-.03-free*(.78 if near_post else .34)
	var tilt:=turn+sin(age*1.7)*.017
	var root:=at-Vector2.from_angle(tilt)*31. if near_post else at-Vector2(59,0)
	Light.wash(v,root,Vector2(132,24)*scale_,turn-.05,Color("#12393756"))
	ripple(v,root,117*scale_,age+.48,Color("#83b1a8"))
	v.draw_set_transform(at,tilt,Vector2.ONE*scale_)
	var box := Rect2(-170,-96,288,136)
	v.draw_texture_rect(WILLOW,Rect2(box.position+Vector2(2,7),box.size),false,Color("#2032294c"))
	v.draw_texture_rect(WILLOW,box,false)
	v.draw_set_transform(Vector2.ZERO)

static func tug(v, a: Vector2, b: Vector2, age: float) -> void:
	var dir := a.direction_to(b)
	if a.distance_to(b) < 30: return
	var beads := floori(a.distance_to(b)/19.)
	for i in range(1,beads):
		var p := a.lerp(b,(i+fmod(age*2.,1.))/beads)
		Ink.drop(v,p,Color("#183434d1"),3.5)
		Ink.drop(v,p,GOLD,2.3)
	var head := PackedVector2Array([b-dir*15+dir.orthogonal()*9,b,b-dir*15-dir.orthogonal()*9])
	v.draw_polyline(head,Color("#122d2a"),5,true)
	v.draw_polyline(head,GOLD,2.4,true)

static func draw(v,g,hook) -> void:
	var box: Rect2 = g.landing.float_box(g)
	box.position = hook.canvas(g,box.position+hook.tray_shift(g))
	box.size *= g.zoom_factor
	water(v,g,box)
	var free: bool = g.world.get("landing_branch_free",false)
	var fork: Vector2 = hook.canvas(g,hook.twig(g))
	var ring: Vector2 = hook.canvas(g,hook.ring(g)+hook.tray_shift(g))
	branch(v,fork,1. if free else hook.pull,g.age)
	var focus := ring if free else fork
	var grip: Vector2 = hook.canvas(g,hook.tip)
	if hook.held and hook.latch.is_empty(): ripple(v,grip,34,g.age,FOAM)
	hook.rod(v,g,hook.tip)
	if not hook.latch.is_empty():
		var goal: Vector2 = hook.canvas(g,hook.SHORE if free else hook.TWIG+hook.LEVER)
		if not hook.relay.active:tug(v,focus,goal,g.age)
		if hook.tap.waiting:hook.tap.draw(v,g,hook)
		ripple(v,focus,62,g.age,GOLD)
	else:
		Light.wash(v,focus,Vector2(66,51),0,Color("#ffcf652f"))
		var r := (32. if free else 24.) + sin(g.age*3.1)*3.
		for a in [0.,PI]:
			v.draw_arc(focus,r,a-.94,a+.94,23,Color("#183430ab"),4.4,true)
			v.draw_arc(focus,r,a-.94,a+.94,23,GOLD,1.9,true)
		Ink.drop(v,focus,GOLD,3.2)
	var words: String = hook.message
	if words.is_empty(): words = "把钩尖搭进木托右边的铁环。" if free else "先拨开卡着木托的枝叉。"
	Ink.wash(v,Vector2(347,540),Vector2(800,114),.97)
	v.label_text(Vector2(35,485),words,22,v.Hud.RICE,true)
	v.Hud.underline(v,Vector2(41,497),235)
	hook.relay.draw(v,g,hook)
	if hook.relay.active:
		v.label_text(Vector2(35,522),"握结往左拉，松开换手　·　也能按 ← 收竿　　空格  松钩",15,GOLD)
	elif hook.tap.waiting or hook.tap.elapsed>=0.:
		v.label_text(Vector2(35,522),"空格   松钩",15,GOLD)
	else:
		v.label_text(Vector2(35,522),"轻点铁环，或往岸边拖" if free else "轻点枝叉，或往左上拖",15,GOLD)
		v.label_text(Vector2(212,522),"·　也能用方向键伸钩",15,FOAM)
	v.Hud.tag(v,hook.BACK)
	v.center(hook.BACK.get_center()+Vector2(0,5),"Esc   收钩",15,v.Hud.RICE,true)
