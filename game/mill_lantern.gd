extends RefCounted

const Ink := preload("res://glance_ink.gd")
const HIGH := Vector2(1185,563)
const LOW := Vector2(1220,623)
const HAND := Vector2(271,291)
const HANDLE := Rect2(541,479,272,37)
const SOUND := preload("res://assets/lamp_glass.wav")
var at_post := false
var lifting := false
var keyboard := false
var offset := Vector2.ZERO
var hook := Vector2.ZERO
var target := ""

static func available(g)->bool:
	return g.room=="mill" and g.world.get("crew",false) and g.world.lamp and g.world.lit and not g.world.get("rescued",false)

static func post(p:Vector2)->bool:
	return Rect2(1158,546,42,61).has_point(p) or Rect2(1196,606,40,48).has_point(p)

static func paint_posts(v,w:Dictionary)->void:
	var seat:String=w.get("lamp_seat","bag")
	for p in [HIGH,LOW]:
		var leg:Vector2=p-Vector2(13,5)
		v.timber(Vector2(leg.x,649),leg,7)
		v.timber(leg,p-Vector2(0,4),4)
		v.draw_arc(p-Vector2(0,2),3,0.,PI,10,Ink.HONEY,1.7,true)
	if seat!="bag":
		v.g.sight.lamp(v,LOW if seat=="low" else HIGH,27.)
	elif available(v.g) and v.g.Mill.ready(w):
		for p in [HIGH,LOW]:
			Ink.Light.wash(v,p,Vector2(28,27),0.,Color("#ffbc566b"))
			Ink.drop(v,p-Vector2(0,13),Ink.SHADOW,6.)
			Ink.drop(v,p-Vector2(0,13),Ink.HONEY,4.5)

func active(g)->bool:
	return at_post and available(g) and g.look_view=="child_view"

func cancel()->void:
	lifting=false
	keyboard=false
	target=""

func start(g,from:Vector2,keyboard_only:bool)->void:
	hook=g.sight.HOOKS.get(g.world.get("lamp_seat","bag"),HAND)
	offset=from-hook
	lifting=true
	keyboard=keyboard_only
	target=""

func move(g,p:Vector2)->void:
	hook=(p-offset).clamp(Vector2(31,30),Vector2(923,352))
	target=""
	for spot in g.sight.HOOKS:
		var tip:Vector2=g.sight.HOOKS[spot]
		if hook.distance_to(tip)<32:
			target=spot
			hook=tip
			return

func hang(g)->void:
	var to:=target
	cancel()
	if to.is_empty() or not active(g) or to==g.world.get("lamp_seat","bag"):return
	g.Mill.act(g,to)
	g.screen="sightline"
	g.notice_time=0
	g.play_foley(SOUND)

func key(g,k:Key)->bool:
	if not active(g):return false
	if not lifting:
		if k in [KEY_SPACE,KEY_Q]:
			start(g,Vector2.ZERO,true)
			return true
		return false
	if k in [KEY_ESCAPE,KEY_R,KEY_TAB,KEY_Q]:cancel()
	elif keyboard:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:hang(g)
		elif k in [KEY_W,KEY_UP,KEY_LEFT,KEY_A,KEY_S,KEY_DOWN,KEY_D,KEY_RIGHT]:
			target="high" if k in [KEY_W,KEY_UP,KEY_LEFT,KEY_A] else "low"
			hook=g.sight.HOOKS[target]
	return true

func pointer(g,e:InputEventMouse,p:Vector2)->bool:
	if not active(g):return false
	if e is InputEventMouseMotion:
		if lifting and not keyboard:move(g,p)
		return lifting
	if not e is InputEventMouseButton:return false
	if e.button_index==MOUSE_BUTTON_RIGHT and lifting:
		cancel()
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT:return false
	if not e.pressed:
		if lifting and not keyboard:
			move(g,p)
			hang(g)
		return true
	if lifting:
		if keyboard:cancel()
		return true
	var here:Vector2=g.sight.HOOKS.get(g.world.get("lamp_seat","bag"),HAND)
	if Rect2(here-Vector2(36,11),Vector2(72,94)).has_point(p):
		start(g,p,false)
		return true
	return false

func paint(v,g,seat:String,made:bool)->void:
	var here:Vector2=hook if lifting else g.sight.HOOKS.get(seat,HAND)
	if made:
		var strength:=clampf(1.-here.distance_to(g.sight.HOOKS.low)/189.,0.,1.)
		if strength>=.99:g.sight.pool(v,true,true)
		elif strength>0.:
			Ink.Light.wash(v,here+Vector2(-148,178),Vector2(242,95),-.22,Color(1.,.69,.33,strength*.51))
	if lifting:
		for place in g.sight.HOOKS:
			Ink.ring(v,g.sight.HOOKS[place],Ink.GREEN if target==place else Ink.HONEY)
	else:
		Ink.drop(v,here+Vector2(0,-11),Ink.HONEY,6.)
	g.sight.lamp(v,here,76. if here==HAND or lifting else 68.)

func hint(v,g,child:bool)->void:
	if not child or not active(g):return
	var words:="拖动旧灯　或按空格提灯"
	if lifting:
		words="↑ ↓ 选钩　E 挂灯" if keyboard else ("把提环移到钩上" if target=="" else "松手 · 挂稳")
	Ink.wash(v,HANDLE.get_center(),Vector2(170,36),.75)
	v.center(HANDLE.get_center()+Vector2(0,6),words,16,Ink.HONEY if target=="" else Ink.GREEN,true)
