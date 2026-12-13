extends RefCounted

static var TABLE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/first_supper_place.webp")
const BOWL := preload("res://assets/mended_rice_bowl.webp")
const BENCH_FACE := Rect2(278,659,50,36)
const PLACE_FACE := Rect2(557,420,49,29)
# The right edge and seat are valid drops. Never accept the dishes to the left.
const PLACE_DROP := Rect2(552,407,70,83)
const RING := Vector2(677,283)
const WINDOW := Vector2(94,10)
const RADIUS := 55.
const START := Vector2(350,308)
const CLOSE := Rect2(837,16,104,32)
const Sun := preload("res://bowl_sun.gd")
const SET := Sun.PRESS
var sun := Sun.new()
var touch:=preload("res://bowl_touch.gd").new()
const RACK_ROUTE := "bowl_from_bench"
const TABLE_ROUTE := "bowl_to_table"

const First := preload("res://first_bowl.gd")
var from_tag := false
var drag_from_room:=false
var room_origin:=Vector2.ZERO
var room_finger:=Vector2.ZERO
var grip:=""
var offset:=Vector2.ZERO
var center:=START
var angle:=0.
var words:=""

static func visible(g)->bool:
	return g.room=="home" and not g.world.get("father_home",false) and g.local_spots.has("chair")

static func may_open(g)->bool:
	return visible(g) and g.Map.Supper.where(g.world) in ["hand","table"]

static func may_point(g,p:Vector2)->bool:
	return not g.minimap.expanded and not g.minimap.fold.covers(g.minimap,p-g.minimap.position)

func dragging_bowl() -> bool:
	return drag_from_room and room_origin.distance_squared_to(room_finger) > 64.0

func first_offer(g) -> bool:
	return g.show_first_steps and g.screen == "walk" and visible(g) and not g.minimap.expanded \
		and not g.greeting.reply.opened and not g.handoff.dragging and g.closest().is_empty() \
		and g.Map.Supper.where(g.world) == "bench" and not g.scene_walk.destination.is_finite()

func begin_trip(g) -> void:
	g.scene_walk.hover_id = ""
	g.scene_walk.bowl_trip(g, "rice_bench", RACK_ROUTE)

func world_input(g,e:InputEventMouse,p:Vector2)->bool:
	if e is InputEventMouseMotion:
		if not drag_from_room:return false
		room_finger=p;return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var place:Vector2=g.cam+p/g.zoom_factor
	if e.pressed:
		if not visible(g) or not may_point(g,p) or g.hold:return false
		from_tag=First.at_tag(g,p)
		if not from_tag and (not BENCH_FACE.has_point(place) or g.Map.Supper.where(g.world)!="bench"):return false
		g.scene_walk.stop();g.notice_time=0;drag_from_room=true;room_origin=p;room_finger=p;return true
	if not drag_from_room:return false
	drag_from_room=false
	if not visible(g) or not may_point(g,p) or g.Map.Supper.where(g.world)!="bench":return true
	if p.distance_to(room_origin)<=8.:
		if from_tag:begin_trip(g)
		else:g.scene_walk.click(g,p)
		return true
	if not PLACE_DROP.has_point(place):
		g.alert("那只青碗还在矮凳上。空椅前，筷子旁留了个位。",2.7);return true
	begin_trip(g);return true

func reach(g,id:String,route:String)->void:
	if not visible(g):return
	if id=="rice_bench" and route==RACK_ROUTE and g.Map.Supper.where(g.world)=="bench":
		g.Map.Supper.handle(g,id)
		g.scene_walk.bowl_trip(g,"chair",TABLE_ROUTE)
	elif id=="chair" and route==TABLE_ROUTE and may_open(g):open(g)

func open(g)->void:
	if not may_open(g):return
	var draft:Dictionary=g.world.get("bowl_laying",{})
	center=draft.get("p",RING if g.notes.has("bowl_by_window") else START)
	angle=float(draft.get("angle",(WINDOW-RING).angle() if g.notes.has("bowl_by_window") else 0.))
	words="碗底常搁的地方，木头比别处浅。爹惯把锔钉转向窗那头。" if not g.notes.has("bowl_by_window") else "青碗扣在水印上，那枚铜钉正朝着窗光。"
	touch.clear();grip="";g.screen="bowl_setting";g.scene_walk.stop();g.moving=false

func snapshot(g)->void:g.world["bowl_laying"]={"p":center,"angle":angle}

func cancel(g)->void:
	touch.clear();grip=""
	if g.screen=="bowl_setting":g.persist()

func nail()->Vector2:return center+Vector2.from_angle(angle)*RADIUS*.93
func set_center(p:Vector2)->void:center=p.clamp(Vector2(66,82),Vector2(889,383))

func leave(g)->void:
	cancel(g);g.screen="walk";g.chosen_spot=""

