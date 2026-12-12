extends RefCounted
# An enlarged view of the same right-hand rim as the inspection painting.
const Study := preload("res://lantern_study.gd")
const Trace := preload("res://tray_trace.gd")
const Ink := preload("res://glance_ink.gd")
const Chart := preload("res://town_chart_art.gd")
const Light := preload("res://room_light.gd")
const SCALE := 3.65
const CENTRE := Vector2(347,207)
const MARK := CENTRE + (Trace.NICK-Trace.RING)*SCALE
const STEP := Vector2(8,14)
const START := MARK-STEP*2
const END := MARK+STEP*2
const REST := START+Vector2(280,-84)
const BACK := Rect2(810,17,128,48)
const ASK := Rect2(712,473,217,55)
const RESET := Rect2(384,475,163,50)
var tip := REST
var caught := false
var holding := false
var offset := Vector2.ZERO
var hint := ""

func available(g) -> bool:
	return g.world.hook and g.fit.carried(g.world) and g.notes.has("tray_scratch") and g.world.get("landing_method")=="hook"

func open(g) -> void:
	if not available(g):return
	reset()
	if g.notes.has("hook_join"):tip=END
	g.screen="ring_fit"

func ask(g) -> void:
	var thread:bool=g.notes.has("thread_join")
	if not thread and not g.notes.has("hook_join"):return
	var answer:="是我补网的线。起网那会儿，挂在你托子底下了，扯得我手心一颤。" if thread else "你一使劲，钩尖就在环上滑了半寸。我在岸边都听见了。"
	var more:="你再想想，还没碰那盏灯的时候，哪根绳子已经断了？翻过来，两面都摸摸。"
	if g.notes.has("fiber"):more="你摸过那截断绳了吧？得磨上好些日子，麻绳才会一面起毛，一面发亮。"
	g.fact("today_trace")
	g.say("沈娘",answer,more,"lamp_detail" if g.fit.carried(g.world) else "")
	g.persist()

func reset() -> void:
	tip=REST
	release()
	hint=""

func release() -> void:
	holding=false
	caught=false

func move(g,point:Vector2) -> void:
	if g.notes.has("hook_join"):return
	if not caught:
		tip=point.clamp(Vector2(90,95),Vector2(749,398))
		hint=""
		if tip.distance_to(START)<21:
			caught=true
			tip=START
			g.play_foley(g.landing.METAL)
		elif tip.distance_to(END)<25:hint="这里已经是外沿了。得从环里头往外带。"
		return
	var span:=END-START
	var part:=clampf((point-START).dot(span)/span.length_squared(),0.,1.)
	var track:=START+span*part
	if point.distance_to(track)>28.:
		caught=false
		tip=point.clamp(Vector2(90,95),Vector2(749,398))
		hint="尖儿滑出去了。再从里面试一次。"
		return
	tip=track
	if part>=.9:
		tip=END
		release()
		g.fact("hook_join")
		g.play_foley(g.landing.METAL)
		g.persist()

func key(g,k:Key) -> void:
	if k in [KEY_ESCAPE,KEY_Q]:
		release()
		g.choices("rack")
		return
	if g.notes.has("hook_join"):
		if k==KEY_O and not g.world.get("crew",false):g.guide_from_note("hook_join","去问沈娘")
		return
	if k==KEY_R:reset()
	if holding:return
	if caught:
		if k in [KEY_DOWN,KEY_S,KEY_E,KEY_SPACE,KEY_ENTER]:move(g,tip+STEP)
		elif k in [KEY_UP,KEY_W]:move(g,tip-STEP)
		return
	match k:
		KEY_LEFT,KEY_A:move(g,tip+Vector2.LEFT*28)
		KEY_RIGHT,KEY_D:move(g,tip+Vector2.RIGHT*28)
		KEY_DOWN,KEY_S:move(g,tip+Vector2.DOWN*28)
		KEY_UP,KEY_W:move(g,tip+Vector2.UP*28)

