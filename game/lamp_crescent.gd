extends RefCounted

# The copperworker's saved pattern and the finger on the metal use the
# same seven points. Store the player's offsets, not a screen recording.
const Paper := preload("res://repair_drawer.gd")
const Ink := preload("res://glance_ink.gd")
const COPPER := Rect2(208,178,166,153)
const N := 7
const RADIUS := 14.
const DURATION := .93
var last := Vector2.INF
var origin := Vector2.INF
var stroke := PackedVector2Array()
var moved := false
var reverse := false
var keyboard := false
var age := 0.

func reset() -> void:
	age = 0.
	origin = Vector2.INF
	last = Vector2.INF
	stroke.clear()
	moved = false
	reverse = false
	keyboard = false

func active() -> bool:
	return origin.is_finite()

func sample(p: Vector2) -> void:
	if stroke.is_empty():
		reverse = p.distance_squared_to(Paper.PATCH+Paper.DENT[-1]) < p.distance_squared_to(Paper.PATCH+Paper.DENT[0])
	for i in range(maxi(0,stroke.size()-2),mini(N,stroke.size()+1)):
		var node: Vector2 = Paper.PATCH+Paper.DENT[N-1-i if reverse else i]
		if p.distance_to(node) > RADIUS: continue
		if i == stroke.size(): stroke.append(p)
		elif p.distance_squared_to(node) < stroke[i].distance_squared_to(node): stroke[i] = p

func start(page, p: Vector2, by_key := false) -> void:
	reset()
	origin = p
	last = p
	page.feedback = ""
	page.focus = 1
	keyboard = by_key
	sample(p)

func move(p: Vector2) -> void:
	if p.distance_to(origin)>6.: moved = true
	# A sparse browser motion stream must still be able to follow the bend.
	var steps := clampi(ceili(last.distance_to(p)/3.),1,72)
	for i in range(1,steps+1): sample(last.lerp(p,float(i)/steps))
	last = p

func finish(g, page) -> void:
	var quick: bool = not moved and not keyboard and page.spot_at(origin)==1
	var complete := stroke.size()==N
	if complete and not g.world.has("lamp_tracing"):
		if reverse: stroke.reverse()
		var points := []
		for i in N:
			var off: Vector2 = stroke[i]-Paper.PATCH-Paper.DENT[i]
			points.append(off.round())
		g.world["lamp_tracing"] = points
		g.play_foley(Paper.RUSTLE)
	reset()
	if complete or quick: page.examine(g,1)
	else: page.feedback="一头浅，一头深。顺着凹下去的地方，再摸一遍。"

func tick(g, page, dt: float) -> void:
	age = minf(DURATION,age+dt)
	var u := age / DURATION * (N-1)
	var i := mini(N-2,floori(u))
	move(Paper.PATCH+Paper.DENT[i].lerp(Paper.DENT[i+1],u-i))
	if age>=DURATION: finish(g,page)

func draw(v) -> void:
	for i in [0,N-1]:
		var p: Vector2 = Paper.PATCH+Paper.DENT[i]
		v.Hud.Light.wash(v,p,Vector2(18,18),0,Color("#ffca6c70"))
		Ink.drop(v,p,Color("#fce0aa"),3)
	if stroke.size()>=2:
		v.draw_polyline(stroke,Color("#65341aaf"),6,true)
		v.draw_polyline(stroke,Color("#ffd28c"),3,true)
		v.draw_polyline(stroke,Color("#fff5d7"),1.3,true)
	if not active(): return
	var tip := last if stroke.is_empty() else stroke[-1]
	v.Hud.Light.wash(v,tip,Vector2(26,26),0,Color("#ffcb6666"))
	Ink.drop(v,tip,Color("#fff5cc"),4.5)

static func note(v, g, card: Rect2) -> void:
	if not g.world.has("lamp_tracing"):
		v.draw_texture_rect_region(g.lamp_marks.BACK,card,Rect2(255,350,665,264))
		return
	var scale_: float = minf(card.size.x/197.,card.size.y/78.)
	var pos := card.get_center()
	v.draw_texture_rect(Paper.PAPER,card,false,Color("#f8e8c9"))
	v.draw_set_transform(pos,0,Vector2.ONE*scale_)
	v.draw_texture_rect_region(g.lamp_marks.BACK,Rect2(-92,-33,79,66),Rect2(373,348,333,278))
	var points := PackedVector2Array()
	var recorded: Array = g.world.get("lamp_tracing",[])
	for i in N:
		var off := Vector2.ZERO
		if recorded.size()==N and recorded[i] is Vector2: off=recorded[i].limit_length(RADIUS)
		points.append(Vector2(30,-3)+Paper.DENT[i]+off)
	v.draw_polyline(points,Color("#80593758"),5.,true)
	v.draw_polyline(points,Color("#552d21"),2.2,true)
	v.draw_set_transform(Vector2.ZERO)