func settle(g)->void:
	if not may_open(g):return
	if center.x<160:
		words="那边摆着菜盘，青碗搁不平。椅背前还有一块浅浅的印子。";return
	if center.distance_to(RING)>33.:
		words="碗底没盖住旧水印。再往那把空椅跟前挪一点。";return
	if not sun.aligned(self):
		words="碗稳了。沿着碗沿转一转，把锔钉留给窗边那道光。";return
	grip="";g.screen="walk"
	if g.Map.Supper.where(g.world)=="hand":g.Map.Supper.handle(g,"chair")
	g.world.erase("bowl_laying");var first:bool=not g.notes.has("bowl_by_window")
	g.fact("bowl_by_window");g.play_foley(preload("res://assets/tea_lid_answer.wav"))
	if first and g.local_spots.has("mother"):
		g.source="mother"
		g.last_action="bowl_memory"
		if not g.notes.has("departure") and not g.world.get("met_father",false):
			g.last_action="asktime"
			g.told["departure"]=true;g.fact("departure")
			g.say("阿芸","你还记得他的扣法。落雨前他交代我，西渡还有客，饭替他温着。",g.door_wedge.AFTER_BOWL+"。你要是去西渡，替娘看一眼。")
		else:g.say("阿芸","还是这个方向。锔碗那年他舍不得丢，说翻过来一样吃饭。")
	else:
		g.source="chair";g.say("阿澄","铜钉挨着窗光，竹筷在右。就照爹惯用的样子放着。")
	g.persist()

func key(g,k:Key)->void:
	if sun.holding(self) and k not in [KEY_ESCAPE,KEY_Q]:return
	if k in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_UP,KEY_DOWN,KEY_RIGHT,KEY_R,KEY_SPACE,KEY_E,KEY_ENTER]:
		touch.clear()
	match k:
		KEY_ESCAPE,KEY_Q:leave(g)
		KEY_LEFT,KEY_A:set_center(center+Vector2(-23,0))
		KEY_RIGHT,KEY_D:set_center(center+Vector2(23,0))
		KEY_UP,KEY_W:set_center(center+Vector2(0,-20))
		KEY_DOWN,KEY_S:set_center(center+Vector2(0,20))
		KEY_R:angle=wrapf(angle+PI/8.,-PI,PI)
		KEY_SPACE:sun.begin(self,"space")
		KEY_E,KEY_ENTER:settle(g)

func changed(g,e:InputEventMouse,p:Vector2)->bool:
	if e is InputEventMouseMotion and grip=="":
		var next:=touch.target(self,p)
		if next==touch.hover:return false
		touch.hover=next
		return true
	pointer(g,e,p)
	return true

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if sun.holding(self):
		if grip=="sun" and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			if SET.grow(18).has_point(p): sun.release(self,g,"sun")
			else: cancel(g)
		return
	if e is InputEventMouseMotion:
		if grip=="move":
			touch.follow(p)
			set_center(p+offset)
		elif grip=="turn" and center.distance_to(p)>12.:angle=(p-center).angle()
		return
	if not e is InputEventMouseButton:return
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and e.pressed and p.distance_to(center)<RADIUS+15:
		angle=wrapf(angle+(-PI/12. if e.button_index==MOUSE_BUTTON_WHEEL_UP else PI/12.),-PI,PI);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip!="":
			grip=""
			touch.finish(self,g,p)
			g.persist()
		return
	if CLOSE.has_point(p):leave(g);return
	touch.clear()
	if SET.has_point(p):sun.begin(self,"sun");return
	if p.distance_to(nail()) < 22: grip = "turn";return
	if touch.begin(self,p):return
	if p.distance_to(center)<RADIUS+4:grip="move";offset=center-p

func room_hint(v,g)->void:
	if drag_from_room or g.show_first_steps:First.paint(v,g,self)

func draw_table(v)->void:
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false)
	for j in 2:
		var base:=Vector2(768+j*12,331-j*4)
		var tip:=base+Vector2(44,-127)
		v.draw_line(base+Vector2(2,3),tip+Vector2(2,3),Color("#52351be0"),5.5,true)
		v.draw_line(base,tip,Color("#bc8648"),4.5,true);v.draw_line(base,tip,Color("#e1b677"),1.,true)

func draw(v,g)->void:
	draw_table(v)
	var on_mark := center.distance_to(RING)<=33.
	if on_mark:sun.reflection(v,self)
	else:touch.imprint(v,self)
	var lift:=4. if grip=="move" or (sun.holding(self) and sun.slide>0.) else 0.
	v.draw_circle(center+Vector2(4+lift,6+lift),RADIUS*.99,Color("#332b2142"),true,-1,true)
	v.draw_set_transform(center-Vector2(0,lift),angle,Vector2.ONE)
	v.draw_texture_rect(BOWL,Rect2(-RADIUS,-RADIUS,RADIUS*2,RADIUS*2),false)
	var repair:=RADIUS*.93
	v.draw_line(Vector2(repair,-4),Vector2(repair+.5,4),Color("#5c3925"),2.7,true)
	v.draw_line(Vector2(repair-1,-3),Vector2(repair,1),Color("#f0c78a"),1.4,true)
	v.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if on_mark:sun.glint(v,self)
	touch.shine(v,self)
	touch.Ink.wash(v,Vector2(916,16),Vector2(147,70),.91)
	touch.Ink.action(v,CLOSE,"Esc","起身",touch.hover==touch.EXIT,touch.Ink.HONEY)
	touch.Ink.wash(v,Vector2(228,545),Vector2(675,112),.96)
	touch.Ink.wash(v,Vector2(861,524),Vector2(247,99),.93)
	sun.instructions(v,self,on_mark)
