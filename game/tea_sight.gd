extends RefCounted

static var RIVER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tea_sight_bridge.webp")
static var SASH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tea_sight_sash.webp")
const CHIP := preload("res://assets/channel_wood.png")
const SLIDE := preload("res://assets/wood_slide.wav")
const EXIT := Rect2(821, 16, 119, 36)
const DESK_GLASS := Rect2(263, 9, 506, 170)
const PERIOD := 10.4
const LAST_BEND := 14.8
const START_X := 8.
const END_X := 633.
const WIDTH := 319.
const FOCUS_RADIUS := 34.
var sash := START_X
var heading := 0
var grip := -1.
var elapsed := 0.
var saw_curl := -1
var origin := "walk"
var words := ""
var pulse := 0.
var pointed := ""
var asleep := false

func open(g, previous := "walk")->void:
	g.scene_walk.stop()
	origin = previous
	g.screen = "tea_sight"
	sash = clampf(float(g.world.get("tea_sash_x", START_X)), START_X, END_X)
	elapsed = 0.
	saw_curl = -1
	pulse = 0.
	release()
	words = "茶伯说，石嘴常吐出刨花。你看，有一片卷着边。"
	if g.world.drift == "moving" and g.Channel.course(g) == g.Channel.NORTH:
		words = "我刚放的红布木浮，能从这里看见吗？"

func release()->void:
	grip = -1.
	heading = 0

func leave(g)->void:
	release()
	g.world["tea_sash_x"] = sash
	g.screen = origin
	g.persist()

func advance(g, dt:float)->void:
	if g.screen != "tea_sight" or asleep:return
	elapsed += dt
	pulse = maxf(0., pulse - dt)
	sash = clampf(sash + heading * 865. * dt, START_X, END_X)
	g.renderer.queue_redraw()

func time_for(g, kind:String)->float:
	if kind == "curl":return fmod(elapsed, PERIOD) + g.Channel.MOUTH_TIME - .42
	if g.world.drift == "moving" and g.Channel.course(g) == g.Channel.NORTH:
		return g.Channel.duration(g.Channel.NORTH) - g.float_left
	return -1.

func reach(g, t:float)->int:
	if t >= g.Channel.MOUTH_TIME and t < g.Channel.BRIDGE_IN:return 1
	if t >= g.Channel.BRIDGE_OUT and t < LAST_BEND:return 2
	return 0

func position(g, kind:String)->Vector2:
	var t := time_for(g, kind)
	var side := reach(g, t)
	if side == 0:return Vector2.INF
	var p:Vector2
	if side == 1:
		var u := inverse_lerp(g.Channel.MOUTH_TIME, g.Channel.BRIDGE_IN, t)
		p = Vector2(839, 291).lerp(Vector2(567, 347), u) + Vector2(0, 8*sin(u*PI))
	else:
		var u := inverse_lerp(g.Channel.BRIDGE_OUT, LAST_BEND, t)
		p = Vector2(285, 348).lerp(Vector2(31, 388), u) + Vector2(0, -6*sin(u*PI))
	if kind == "curl":p.y += 8.*sin(t*1.7)+7.
	return p + Vector2(0, sin(t*7.)*1.3)

func pane()->Rect2:return Rect2(sash, 0., WIDTH, 471.)

func visible_piece(g, kind:String)->bool:
	var p := position(g, kind)
	return p.is_finite() and not pane().grow(6).has_point(p)

func identify(g, kind:String)->void:
	var side := reach(g, time_for(g, kind))
	var trip := int(g.world.get("float_trip", 0))
	var curl := floori(elapsed / PERIOD)
	if side == 1:
		if kind == "curl":
			saw_curl = curl
			words = "那片刨花卷着边。桥脚另一头，还能认出它吗？"
		else:
			g.world["tea_saw_trip"] = trip
			words = "是我的%s。红布正往桥底去。"%g.Channel.knot_name(g.world.get("float_run_knot", 0))
			g.persist()
	elif (kind == "curl" and saw_curl == curl) or (kind == "float" and g.world.get("tea_saw_trip", -1) == trip):
		if kind == "curl":
			g.fact("tea_window_shaving")
			words = "卷着的木边又翻了出来。它从石嘴这一侧，绕到了桥西。"
		else:
			if not g.notes.has("tea_window_float"):
				g.world["tea_seen_knot"] = g.world.get("float_run_knot", 0)
			g.fact("tea_window_float")
			words = "同一块红布！它出了桥影，还在往西渡漂。"
		g.persist()
	else:words = "只瞧见它出了桥影。它从哪儿来的，我没看见。"
	pointed = kind
	pulse = .84

