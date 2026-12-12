extends RefCounted
# The overview and the close-up share the coordinates of the painted net.
const Ink := preload("res://glance_ink.gd")
const Chart := preload("res://town_chart_art.gd")
const Light := preload("res://room_light.gd")
const GLIDE := preload("res://assets/hemp_smooth.wav")
const CATCH := preload("res://assets/hemp_rough.wav")
const SCREEN := Rect2(0,0,960,540)
const EXIT := Rect2(807,19,133,49)
const ZOOM := Rect2(232,480,150,46)
const FEEL := Rect2(757,480,180,46)
const PULL := Rect2(425,480,265,46)
const INK := Color("#071d22")
const PAPER := Color("#fff0ce")
const TAILS := [Vector2(1376,636),Vector2(1442,584)]
const CENTRE := Vector2(1317,492)

var finger := -1
var held := false
var pressing := false
var distance := 0.
var matched := 0

func release() -> void:
	finger=-1
	held=false
	pressing=false
	distance=0.

func reset() -> void:
	release()
	matched=0

func crop(g) -> Rect2:
	if not g.shed_zoom:return Rect2(0,118,1536,864)
	var joint:Vector2=g.Map.Shed.JOINTS[g.shed_joint]
	return Rect2(clampf(joint.x-416,0,704),338,832,468)

func at(g,p:Vector2) -> Vector2:
	var box:=crop(g)
	return (p-box.position)*SCREEN.size/box.size

func comparing(g) -> bool:
	return g.shed_zoom and g.shed_joint==2 and g.notes.has("tray_thread") and g.notes.has("shed_patch")

func can_ask(g) -> bool:
	return comparing(g) and g.notes.has("thread_join") and not g.world.get("crew",false)

func begin(g,side:int,by_key:bool) -> void:
	if matched & (1<<side):return
	finger=side
	held=by_key
	distance=0.
	g.play_foley(GLIDE)

func arrive(g) -> void:
	matched|=1<<finger
	release()
	g.play_foley(CATCH)
	if matched==3 and not g.notes.has("thread_join"):
		g.fact("thread_join")
		g.persist()

func tick(g,dt:float) -> void:
	distance=minf(1.,distance+dt*1.32)
	if distance>=1.:arrive(g)
	g.renderer.queue_redraw()

func pull_to(g,p:Vector2) -> void:
	var start:=at(g,TAILS[finger])
	var line:=at(g,CENTRE)-start
	var t:=clampf((p-start).dot(line)/line.length_squared(),0.,1.)
	if p.distance_to(start+t*line)>39.:
		release()
		return
	distance=t
	if t>=.87:arrive(g)

func click(g,p:Vector2) -> void:
	if EXIT.has_point(p):g.Map.Shed.bench_key(g,KEY_ESCAPE)
	elif ZOOM.has_point(p):g.Map.Shed.bench_key(g,KEY_R)
	elif FEEL.has_point(p):g.Map.Shed.bench_key(g,KEY_E)
	elif can_ask(g) and PULL.has_point(p):g.guide_from_note("thread_join","去问沈娘")
	elif comparing(g) and not g.notes.has("thread_join"):
		if PULL.has_point(p):
			begin(g,0 if matched&1==0 else 1,true)
			pressing=true
			return
		for side in 2:
			if p.distance_to(at(g,TAILS[side]))<40:
				begin(g,side,false)
				return
		if p.distance_to(at(g,g.Map.Shed.JOINTS[2]))<81:g.Map.Shed.bench_key(g,KEY_E)
	else:
		for i in 3:
			if p.distance_to(at(g,g.Map.Shed.JOINTS[i]))<(88 if g.shed_zoom else 72):
				g.shed_joint=i
				g.Map.Shed.bench_key(g,KEY_E)
				return

