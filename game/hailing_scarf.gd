extends RefCounted

static var RIVER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/west_hailing_steps.webp")
static var SLEEVE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/hailing_sleeve.webp")
const WOOD:=preload("res://assets/board_settle.wav")
const REST:=Vector2(180,386)
const BERTH:=Vector2(247,368)
const STAIR:=Rect2(43,344,227,109)
const ENTER:=Rect2(737,405,205,34)
const LEAVE:=Rect2(810,17,126,36)
const TALK:=Rect2(722,456,206,43)
var tip:=REST
var held:=false
var paused:=false
var raised:=Vector2.ZERO
var swing_start:=0.
var swing_end:=0.
var swing_dir:=0
var watched:=-1
var words:=""

func available(g)->bool:
	return g.screen=="walk" and g.mother_walk.on_step(g) and g.mother_walk.mode in ["watch","listens","coming","tied"] and not g.minimap.expanded

func open(g)->void:
	if not available(g):return
	g.scene_walk.stop();g.moving=false;g.screen="hail_scarf";paused=false;rest()
	watched=g.mother_walk.kind();words=""

func rest()->void:
	held=false;tip=REST;raised=Vector2.ZERO;reset_swing()
func reset_swing()->void:
	swing_start=tip.x;swing_end=tip.x;swing_dir=0

func close(g)->void:
	rest();g.screen="walk";g.persist()

func step(g,dt:float)->void:
	if paused:return
	var trip=g.mother_walk
	var before:String=trip.mode
	trip.advance_boat(g,minf(dt,.15))
	if watched!=trip.kind() or (before=="listens" and trip.mode=="watch"):
		watched=trip.kind();reset_swing();raised=Vector2.ZERO
		words="船往前走了。待下一只过来，再把手巾举起来。"
	if before=="coming" and trip.mode=="tied":rest();words="船头靠住了。人就在这儿，问一声吧。"
	g.renderer.queue_redraw()

func visible_to_pilot(g)->bool:
	var trip=g.mother_walk
	var t:float=fposmod(float(trip.age),trip.PERIOD)/trip.PERIOD
	return t>.14 and t<.83

func swing(g,old:Vector2)->void:
	if tip.y>267 or not visible_to_pilot(g):
		reset_swing();return
	if old.y>267:reset_swing();return
	if swing_dir==0:
		if absf(tip.x-swing_start)>=63:
			swing_dir=1 if tip.x>swing_start else -1;swing_end=tip.x
		return
	if (tip.x-swing_end)*swing_dir>=0:swing_end=tip.x
	elif (swing_end-tip.x)*swing_dir>=54:
		g.mother_walk.mode="listens";g.mother_walk.travel=0
		raised=tip;words="船工横过桨，看着这边。把手巾从高处往靠岸的石阶一带。"
		g.play_foley(WOOD);g.persist()

func move(g,p:Vector2)->void:
	if not held or paused:return
	var old:=tip;tip=p.clamp(Vector2(56,97),Vector2(865,450))
	var trip=g.mother_walk
	if trip.mode=="watch":swing(g,old)
	elif trip.mode=="listens":
		if tip.y<267 and (raised.is_zero_approx() or tip.x>raised.x):raised=tip
		if not raised.is_zero_approx() and STAIR.has_point(tip) and tip.y-raised.y>83 and raised.x-tip.x>58:
			if not g.notes.has("scarf_berth"):g.world["scarf_boat_kind"]=trip.kind()
			g.fact("scarf_berth");trip.start_approach(g)
			held=false;words="桨叶吃进水里，船头朝石阶转过来了。"

func lift(g)->void:
	if paused or g.mother_walk.mode not in ["watch","listens"]:return
	held=true;reset_swing();raised=Vector2.ZERO;words=""

func key(g,k:Key,down:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q] and down:close(g);return
	if k in [KEY_ENTER,KEY_E] and down and g.mother_walk.mode=="tied":g.mother_walk.hailed(g);return
	if k==KEY_SPACE:
		if down and not held:lift(g)
		elif not down:rest()
		return
	if not down:return
	var delta:Vector2={KEY_A:Vector2.LEFT,KEY_LEFT:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_RIGHT:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_W:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_S:Vector2.DOWN}.get(k,Vector2.ZERO)
	if delta!=Vector2.ZERO:move(g,tip+delta*25.)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		move(g,p);return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if held:rest()
		return
	if LEAVE.has_point(p):close(g);return
	if g.mother_walk.mode=="tied" and (TALK.has_point(p) or boat_box(g).has_point(p)):g.mother_walk.hailed(g);return
	if cloth_box().grow(12).has_point(p):lift(g)