func point(g, at:Vector2 = Vector2.INF)->void:
	var nearest := FOCUS_RADIUS
	var chosen := ""
	for kind in ["float", "curl"]:
		if not visible_piece(g, kind):continue
		if not at.is_finite():
			chosen = kind
			break
		var distance := at.distance_to(position(g, kind))
		if distance < nearest:
			nearest = distance
			chosen = kind
	if chosen != "":
		identify(g, chosen)
	elif not at.is_finite() or (at.y > 220 and at.y < 447):
		words = "石桥挡住了水面。推一推纸窗，等它从另一头出来。"

func pointer(g, event:InputEventMouse, at:Vector2)->void:
	if asleep:return
	if event is InputEventMouseMotion:
		if grip >= 0.:sash = clampf(at.x-grip, START_X, END_X)
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:return
	if not event.pressed:
		grip = -1.
	elif EXIT.has_point(at):leave(g)
	elif pane().has_point(at):
		grip = at.x-sash
		g.play_foley(SLIDE)
	else:point(g, at)

func key(g, k:Key, pressed:bool)->void:
	if asleep:return
	if k in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]:
		var dir := -1 if k in [KEY_A, KEY_LEFT] else 1
		if pressed:
			heading = dir
			sash = clampf(sash + 44.*dir, START_X, END_X)
		elif heading == dir:heading = 0
	elif pressed:
		if k == KEY_ESCAPE:leave(g)
		elif k in [KEY_E, KEY_SPACE, KEY_ENTER]:point(g)

func report(g)->void:
	if g.notes.has("tea_window_float"):
		g.say("茶伯", "你说那块系着%s的，出了桥影往西去。下回要捞它，得去西渡的拦枝。" % g.Channel.knot_name(g.world.get("tea_seen_knot", 0)))
	elif g.notes.has("tea_window_shaving"):
		g.say("茶伯", "卷边的刨花？我刨凳脚剩下的。水一股脑把它们带走，过了桥就分不清了。", "你若在北渠系根红布，再回来瞧，兴许两头都认得。")

func piece(v,g,kind:String)->void:
	var p := position(g, kind)
	if not p.is_finite():return
	var t := time_for(g, kind)
	v.draw_set_transform(p, 0., Vector2(1,.29))
	v.draw_arc(Vector2(4,10), 22.+sin(t*5.)*2., -.95,1.65,16,Color("#d9d8bbad"),1.6,true)
	v.draw_arc(Vector2(8,9), 30.+sin(t*5.)*2., -.8,1.1,14,Color("#d9d8bb7d"),1.2,true)
	v.draw_set_transform(p,-.10+.12*sin(t*3.),Vector2.ONE)
	if kind == "float":
		v.draw_texture_rect(CHIP,Rect2(-21,-6,44,13),false)
		var end := 17. if g.world.get("float_run_knot",0)==1 else 27.
		g.ribbon.ribbon(v,Vector2(-3,-2),Vector2(end,1),Vector2(3,-4.+sin(t*6.)*2.),2.45)
		g.ribbon.ribbon(v,Vector2(-3,-2),Vector2(12 if end==17. else 1,7),Vector2(-2,2),2.2)
		v.draw_circle(Vector2(-3,-2),3.3,Color("#a84a37"))
	else:
		var curve := PackedVector2Array([Vector2(-15,3),Vector2(-9,4),Vector2(3,3),Vector2(10,0),Vector2(12,-4),Vector2(10,-7),Vector2(6,-6),Vector2(6,-3),Vector2(9,-2)])
		v.draw_polyline(curve,Color("#67513a"),5.5,true)
		v.draw_polyline(curve,Color("#f2d7a2"),3.4,true)
	v.draw_set_transform(Vector2.ZERO)
	if pulse>0. and pointed==kind:
		v.draw_arc(p,25.+(1.-pulse/.84)*9.,.2,2.8,20,Color(Color("#fff1c4"),pulse/.84),1.6,true)
		v.draw_arc(p,25.+(1.-pulse/.84)*9.,3.4,6.,20,Color(Color("#fff1c4"),pulse/.84),1.6,true)

func draw(v,g)->void:
	v.draw_texture_rect(RIVER,Rect2(0,0,960,540),false)
	piece(v,g,"curl")
	piece(v,g,"float")
	var r := pane()
	v.draw_rect(Rect2(r.position+Vector2(7,0),r.size),Color("#30271952"))
	v.draw_texture_rect(SASH,r,false)
	v.draw_rect(Rect2(0,465,960,8),Color("#4d3d2c"))
	v.draw_line(Vector2(0,466),Vector2(960,466),Color("#ac9066"),2.)
	v.draw_rect(EXIT,Color("#25392fe8"))
	v.center(EXIT.get_center()+Vector2(0,6),"Esc　离窗",15,v.CREAM)
	v.rect(0,473,960,67,Color("#29392ff7"))
	v.label_text(Vector2(27,500),words,18,v.CREAM)
	v.label_text(Vector2(28,525),"拖窗扇或按 ← → 推窗　　点水上漂物或按 E 辨认",14,v.DIM)
