extends RefCounted
# The hinge, rim and binding are in the coordinates of the inspection painting.
const Study := preload("res://lantern_study.gd")
const Light := preload("res://room_light.gd")
const HINGE := Vector2(180,411)
const RING := Vector2(795,322)
const CORD := Vector2(623,369)
const NICK := Vector2(807,344)
const RISE := 91.
const FOLLOW := Rect2(344,468,266,61)
var height := 0.
var grip := false
var keyboard := false
var raised := false
var start := 0.

func available(g) -> bool:
	var method: String = g.world.get("landing_method","")
	return g.world.lamp and method in ["hook","scoop"] and g.notes.has("dock_"+method)

func note(g) -> String:
	return "tray_scratch" if g.world.get("landing_method","")=="hook" else "tray_thread"

func busy() -> bool:
	return grip or keyboard or height>0

func reset() -> void:
	grip=false
	keyboard=false
	raised=false
	height=0.

func pose() -> Transform2D:
	var angle := -.15 * height
	return Transform2D(angle, HINGE-HINGE.rotated(angle))

func spot(g) -> Vector2:
	return pose()*NICK if note(g)=="tray_scratch" else pose()*CORD+Vector2(0,36)

func tick(g,dt:float) -> void:
	if not g.renderer.inspecting_hand_lamp():
		reset()
		return
	if grip:return
	var last := height
	height=move_toward(height,1. if keyboard or raised else 0.,dt*(1.6 if keyboard else 4.8))
	if keyboard and height==1.:raised=true
	if height!=last:g.renderer.queue_redraw()

func examine(g) -> void:
	var id:=note(g)
	if not g.notes.has(id):
		g.fact(id)
		g.play_foley(g.landing.METAL if id=="tray_scratch" else g.landing.SPLASH)
		g.persist()

func lower() -> void:
	grip=false
	keyboard=false
	raised=false

func action(g) -> void:
	if g.notes.has(note(g)):lower()
	else:examine(g)

func follow(g) -> void:
	reset()
	g.guide_from_note(note(g),"去比一比")

func control(g,e:InputEvent) -> bool:
	if not available(g):return false
	if e is InputEventMouseMotion:
		if grip:
			height=clampf((start-g.renderer.make_input_local(e).position.y)/RISE,0.,1.)
			g.renderer.queue_redraw()
		return busy()
	if e is InputEventMouseButton:
		if e.button_index!=MOUSE_BUTTON_LEFT:return busy()
		var at: Vector2 = g.renderer.make_input_local(e).position
		if grip and not e.pressed:
			height=clampf((start-at.y)/RISE,0.,1.)
			grip=false
			raised=height>=.73
		elif e.pressed and not keyboard:
			if busy() and Study.EXIT.has_point(at):
				reset()
			elif raised and (at.distance_to(spot(g))<40 or Study.ACTION.has_point(at)):
				action(g)
			elif raised and g.notes.has(note(g)) and FOLLOW.has_point(at):
				follow(g)
			elif at.distance_to(pose()*RING)<58:
				start=at.y+height*RISE
				grip=true
			else:return busy()
		else:return busy()
	elif e is InputEventKey:
		var k: Key = e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if e.echo:return busy() or k==KEY_L
		if k==KEY_L and not grip:
			if e.pressed:
				if raised:lower()
				else:keyboard=true
			elif keyboard:
				keyboard=false
				raised=height>=.73
		elif busy() and e.pressed:
			if k==KEY_ESCAPE:reset()
			elif raised and not grip and k in [KEY_E,KEY_SPACE,KEY_ENTER]:
				action(g)
			elif raised and not grip and k==KEY_O and g.notes.has(note(g)):
				follow(g)
		else:return busy()
	else:return false
	g.renderer.queue_redraw()
	return true

func invite(v,g) -> void:
	var ink:Color=Study.MINT if g.notes.has(note(g)) else Study.GOLD
	Light.wash(v,RING,Vector2(42,22),0,Color("#11221bc9"))
	for y in [0,7]:
		var p:=RING+Vector2(2,y)
		v.draw_polyline(PackedVector2Array([p+Vector2(-8,1),p+Vector2(0,-4),p+Vector2(8,1)]),ink,2,true)
	v.label_text(Vector2(38,506),"← →   换一处        上提铁环   /   按住 L",17,v.MINT)

func draw(v,g) -> void:
	var hook:=note(g)=="tray_scratch"
	var seen:bool=g.notes.has(note(g))
	var where:=spot(g)
	var alpha:=smoothstep(.23,.82,height)
	if hook:
		for off in [-5.,4.]:
			var p:=where+Vector2(off,-.14*off)
			v.draw_line(p-Vector2(4,7),p+Vector2(4,7),Color("#271816",alpha),4,true)
			v.draw_line(p-Vector2(3,7),p+Vector2(5,7),Color("#fff8d6",alpha),2,true)
	else:
		var p:=pose()*CORD
		var thread:=PackedVector2Array([p,p+Vector2(-3,14),p+Vector2(3,23),where,where+Vector2(-4,12),where+Vector2(0,21)])
		v.draw_polyline(thread,Color("#380f13",alpha),6,true)
		v.draw_polyline(thread,Color("#e8563b",alpha),3.5,true)
		for i in 5:
			var q:Vector2=thread[i].lerp(thread[i+1],.6)
			v.draw_line(q-Vector2(1,-2),q+Vector2(1,-2),Color("#ffb584",alpha),1.6,true)
		v.draw_circle(thread[5],3.,Color(Study.MINT,alpha),true,-1,true)
	Study.caption(v,Study.EXIT,"Esc   放下")
	if grip or not raised:
		if grip or keyboard: v.label_text(Vector2(38,458),"再往上提一点……" if height<.73 else "松手吧，木托搁稳了。",22,Study.CREAM,true)
		return
	var tint:=Study.MINT if seen else Study.GOLD
	Light.wash(v,where,Vector2(68,56),0.,Color(tint,.18))
	for side in [0.,PI]:v.draw_arc(where,22.,side-.9,side+.9,18,tint,2,true)
	var words:="铁环里侧，两道银白的印子。长钩的尖儿有多宽？" if hook else "两股线拧在一起。沈娘网边也有这么一星红……"
	if not seen:words="水一退，铁环里侧闪了一下。" if hook else "这截线还在往下滴水。"
	v.label_text(Vector2(38,458),words,22,Study.CREAM,true)
	if seen:
		Study.caption(v,FOLLOW,"O    去借用台看看" if hook else "O    去棚屋看看",true)
		v.label_text(Vector2(38,506),"已记在手记里",17,Study.MINT)
	Study.caption(v,Study.ACTION,"E    放下" if seen else ("E    看亮痕" if hook else "E    捻红线"),true)
