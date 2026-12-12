extends RefCounted

static var TABLE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/first_supper_place.webp")
const BOWL := preload("res://assets/mended_rice_bowl.webp")
const BENCH_FACE := Rect2(278,659,50,36)
const PLACE_FACE := Rect2(557,420,49,29)
# The right edge and seat are valid drops. Never accept the dishes to the left.
const PLACE_DROP := Rect2(552,407,70,83)
const WASH := preload("res://assets/bowl_wash.tres")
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
		if not BENCH_FACE.has_point(place) or g.Map.Supper.where(g.world)!="bench":return false
		g.scene_walk.stop();g.notice_time=0;drag_from_room=true;room_origin=p;room_finger=p;return true
	if not drag_from_room:return false
	drag_from_room=false
	if not visible(g) or not may_point(g,p) or g.Map.Supper.where(g.world)!="bench":return true
	if p.distance_to(room_origin)<=8.:
		g.scene_walk.click(g,p);return true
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
		g.last_action="bowl_memory"
		if not g.notes.has("departure") and not g.world.get("met_father",false):
			g.last_action="asktime"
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
	if p.distance_to(nail()) < 22: grip = "turn";return
	if p.distance_to(center)<RADIUS+4:grip="move";offset=center-p

func room_hint(v,g)->void:
	if not dragging_bowl():
		if first_offer(g) and g.scene_walk.hover_id == "" and g.guide_target.is_empty():
			var at: Vector2 = (BENCH_FACE.get_center() - g.cam) * g.zoom_factor
			var label_at := at + Vector2(42, -20)
			v.draw_line(at + Vector2(19, 0), label_at, Color("#f0d29b"), 1.3, true)
			v.draw_texture_rect(v.TITLE_SHADE, Rect2(label_at - Vector2(0, 15), Vector2(151, 31)), false)
			v.wick_cursor(label_at + Vector2(13, 0))
			v.label_text(label_at + Vector2(28, 6), "拖动青碗", 16, v.CREAM, true)
		return
	var seat: Vector2 = (PLACE_FACE.get_center() - g.cam) * g.zoom_factor
	var ready := PLACE_DROP.has_point(g.cam + room_finger / g.zoom_factor)
	var at := seat if ready else room_finger
	var text := "松手，端到桌前" if ready else "放到筷子旁"
	var label_x := clampf(seat.x, 84, 876)
	var label_y := seat.y - 49 if seat.y > 76 else seat.y + 55
	v.draw_rect(Rect2(0,0,960,540), Color("#1027222e"))
	if not ready:
		v.draw_circle(seat, 22, Color("#1e312985"), true, -1, true)
		for i in 4:
			var a := i * PI / 2.0 + .14
			v.draw_arc(seat, 21, a, a + 1.29, 12, Color("#ffeba8"), 1.8, true)
	v.draw_texture_rect(preload("res://assets/foot_shadow.tres"), Rect2(at - Vector2(24, -4), Vector2(49, 20)), false)
	v.draw_texture_rect(BOWL, Rect2(at - Vector2(22, 16), Vector2(44, 31)), false)
	v.draw_rect(Rect2(label_x - 69, label_y - 17, 138, 34), Color("#162c2bf2"))
	v.center(Vector2(label_x, label_y + 6), text, 16, v.GOLD, true)

func draw_table(v)->void:
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false)
	for j in 2:
		var base:=Vector2(768+j*12,331-j*4)
		var tip:=base+Vector2(44,-127)
		v.draw_line(base+Vector2(2,3),tip+Vector2(2,3),Color("#52351be0"),5.5,true)
		v.draw_line(base,tip,Color("#bc8648"),4.5,true);v.draw_line(base,tip,Color("#e1b677"),1.,true)

func draw(v,g)->void:
	draw_table(v)
	var lift:=4. if grip=="move" else 0.
	v.draw_circle(center+Vector2(4+lift,6+lift),RADIUS*.99,Color("#332b2142"),true,-1,true)
	v.draw_set_transform(center-Vector2(0,lift),angle,Vector2.ONE)
	v.draw_texture_rect(BOWL,Rect2(-RADIUS,-RADIUS,RADIUS*2,RADIUS*2),false)
	var repair:=RADIUS*.93
	v.draw_line(Vector2(repair,-4),Vector2(repair+.5,4),Color("#5c3925"),2.7,true)
	v.draw_line(Vector2(repair-1,-3),Vector2(repair,1),Color("#f0c78a"),1.4,true)
	v.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	var on_mark := center.distance_to(RING) <= 33.
	var toward := (WINDOW-center).angle()
	var ready := on_mark and absf(angle_difference(angle, toward)) <= .46
	if not on_mark:
		for i in 4:
			var a := i * PI / 2.0 + .37
			v.draw_arc(RING, 56, a, a + .82, 14, Color("#ffdfa3a8"), 1.4, true)
	else:
		v.draw_arc(center, RADIUS + 7, toward - .46, toward + .46, 28, Color("#ffdfa3"), 2, true)
		var pin := nail() - Vector2(0, lift)
		v.draw_circle(pin, 8, Color("#6b482e7e"), true, -1, true)
		v.draw_arc(pin, 8, 0, TAU, 20, Color("#ffdda6"), 1.4, true)
		v.draw_circle(pin, 2.6, Color("#fff2b9"), true, -1, true)
		if ready:
			v.draw_line(pin - Vector2(12, 0), pin + Vector2(12, 0), Color("#ffeebecf"), 1.2, true)
			v.draw_line(pin - Vector2(0, 12), pin + Vector2(0, 12), Color("#ffeebecf"), 1.2, true)
	v.draw_rect(CLOSE,Color("#203330df"))
	v.center(CLOSE.get_center() + Vector2(0, 5), "Esc　起身", 15, v.CREAM)
	v.draw_texture_rect(WASH, Rect2(0, 411, 960, 129), false)
	var hint := words
	if on_mark: hint = "碗底合上了。捏住铜钉，转到窗光照亮的那一边。"
	if ready: hint = "铜钉亮了。就照爹常放的样子，扣在这儿。"
	v.label_text(Vector2(33, 483), hint, 19, v.CREAM, true)
	v.label_text(Vector2(34, 516), "拖碗底或按方向键移动　　捏铜钉、滚轮或 R 转碗", 15, v.MINT)
	if ready: v.wick_cursor(SET.position + Vector2(13, 21))
	v.center(SET.get_center() + Vector2(6, 7), "E　轻轻放下", 19, v.GOLD if ready else v.CREAM, true)