func pointer(g,e:InputEventMouse,at:Vector2) -> bool:
	if e is InputEventMouseMotion:
		if not holding:return false
		move(g,at+offset)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if BACK.has_point(at):key(g,KEY_ESCAPE)
		elif g.notes.has("hook_join"):
			if ASK.has_point(at):key(g,KEY_O)
		elif RESET.has_point(at):reset()
		elif caught and ASK.has_point(at):key(g,KEY_DOWN)
		elif Rect2(0,72,960,340).has_point(at):
			holding=true
			var rod:=Geometry2D.get_closest_point_to_segment(at,tip,butt())
			offset=tip-at if at.distance_to(rod)<35. else Vector2.ZERO
			move(g,at+offset)
	elif holding:
		move(g,at+offset)
		holding=false
	return true

func butt() -> Vector2:
	return tip+Vector2(840,-152)

func words(g) -> String:
	if g.notes.has("hook_join"):return "两道白印正好夹住钩尖。原来是我拖灯时划的。"
	if caught:return "抵住了。顺着两道印子，把钩往外带。"
	if not hint.is_empty():return hint
	return "把钩尖探进铁环，抵住白印靠里的那一端。"

func draw(v,g) -> void:
	var done:bool=g.notes.has("hook_join")
	v.draw_texture_rect(g.stub.DESK,Rect2(0,0,960,540),false,Color("#bfcabf"))
	Light.wash(v,CENTRE,Vector2(439,210),-.08,Color("#091f1d83"))
	var plate:=Rect2(CENTRE+(Study.TRAY.position-Trace.RING)*SCALE,Study.TRAY.size*SCALE)
	v.draw_texture_rect(g.landing.FLOAT,Rect2(plate.position+Vector2(8,16),plate.size),false,Color("#061714b5"))
	v.draw_texture_rect(g.landing.FLOAT,plate,false)
	for side in [-1.,1.]:
		var off:Vector2=Vector2(11,-3)*side
		var start:=START+off+Vector2(0,3*side)
		var end:=END+off-Vector2(0,2*side)
		var curve:=PackedVector2Array([start,start.lerp(end,.36)+Vector2(2,-2),start.lerp(end,.72),end])
		v.draw_polyline(curve,Color("#101720cc"),5.5,true)
		v.draw_polyline(curve,Color("#ffeac5"),2.9,true)
		v.draw_line(curve[1],curve[2],Color("#fffdf5"),4.3,true)
	var next:=END if caught else START
	if not done:
		Light.wash(v,next,Vector2(78,53),0.,Color("#ffbf4988"))
		Ink.ring(v,next,Ink.HONEY)
	g.bank_hook.paint(v,butt(),tip)
	Light.wash(v,tip,Vector2(17,16),0.,Color("#ffe4a471"))
	v.draw_circle(tip,3.,Ink.GREEN if caught or done else Ink.HONEY,true,-1,true)
	if caught:Ink.drop(v,END,Ink.HONEY,6.)
	Chart.mist(v,Rect2(0,0,960,137),Study.SHADE,Color(Study.SHADE,0))
	Chart.mist(v,Rect2(0,312,960,145),Color(Study.SHADE,0),Study.SHADE)
	v.draw_rect(Rect2(0,457,960,83),Study.SHADE)
	Ink.heading(v,"铁环上的白印",Vector2(480,52),Study.CREAM)
	Study.caption(v,BACK,"Esc   收钩")
	v.label_text(Vector2(38,451),words(g),22,Study.CREAM,true)
	if done:
		v.label_text(Vector2(38,505),"已记在手记里",17,Ink.GREEN)
		if not g.world.get("crew",false):Study.caption(v,ASK,"O    去问沈娘",true)
	else:
		v.label_text(Vector2(38,505),"拖动长钩     /     方向键挪钩尖",17,Ink.GREEN)
		Ink.action(v,RESET,"R","重来",false,Ink.GREEN)
		if caught:Study.caption(v,ASK,"↓    往外带",true)
