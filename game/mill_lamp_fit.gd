extends RefCounted

const LOW:=0
const HIGH:=1
const HAND:=-1
var cursor:=LOW
var placed:=HAND
var comparing:=false
var hint_level:=0
var feedback:=""

# The pivot is the top of the lantern handle. Both wooden feet swing beneath it.
const LOOP:=Vector2(-3,-94)
const FEET:=[Vector2(-83,10),Vector2(85,-9)]
const BACK:=Rect2(825,16,112,35)
var lifting:=false
var keyboard_lift:=false
var carrier:=Vector2.ZERO
var grip_offset:=Vector2.ZERO
var swing:=0.
var hover_lamp:=false

func begin_lift(g,p:Vector2,keyboard:bool)->void:
	carrier=g.renderer.fit_carrier(placed,comparing)
	grip_offset=p-carrier
	lifting=true
	keyboard_lift=keyboard
	swing=0.
	feedback=""

func move_lamp(target:Vector2)->void:
	var next:=target.clamp(Vector2(91,114),Vector2(841,367))
	swing=clampf(swing+(next.x-carrier.x)*.0019,-.25,.25)
	carrier=next

func settle(dt:float)->void:
	swing*=exp(-7.*dt)

func swung(local:Vector2)->Vector2:
	return carrier+LOOP+(local-LOOP).rotated(swing)

func foot_fits(seat:Vector2,foot:Vector2)->bool:
	var d:=swung(foot)-(seat+foot)
	return absf(d.x)<=22 and absf(d.y)<=10

func let_go()->void:
	lifting=false
	keyboard_lift=false
	swing=0.
	hover_lamp=false

func land(g)->void:
	var low:Vector2=g.renderer.LOW_SEAT
	var peg:Vector2=g.renderer.fit_carrier(HIGH,false)+LOOP
	var seat:=HAND
	if (carrier+LOOP).distance_to(peg)<=21:
		seat=HIGH
	elif foot_fits(low,FEET[0]) and foot_fits(low,FEET[1]):
		seat=LOW
	elif carrier.distance_to(low)<73:
		feedback="托底在槽沿上磕了一下。端平些，让两头都贴进浅印。"
	else:
		feedback="我赶紧接住了。悬空的地方搁不住灯托。"
	let_go()
	placed=HAND;comparing=false
	if seat!=HAND:
		cursor=seat;touch(g)

func hits_lamp(g,p:Vector2)->bool:
	var local:Vector2=p-g.renderer.fit_carrier(placed,comparing)
	return Rect2(-41,-100,73,88).has_point(local) or Rect2(-103,-26,230,39).has_point(local)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if lifting and not keyboard_lift:move_lamp(p-grip_offset)
		hover_lamp=not lifting and hits_lamp(g,p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if lifting and not keyboard_lift:move_lamp(p-grip_offset);land(g)
		return
	if BACK.has_point(p):
		let_go();on_key(g,KEY_ESCAPE);return
	if lifting:return
	if hits_lamp(g,p):
		begin_lift(g,p,false);return
	if placed==HAND and (g.renderer.rope_tag().has_point(p) or p.distance_to(g.renderer.BROKEN_HOOK+Vector2(12,7))<31.):
		cursor=LOW;g.mill_rope.open(g)

func lifting_key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:let_go();feedback="我扶住了灯。";return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:land(g);return
	var dir:Vector2={KEY_LEFT:Vector2.LEFT,KEY_A:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_D:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_W:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_S:Vector2.DOWN}.get(k,Vector2.ZERO)
	if dir!=Vector2.ZERO and keyboard_lift:move_lamp(carrier+dir*12)

static func carried(world:Dictionary)->bool:
	return world.get("lamp",false) and world.get("lamp_seat","bag")=="bag"

func open(g)->void:
	if not carried(g.world):return
	let_go()
	cursor=LOW
	hint_level=0
	placed=HAND
	comparing=false
	feedback="木托还在我手上。门框上有只钩，脚边的木头淋得发黑。"
	g.screen="lamp_fit"
	g.moving=false

func on_key(g,k:Key)->void:
	if lifting:lifting_key(g,k);return
	if k==KEY_SPACE:
		begin_lift(g,g.renderer.fit_carrier(placed,comparing)+LOOP,true);return
	if k in [KEY_ESCAPE,KEY_Q]:
		# While inspecting, the lamp never leaves the player's inventory.
		placed=HAND
		comparing=false
		g.screen="walk"
		return
	if k==KEY_H:
		hint_level=mini(3,hint_level+1)
		feedback=g.Hints.CLUES.lamp_fit[hint_level] if hint_level<3 else "A 看低槽，E 放下。再按 E 取回，R 把绳口贴到断钩边。高钩上的灯可以先摘下来。"
		return
	hint_level=0
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		cursor=LOW if k in [KEY_A,KEY_LEFT] else HIGH
		comparing=false
		feedback=""
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		touch(g)
	elif k==KEY_R:
		inspect(g)

func touch(g)->void:
	comparing=false
	if placed==cursor:
		placed=HAND
		feedback="我把木托接回手里。"
		return
	if placed!=HAND:
		feedback="木托还在低槽，得先提起来。" if placed==LOW else "灯还挂在高钩，得先把它摘下来。"
		return
	placed=cursor
	g.play_foley(preload("res://assets/wood_slide.wav") if placed==LOW else preload("res://assets/lamp_glass.wav"))
	if placed==HIGH:
		feedback="墙上亮了。光擦过木梁，脚边的门槽还在暗处。" if g.world.lit else "提梁挂得住。木托下空着，连一处搁脚的地方也没有。"
		return
	feedback="木托落得很稳。光贴着槽缝，一直照到木板下沿。" if g.world.lit else "灯芯还是暗的。托底的两只角，刚好落进那两道浅印。"
	g.fact("lamp_imprint")
	if g.world.lit:g.world["mill_fit_lit"]=true
	g.persist()

func inspect(g)->void:
	comparing=false
	if cursor==HIGH:
		feedback="高钩挑在梁外，底下是空的。"
		return
	if placed==LOW:
		feedback="指肚沿着托边一抹，两头都和木头上的凹印齐平。"
		return
	if placed==HIGH:
		feedback="湿木上浮出两道浅白印，一左一右。"
		return
	g.mill_rope.open(g)

func confirm_rope(g)->void:
	comparing=true
	feedback="绳端贴着断钩，一面起毛，一面正好挨着磨亮的铁口。"
	g.world["mill_fit_rope"]=true
	g.world["iron_examined"]=true
	g.fact("mill_iron")
	g.persist()
