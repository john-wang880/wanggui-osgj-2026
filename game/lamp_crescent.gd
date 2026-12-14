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
const PASS_TIME:=1.32
var glint:=-1.
var from_right:=false

func reset() -> void:
	glint=-1.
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
	var missed:=not keyboard and moved and not complete
	var began_right:=origin.distance_squared_to(Paper.PATCH+Paper.DENT[-1])<origin.distance_squared_to(Paper.PATCH+Paper.DENT[0])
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
	else:
		if missed:
			glint=0.
			from_right=began_right
		page.feedback="一头浅，一头深。顺着凹下去的地方，再摸一遍。"

# The highlight is only reflected light. It must never sample a player's
# stroke or add points to the drawing that will go into the journal.
func shine(dt:float)->void:
	glint+=minf(.12,dt)
	if glint>=PASS_TIME*2.:glint=-1.

func on_dent(t:float)->Vector2:
	var u:=clampf(1.-t if from_right else t,0.,1.)*(N-1)
	var i:=mini(floori(u),N-2)
	return Paper.PATCH+Paper.DENT[i].lerp(Paper.DENT[i+1],u-i)

func light_crease(v)->void:
	var t:=fmod(glint,PASS_TIME)/PASS_TIME
	var amount:=smoothstep(.03,.87,t)
	var intensity:=smoothstep(0.,.09,t)*(1.-smoothstep(.75,1.,t))
	var at:=on_dent(amount)
	Ink.Light.wash(v,at,Vector2(28,22),-.35,Color(1.,.58,.19,intensity*.55))
	var tail:=PackedVector2Array()
	for i in 8:tail.append(on_dent(amount-.041*(7-i)))
	if amount>.002:
		v.draw_polyline(tail,Color(1.,.74,.33,intensity*.48),4.5,true)
		v.draw_polyline(tail,Color(1.,.95,.76,intensity*.93),1.55,true)
	Ink.drop(v,at,Color(1.,.97,.78,intensity),5.)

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
	if g.world.get("crescent_side","") in ["left","right"]:
		var left:bool=g.world.crescent_side=="left"
		var red:=Color("#b02e24")
		var ochre:=Color("#79511a")
		v.draw_polyline(points.slice(0,4),ochre if left else red,2.5,true)
		v.draw_polyline(points.slice(3),red if left else ochre,2.5,true)
		v.draw_circle(points[3],2.3,Color("#754124"),true,-1,true)
	else:v.draw_polyline(points,Color("#552d21"),2.2,true)
	v.draw_set_transform(Vector2.ZERO)
