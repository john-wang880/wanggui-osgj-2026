extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const NIGHT := Color("#0b2527")
const SHOAL := Color("#ffb08a")
var active := false
var finger := Vector2.ZERO
var last := Vector2.INF
var last_heading := INF
var last_speed := INF
var aim := Vector2.INF
var passage := PackedVector2Array()
var coast := PackedVector2Array()
var grounding := false
var stops := false
var astern := false
var probe

func cancel()->void:
	active=false
	passage.clear()
	coast.clear()
	grounding=false
	aim=Vector2.INF

func begin(h,p:Vector2)->void:
	active=true
	finger=p
	follow(h,true)

func pointer(h,e:InputEventMouse,p:Vector2)->bool:
	if not active:return false
	if e is InputEventMouseMotion:
		finger=p
		follow(h,true)
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:cancel()
		elif e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			cancel()
			if Rect2(0,0,960,h.WATER_HEIGHT).has_point(p):h.aim(p)
	return true

func follow(h,force:=false)->void:
	if not active:return
	if not force and last.distance_to(h.pos)<3. and absf(last_heading-h.heading)<.04 and absf(last_speed-h.speed)<2.:return
	last=h.pos
	last_heading=h.heading
	last_speed=h.speed
	aim=h.frame().affine_inverse()*finger
	if aim.distance_to(h.QUAY)<40:aim=h.QUAY
	passage.clear()
	coast.clear()
	grounding=false
	astern=aim.x<h.pos.x-4.
	stops=not h.water(aim)
	if astern or stops:return
	if not probe:probe=h.get_script().new()
	probe.pos=h.pos
	probe.heading=h.heading
	probe.speed=h.speed
	probe.trim=h.trim
	probe.target=aim
	passage.append(probe.pos)
	for i in 280:
		if not probe.advance(.05):
			stops=true
			break
		if not probe.target.is_finite():break
		if passage[-1].distance_to(probe.pos)>7.:passage.append(probe.pos)
	if passage[-1]!=probe.pos:passage.append(probe.pos)
	if stops or probe.target.is_finite() or absf(probe.speed)<1.:return
	# The oar comes out of the water at the ring, not when the boat
	# stops. Keep simulating with no further input on the same hull.
	coast.append(probe.pos)
	for i in 100:
		if not probe.advance(.05):
			grounding=true
			break
		if coast[-1].distance_to(probe.pos)>=4.:coast.append(probe.pos)
		if is_zero_approx(probe.speed):break
	if coast[-1]!=probe.pos:coast.append(probe.pos)

func caption()->String:
	if grounding:return "这儿收桨，余势还会把船送上浅滩。往深水里让一让。"
	if stops:return "这边水浅，船头会擦岸。往敞水处再带一带。"
	if astern:return "松手，往后退半桨。"
	if coast.size()>1:return "实线是行船的弯，虚线是收桨后还要滑的那一段。"
	return "看船头要走的弯。松手行船，右键收回。"

func paint(v)->void:
	var tint:=SHOAL if stops else Ink.GREEN
	if passage.size()>1:
		v.draw_polyline(passage,Color("#082628a0"),2.4,true)
		v.draw_polyline(passage,tint,.87,true)
	var end:Vector2=passage[-1] if stops and not passage.is_empty() else aim
	if not coast.is_empty():
		var trail:=SHOAL if grounding else Ink.HONEY
		var dashes:=coast.slice(0,coast.size()-coast.size()%2)
		if dashes.size()>1:
			v.draw_multiline(dashes,Ink.SHADOW,2.7,true)
			v.draw_multiline(dashes,trail,1.3,true)
		end=coast[-1]
		tint=trail
	Ink.Light.wash(v,end,Vector2(24,18),0.,Color(NIGHT,.83))
	if stops or grounding:
		for sign_ in [-1.,1.]:
			var d:=Vector2(4,sign_*4.)
			v.draw_line(end-d,end+d,SHOAL,1.65,true)
	else:
		Ink.drop(v,end,tint,5.)
	v.draw_arc(aim,8.,0.,TAU,26,Ink.SHADOW,2.6,true)
	v.draw_arc(aim,8.,0.,TAU,26,Ink.GREEN if not coast.is_empty() else tint,1.15,true)

func margins(v)->void:
	Art.mist(v,Rect2(0,0,960,97),Color(NIGHT,.93),Color(NIGHT,0))
	Art.mist(v,Rect2(0,356,960,95),Color(NIGHT,0),NIGHT)

func hud(v,h)->void:
	v.draw_rect(Rect2(0,451,960,89),NIGHT)
	Ink.heading(v,"纸坊水口" if h.pos.x<327 else ("残桥水湾" if h.pos.x<710 else "西渡灯下"),Vector2(111,44),Ink.HONEY)
	Ink.action(v,h.REST,"Esc","接着划" if h.stopped else "歇桨",false,v.CREAM)
	if h.stopped:
		Ink.wash(v,Vector2(480,241),Vector2(336,151))
		Ink.heading(v,"歇一歇桨",Vector2(480,210),Ink.HONEY)
		v.center(Vector2(480,244),"正在重玩，原来的进度会保留。" if v.g.sample_replay else "下回掌舵，还从这段河湾出发。",16,v.CREAM)
		Ink.action(v,h.SAVE,"T","回标题",false,Ink.GREEN)
		Ink.action(v,h.SHEN,"G","交给沈娘",false,Ink.GREEN)
	v.label_text(Vector2(32,465),h.caption(),19,SHOAL if active and (stops or grounding) else v.CREAM,true)
	var help:="松手行船　　右键或 Esc 收回" if active else "按住水面看航线　　↑ ↓ 掌舵　 → 摇桨　 ← 倒桨"
	v.label_text(Vector2(33,507),help,15,Color("#bcd7ce"))
	var ready:bool=h.near_quay() and absf(h.speed)<=17
	var label:="继续掌舵" if h.stopped else ("去船头接缆" if ready else "收桨滑行")
	Ink.action(v,h.HAND,"E" if h.stopped or ready else "R",label,ready,Ink.HONEY)
