extends RefCounted

const REQUEST := "门别掩紧"

const AFTER_BOWL := "门给他留条缝吧"
const REQUESTS := [REQUEST, AFTER_BOWL]

# Use the spoken phrase itself for both the underline and the action.
static func phrase(g)->String:
	if g.screen!="talk" or g.room!="home" or g.source!="mother" or g.speaker!="阿芸":return ""
	if g.lines.is_empty() or not g.local_spots.has("exit") or g.world.get("father_home",false) or g.world.get("door_wedge_gap",0.)>0.:return ""
	for line in REQUESTS:
		if str(g.lines[0]).begins_with(line):return line
	return ""

static func invited(g)->bool:
	return not phrase(g).is_empty()

static func follow(g)->void:
	g.lines.clear();g.after="";g.screen="walk"
	g.greeting.reply.choose(g,"door")

const Sight := preload("res://wedge_sight.gd")
const WEDGE := preload("res://assets/family_door_wedge.webp")
static var FLOOR: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/home_threshold.webp")
static var LEAF:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/home_door_leaf.webp")
const WOOD := preload("res://assets/wood_slide.wav")
const TAP := preload("res://assets/tea_wood_tap.wav")
const PROP := Rect2(299,940,35,21)
const HINGE := Vector2(45,120)
const LENGTH := 873.
const HEIGHT := 225.
const MAX_OPEN := .355
const REST := Vector2(535,355) # Out of reach even when the door is pulled wide.
const CLOSE := Rect2(822,16,116,34)
const RELEASE := Rect2(750,465,186,42)
const KEY_PLACES := [Vector2(604,170),Vector2(604,220),Vector2(604,273)]
var angle := 0.
var chip := REST
var hand := ""
var offset := Vector2.ZERO
var grabbed_angle := 0.
var shoulder := false
var wind := false
var seated := false
var paused := false
var keys_on_wood := false
var key_place := 1
var words := ""
var silk:=preload("res://swallow_ring.gd").new()
var slip:=preload("res://door_slip.gd").new()

func open(g)->void:
	if g.room!="home":return
	silk.tug.reset()
	slip.age=slip.DURATION
	var d:Dictionary=g.world.get("door_wedge_work",{})
	angle=clampf(float(d.get("angle",0.)),0,MAX_OPEN);chip=d.get("chip",REST)
	shoulder=d.get("shoulder",false);wind=d.get("wind",false);seated=d.get("seated",false)
	hand="";paused=false;keys_on_wood=false;key_place=int(d.get("key_place",1))
	words="捏住黄铜门环往里拉，再把木楔的薄头塞进门底。" if not seated else "楔子抵着门底。门缝里的光落在木地上。"
	g.scene_walk.stop();g.moving=false;g.screen="door_wedge";g.persist()

func save(g)->void:
	g.world["door_wedge_work"]={"angle":angle,"chip":chip,"shoulder":shoulder,"wind":wind,"seated":seated,"key_place":key_place}

func leave(g)->void:
	silk.tug.reset()
	hand="";g.persist();g.screen="walk"
	# The nearby heel print is also in range at the end of the guided walk.
	g.chosen_spot="exit" if seated else ""
	g.scene_view.queue_redraw()

func tip()->Vector2:return HINGE+Vector2.from_angle(angle)*LENGTH
func ring()->Vector2:return HINGE+Vector2.from_angle(angle)*LENGTH*.835+Vector2(0,-HEIGHT*.32)
func stop_angle()->float:return (chip-HINGE).angle()

func insertable()->bool:
	var along:=chip-HINGE
	return along.length()>310. and along.length()<LENGTH-20. and stop_angle()>.048 and stop_angle()<=angle+.006

func breadth(a:float)->String:
	if a<.135:return "一线光"
	if a<.235:return "一掌宽"
	return "一步宽"

func take_ring(g)->void:
	silk.tug.duet.reset()
	shoulder=true;wind=false;seated=false
	g.world.erase("door_wedge_gap")
	words="肩膀抵着门，手就空出来了。木楔要放在门退回去会扫过的地方。"

func let_go(g)->void:
	if seated:return
	hand="";shoulder=false;wind=true;keys_on_wood=false
	words="松开肩膀，看看风会把门推到哪儿。";g.persist()

func tick(g,dt:float)->void:
	if paused or not wind:return
	var stops:=insertable()
	var target:=stop_angle() if stops else 0.
	angle=move_toward(angle,target,minf(.20,dt)*.235)
	if not is_equal_approx(angle,target):return
	wind=false;seated=stops
	if seated:
		g.world["door_wedge_gap"]=angle
		if slip.offered(g,self):slip.age=0.
		if not g.world.get("father_home",false):g.fact("door_left_ajar")
		words="木楔吃住了劲。门稳稳留了"+breadth(angle)+"。"
	else:
		g.world.erase("door_wedge_gap");words="门轻轻合上了。木楔还在一旁，没抵住门底。"
	g.play_foley(TAP);g.persist()

func move_chip(p:Vector2)->void:
	chip=p.clamp(Vector2(119,143),Vector2(908,413))

