extends RefCounted

const TABLE := preload("res://assets/first_supper_place.webp")
const BOWL := preload("res://assets/mended_rice_bowl.webp")
const BENCH_FACE := Rect2(284,666,38,24)
const PLACE_FACE := Rect2(557,420,49,29)
const RING := Vector2(677,283)
const WINDOW := Vector2(94,10)
const RADIUS := 55.
const START := Vector2(350,308)
const CLOSE := Rect2(837,16,104,32)
const SET := Rect2(773,464,157,42)
const RACK_ROUTE := "bowl_from_bench"
const TABLE_ROUTE := "bowl_to_table"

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
	return not g.minimap.expanded and not (g.show_minimap and Rect2(g.minimap.position,g.minimap.SIZE).has_point(p))

func world_input(g,e:InputEventMouse,p:Vector2)->bool:
	if e is InputEventMouseMotion:
		if not drag_from_room:return false
		room_finger=p;return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var place:Vector2=g.cam+p/g.zoom_factor
	if e.pressed:
		if not visible(g) or not may_point(g,p) or g.hold:return false
		if not BENCH_FACE.has_point(place) or g.Map.Supper.where(g.world)!="bench":return false
		g.scene_walk.stop();g.notice_time=0;drag_from_room=true;room_origin=p;room_finger=p;return true
	if not drag_from_room:return false
	drag_from_room=false
	if not visible(g) or not may_point(g,p) or g.Map.Supper.where(g.world)!="bench":return true
	if p.distance_to(room_origin)<=8.:
		g.scene_walk.click(g,p);return true
	if not PLACE_FACE.has_point(place):
		g.alert("那只青碗还在矮凳上。空椅前，筷子旁留了个位。",2.7);return true
	g.scene_walk.bowl_trip(g,"rice_bench",RACK_ROUTE);return true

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
	grip="";g.screen="bowl_setting";g.scene_walk.stop();g.moving=false

func snapshot(g)->void:g.world["bowl_laying"]={"p":center,"angle":angle}

func cancel(g)->void:
	grip=""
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
	var toward:float=(WINDOW-center).angle()
	if absf(angle_difference(angle,toward))>.46:
		words="碗稳了。沿着碗沿转一转，把锔钉留给窗边那道光。";return
	grip="";g.screen="walk"
	if g.Map.Supper.where(g.world)=="hand":g.Map.Supper.handle(g,"chair")
	g.world.erase("bowl_laying");var first:bool=not g.notes.has("bowl_by_window")
	g.fact("bowl_by_window");g.play_foley(preload("res://assets/tea_lid_answer.wav"))
	if first and g.local_spots.has("mother"):
		g.source="mother"
		if not g.notes.has("departure") and not g.world.get("met_father",false):
			g.told["departure"]=true;g.fact("departure")
			g.say("阿芸","你还记得他的扣法。落雨前他交代我，西渡还有客，饭替他温着。","门给他留条缝吧。你要是去西渡，替娘看一眼。")
		else:g.say("阿芸","还是这个方向。锔碗那年他舍不得丢，说翻过来一样吃饭。")
	else:
		g.source="chair";g.say("阿澄","铜钉挨着窗光，竹筷在右。就照爹惯用的样子放着。")
	g.persist()

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:leave(g)
		KEY_LEFT,KEY_A:set_center(center+Vector2(-23,0))
		KEY_RIGHT,KEY_D:set_center(center+Vector2(23,0))
		KEY_UP,KEY_W:set_center(center+Vector2(0,-20))
		KEY_DOWN,KEY_S:set_center(center+Vector2(0,20))
		KEY_R:angle=wrapf(angle+PI/8.,-PI,PI)
		KEY_E,KEY_ENTER,KEY_SPACE:settle(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip=="move":set_center(p+offset)
		elif grip=="turn" and center.distance_to(p)>12.:angle=(p-center).angle()
		return
	if not e is InputEventMouseButton:return
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and e.pressed and p.distance_to(center)<RADIUS+15:
		angle=wrapf(angle+(-PI/12. if e.button_index==MOUSE_BUTTON_WHEEL_UP else PI/12.),-PI,PI);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip!="":grip="";g.persist()
		return
	if CLOSE.has_point(p):leave(g);return
	if SET.has_point(p):settle(g);return
	if p.distance_to(nail())<18:grip="turn";return
	if p.distance_to(center)<RADIUS+4:grip="move";offset=center-p

func room_hint(v,g)->void:
	if not drag_from_room or room_origin.distance_to(room_finger)<=8.:return
	var seat:Vector2=(PLACE_FACE.get_center()-g.cam)*g.zoom_factor
	v.draw_arc(seat,15,0,TAU,38,Color("#ffe4a6"),1.8,true)
	v.draw_texture_rect(BOWL,Rect2(room_finger-Vector2(16,13),Vector2(32,24)),false,Color(1,1,1,.9))
	v.center(seat-Vector2(0,23),"爹的位子",15,Color("#ffead0"),true)

func draw(v,g)->void:
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false)
	for j in 2:
		var base:=Vector2(768+j*12,331-j*4)
		var tip:=base+Vector2(44,-127)
		v.draw_line(base+Vector2(2,3),tip+Vector2(2,3),Color("#52351be0"),5.5,true)
		v.draw_line(base,tip,Color("#bc8648"),4.5,true);v.draw_line(base,tip,Color("#e1b677"),1.,true)
	var lift:=4. if grip=="move" else 0.
	v.draw_circle(center+Vector2(4+lift,6+lift),RADIUS*.99,Color("#332b2142"),true,-1,true)
	v.draw_set_transform(center-Vector2(0,lift),angle,Vector2.ONE)
	v.draw_texture_rect(BOWL,Rect2(-RADIUS,-RADIUS,RADIUS*2,RADIUS*2),false)
	var repair:=RADIUS*.93
	v.draw_line(Vector2(repair,-4),Vector2(repair+.5,4),Color("#5c3925"),2.7,true)
	v.draw_line(Vector2(repair-1,-3),Vector2(repair,1),Color("#f0c78a"),1.4,true)
	v.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	v.draw_rect(CLOSE,Color("#394536ed"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　起身",15,v.CREAM)
	v.draw_rect(Rect2(0,454,960,86),Color("#283b32f5"))
	var ready:=center.distance_to(RING)<=33. and absf(angle_difference(angle,(WINDOW-center).angle()))<=.46
	v.label_text(Vector2(23,484),"铜钉迎着窗光，碗底正压着旧印。可以松手了。" if ready else words,18,v.CREAM)
	v.label_text(Vector2(23,517),"托碗底移动，捏铜钉转碗　　方向键移碗　 R 转碗",15,v.DIM)
	v.draw_rect(SET,Color("#c4ae82"));v.center(SET.get_center()+Vector2(0,6),"E　轻轻放下",17,Color("#29362d"))