func control(g,e:InputEvent) -> bool:
	if e is InputEventMouseMotion:
		if finger<0 or held:return true
		pull_to(g,g.renderer.make_input_local(e).position)
	elif e is InputEventMouseButton:
		if e.button_index!=MOUSE_BUTTON_LEFT:return true
		if held:
			if not pressing or e.pressed:return true
			release()
			g.renderer.queue_redraw()
			return true
		var p:Vector2=g.renderer.make_input_local(e).position
		if e.pressed:click(g,p)
		elif finger>=0:
			pull_to(g,p)
			release()
	elif e is InputEventKey:
		var key:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if key==KEY_L and comparing(g) and not g.notes.has("thread_join"):
			if e.echo:return true
			if e.pressed and finger<0:begin(g,0 if matched&1==0 else 1,true)
			elif not e.pressed and held and not pressing:release()
		elif key==KEY_O and can_ask(g) and e.pressed and not e.echo:g.guide_from_note("thread_join","去问沈娘")
		else:return false
	else:return false
	g.renderer.queue_redraw()
	return true

func trace_ends(v,g) -> void:
	for side in 2:
		var p:=at(g,TAILS[side])
		var end:=at(g,CENTRE)
		var done:bool=(matched&(1<<side))!=0 or g.notes.has("thread_join")
		var tip:=p.lerp(end,1. if done else (distance if finger==side else 0.))
		if done or finger==side:
			var curve:=PackedVector2Array([p])
			var tail:=1. if done else distance
			var bend:=Vector2(-9,-3) if side==0 else Vector2(-10,4)
			for i in range(1,13):
				var t:=tail*i/12.
				curve.append(p.lerp(end,t)+bend*4*t*(1.-t))
			tip=curve[-1]
			v.draw_polyline(curve,Color(INK,.5),4,true)
			v.draw_polyline(curve,Ink.GREEN if done else Ink.HONEY,1.6,true)
		if not done:Ink.ring(v,tip,Ink.HONEY)
		else:Ink.drop(v,p,Ink.GREEN,7)

func message(g) -> String:
	if comparing(g):
		if g.notes.has("thread_join"):return "两股，往左捻。和托底那一截一样……兴许是收网时蹭上的。"
		if finger>=0:return "捏着线头，沿红线往结心捻。"
		if matched!=0:return "这头往左捻。再摸摸另一头。"
		return "补过的网眼！捏住两截红线头，挨个儿往结心捻。"
	if not g.shed_line.is_empty():return g.shed_line
	if g.notes.has("tray_thread"):return "木托底下那截红线，会是从这张网里带上来的吗？"
	return "老绳上有个结，颜色和旁边的不大一样。"

func draw(v,g) -> void:
	v.draw_texture_rect_region(g.Map.Shed.KNOTS,SCREEN,crop(g))
	Chart.mist(v,Rect2(0,0,960,169),INK,Color(INK,0))
	Chart.mist(v,Rect2(0,303,960,157),Color(INK,0),INK)
	v.draw_rect(Rect2(0,460,960,80),INK)
	Ink.heading(v,"沈娘的旧网",Vector2(480,51),PAPER)
	v.center(EXIT.get_center()+Vector2(0,5),"Esc   起身",18,Ink.GREEN,true)
	if comparing(g):trace_ends(v,g)
	else:
		var p:=at(g,g.Map.Shed.JOINTS[g.shed_joint])
		var radius:=81. if g.shed_zoom else 49.
		for angle in [PI,0.]:
			v.draw_arc(p,radius,angle-.4,angle+.4,17,INK,4,true)
			v.draw_arc(p,radius,angle-.4,angle+.4,17,Ink.HONEY,1.75,true)
			Ink.drop(v,p+Vector2.from_angle(angle)*(radius+9),Ink.HONEY,6)
	v.label_text(Vector2(38,451),message(g),22,PAPER,true)
	v.label_text(Vector2(38,505),"←  →   顺着网眼摸",17,Ink.GREEN,true)
	Ink.action(v,ZOOM,"R","放回台面" if g.shed_zoom else "凑近看",false,Ink.GREEN)
	if can_ask(g):Ink.action(v,PULL,"O","去问沈娘",true,Ink.HONEY)
	elif comparing(g) and not g.notes.has("thread_join"):
		Ink.action(v,PULL,"L","按住捻线头",true,Ink.HONEY)
	Ink.action(v,FEEL,"E","捻一捻结心",not comparing(g),Ink.HONEY)