func release_wood(g)->void:
	hand=""
	words="薄头放进门退回去的路上了。松肩试一试。" if insertable() else "木楔在门扫不到的地方。挪进门和门槛之间再试。"
	g.persist()

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if paused:return
	if hand in ["silk","tail"]:return
	if k==KEY_T:silk.tug.duet.listen(g,self);return
	if k==KEY_U:silk.tug.duet.invite(g,self);return
	if k==KEY_C and hand=="" and not wind and silk.tied(g):silk.tug.release_tail(g,self);return
	if k==KEY_B and hand=="" and not wind and silk.available(g):silk.change(g,self);return
	if k==KEY_F and hand=="" and g.fish_jamb.available(g):g.fish_jamb.open(g);return
	if k==KEY_P and slip.take(g,self):return
	if k==KEY_TAB:
		keys_on_wood=not keys_on_wood
		if keys_on_wood and not seated:take_ring(g);move_chip(KEY_PLACES[key_place]);release_wood(g)
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		if seated:take_ring(g);g.persist()
		else:let_go(g)
		return
	if k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W,KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]:
		var direction:=-1 if k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W] else 1
		if keys_on_wood:
			if seated:take_ring(g)
			key_place=clampi(key_place+direction,0,2);move_chip(KEY_PLACES[key_place]);release_wood(g)
		else:
			take_ring(g);angle=clampf(angle+direction*.052,0.,MAX_OPEN);g.persist()

func reachable(at:Vector2)->bool:
	return shoulder and not wind and not seated and (at-HINGE).angle()<=angle+.006

func rest_at(p:Vector2)->int:
	for i in KEY_PLACES.size():
		var at:Vector2=KEY_PLACES[i]
		if reachable(at) and Rect2(at-Vector2(96,21),Vector2(117,42)).has_point(p):return i
	return -1

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if paused:return
	if e is InputEventMouseMotion:
		if hand=="ring":angle=clampf(grabbed_angle+(p.y-offset.y)/(LENGTH*.835),0.,MAX_OPEN)
		elif hand=="wood":move_chip(p+offset)
		elif hand=="silk":silk.finger=p
		elif hand=="tail":silk.tug.pull(self,p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if hand=="tail":
			silk.tug.pull(self,p)
			silk.tug.release_tail(g,self)
			return
		if hand=="silk":silk.finish(g,self,p);return
		if hand=="wood":move_chip(p+offset);release_wood(g)
		elif hand=="ring":angle=clampf(grabbed_angle+(p.y-offset.y)/(LENGTH*.835),0.,MAX_OPEN);hand="";g.persist()
		return
	if CLOSE.has_point(p):leave(g);return
	if g.fish_jamb.BUTTON.has_point(p) and g.fish_jamb.available(g):g.fish_jamb.open(g);return
	if slip.take(g,self,p):return
	if RELEASE.has_point(p):
		if seated:take_ring(g);g.persist()
		else:let_go(g)
		return
	if Geometry2D.get_closest_point_to_segment(p,chip,chip+Vector2(62,30)).distance_to(p)<20.:
		if seated:take_ring(g)
		wind=false;hand="wood";offset=chip-p;keys_on_wood=false;return
	if silk.begin(g,self,p):return
	var stop:=rest_at(p)
	if stop>=0:
		keys_on_wood=true;key_place=stop
		move_chip(KEY_PLACES[stop]);release_wood(g)
		g.play_foley(WOOD)
		return
	if p.distance_to(ring())<52. or Geometry2D.get_closest_point_to_segment(p,HINGE,tip()).distance_to(p)<26.:
		take_ring(g);hand="ring";offset=p;grabbed_angle=angle;keys_on_wood=false

static func wood(v,p:Vector2,sc:float)->void:
	var box:=Rect2(p,Vector2(75,43)*sc)
	v.draw_texture_rect(WEDGE,Rect2(box.position+Vector2(1.7,4)*sc,box.size),false,Color("#2d231878"))
	v.draw_texture_rect(WEDGE,box,false)

func leaf(v,edge:Vector2)->void:
	var shadow:=PackedVector2Array([HINGE,edge,edge+Vector2(8,13),HINGE+Vector2(5,8)])
	v.draw_colored_polygon(shadow,Color("#39271c68"))
	var drawn:=Transform2D((edge-HINGE)/LENGTH,Vector2.DOWN,HINGE)
	v.draw_set_transform_matrix(drawn)
	v.draw_texture_rect(LEAF,Rect2(0,-HEIGHT,LENGTH,HEIGHT),false)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(FLOOR,Rect2(0,0,960,540),false)
	var edge:=tip()
	if angle>.003:
		var ray:=PackedVector2Array([Vector2(HINGE.x+LENGTH,HINGE.y),edge,edge+Vector2(-92,159),Vector2(956,326)])
		v.draw_polygon(ray,PackedColorArray([Color("#fff0b98c"),Color("#fff2bd65"),Color("#ffebaa00"),Color("#ffedb900")]))
	leaf(v,edge)
	Sight.draw(v,self)
	slip.draw(v,g,self)
	silk.draw(v,g,self)
	if g.fish_jamb.available(g):
		g.fish_jamb.Ink.action(v,g.fish_jamb.BUTTON,"F","看门框",false,g.fish_jamb.WARM)

func world_prop(v,g)->void:
	var gap:float=g.world.get("door_wedge_gap",0.)
	if silk.tied(g):silk.tag(v,g,Vector2(268,899),.35,-.23)
	var at:=PROP.get_center()
	if gap>0.:
		var a:=at+Vector2(4,5)
		v.draw_polygon(PackedVector2Array([a,a+Vector2(4+gap*36,0),a+Vector2(38+gap*65,-69),a+Vector2(21,-65)]),PackedColorArray([Color("#fff1b993"),Color("#ffe6b06c"),Color("#ffe2a800"),Color("#ffe2a800")]))
	wood(v,at-Vector2(14,7),.44)