func water_point(p:Vector2)->Vector2:
	var progress:=clampf((906.-p.y)/351.,0,1)
	return Vector2(899-825*progress,219+101*sin(progress*PI*.85))

func passing_width(p:Vector2)->float:
	var span:=clampf((906.-p.y)/351.,0,1)
	return lerpf(138.,331.,sin(PI*span*.74))

func boat_box(g)->Rect2:
	var trip=g.mother_walk
	var foot:=water_point(trip.boat_position())
	var width:=passing_width(trip.boat_position())
	if trip.mode=="coming":
		var u:=smoothstep(0,1,float(trip.travel))
		foot=water_point(trip.from).lerp(BERTH,u)
		width=lerpf(passing_width(trip.from),350.,u)
	if trip.mode=="tied":foot=BERTH;width=350.
	var hull:Texture2D=trip.GREENS_TIED if trip.kind()==0 else trip.BAMBOO_TIED
	var size:=Vector2(width,width*hull.get_height()/hull.get_width())
	return Rect2(foot-Vector2(size.x*.5,size.y*.86),size)

func sleeve_box()->Rect2:
	var height:=maxf(330.,(452.-tip.y)/.85)
	var size:=Vector2(height*SLEEVE.get_width()/SLEEVE.get_height(),height)
	return Rect2(tip-size*Vector2(.73,.15),size)

func cloth_box()->Rect2:
	var sleeve:=sleeve_box()
	return Rect2(sleeve.position+sleeve.size*Vector2(.44,.015),sleeve.size*Vector2(.55,.30))

func draw(v,g)->void:
	v.draw_texture_rect(RIVER,Rect2(0,0,960,540),false)
	var trip=g.mother_walk;var box:=boat_box(g)
	var hull:Texture2D=trip.GREENS_TIED if trip.kind()==0 else trip.BAMBOO_TIED
	var water:=box.position+box.size*Vector2(.49,.92)
	for i in 3:
		var width:float=box.size.x*(.36-.06*i)
		v.draw_line(water-Vector2(width,-i*3),water+Vector2(width,-i*3),Color("#e2dbc287"),1.6,true)
	v.draw_texture_rect(hull,box,false)
	var pivot:=box.position+box.size*Vector2(.755,.61)
	var angle:float=-.12 if trip.mode=="listens" else (.54+.26*sin(trip.age*2.8+trip.travel*8.))
	if trip.mode=="tied":angle=.22
	var axis:=Vector2.from_angle(angle);var blade:Vector2=pivot-axis*box.size.x*.43
	v.draw_line(pivot+axis*box.size.x*.06,blade,Color("#684b32"),clampf(box.size.x*.011,1.5,4),true)
	v.draw_line(blade,blade-axis*box.size.x*.09,Color("#926d43"),clampf(box.size.x*.021,2.,7.),true)
	if trip.mode=="listens":
		var bubble:=Rect2(Vector2(clampf(pivot.x-48,15,842),box.position.y-37),Vector2(113,29))
		v.draw_rect(bubble,Color("#f3e7cfe8"));v.center(bubble.get_center()+Vector2(0,5),"哪一级？",15,Color("#483c31"),true)
	v.draw_texture_rect(SLEEVE,sleeve_box(),false)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,386,76),false)
	v.label_text(Vector2(26,45),"低阶招船",27,v.CREAM,true);g.testimony.button(v,LEAVE,"Esc　放低手")
	v.draw_rect(Rect2(0,447,960,93),Color("#263a31ed"))
	if trip.mode=="tied":g.testimony.button(v,TALK,"E　问问船家")
	var line:=words
	if line.is_empty():
		match trip.mode:
			"watch":line="船走到跟前时，把红手巾举高，左右招一招。"
			"listens":line="船工看过来了。先举高手巾，再往左下方的靠岸石阶一带。"
			"coming":line="船头慢慢往岸边转了。"
			_:line="船头靠住了。"
	v.label_text(Vector2(25,481),line,18,v.CREAM,true)
	var controls:="点船家或按 E 问话" if trip.mode=="tied" else "拖着红巾挥动　·　或按住空格，用方向键挥巾"
	v.label_text(Vector2(26,517),controls,15,v.MINT)
