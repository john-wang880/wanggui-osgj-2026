extends "res://wayside_secret.gd"

const Paint := preload("res://carp_knot_art.gd")
const NOTE := "wooden_carp"
const FOOT := Vector2(111,496)
const NET := Rect2(22,313,153,144)
const TAKE := Rect2(341,397,278,54)
const KNOT := Vector2(480,253)
const STEP := PI*.5
const DIRECTIONS := [KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]
const MARK := Rect2(866,362,90,107)
var progress := 0.
var dragging := false
var last := 0.
var words := ""

func _init() -> void:
	super("west","street",NET,FOOT,NOTE)

# The child's memory and the riddle are independent ways to notice the same
# wooden fish. Neither path unties it or completes any of the other drawings.
const STRING:=Vector2(91,357)
const THREAD_TIP:=Vector2(92,394)

func remembers(g)->bool:return g.wayslip.state(g).get("loose_net",false)

func revealed(g)->bool:
	var s=g.wayslip
	return back(g) or (remembers(g) and s.opened(g) and s.route(g)==itinerary and s.stage(g,itinerary)>0)

func thread_visible(g,s)->bool:
	if g.room!=room or not remembers(g) or not revealed(g) or back(g) or found(g):return false
	if g.mother_walk.afloat() or g.walking_with_father() or g.mother_walk.hand.joined(g) or s.matching.dragging:return false
	var at:Vector2=g.bank_hook.canvas(g,THREAD_TIP)
	return Rect2(35,116,879,302).has_point(at) and not s.CARD.grow(48).has_point(at-s.paper_offset(g))

# The string, the fish and the C prompt are one visible target.
func on_thread(g,at:Vector2)->bool:
	var top:Vector2=g.bank_hook.canvas(g,STRING)
	var tip:Vector2=g.bank_hook.canvas(g,THREAD_TIP)
	var p:=Geometry2D.get_closest_point_to_segment(at,top,tip+Vector2(0,29))
	return at.distance_squared_to(p)<=24.*24. or at.distance_squared_to(tip)<=27.*27.

func thread_input(g,s,e:InputEvent)->bool:
	var call_fish:bool=e is InputEventKey and e.pressed and not e.echo and KEY_C in [e.keycode,e.physical_keycode]
	var tap:bool=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if not (call_fish or tap) or not thread_visible(g,s):return false
	if tap:
		var at:Vector2=g.renderer.make_input_local(e).position
		if not on_thread(g,at):return false
	if g.scene_walk.to_secret:g.scene_walk.stop()
	else:approach(g)
	return true

func hang(v,g)->void:
	var p:Vector2=g.bank_hook.canvas(g,THREAD_TIP)
	var top:Vector2=g.bank_hook.canvas(g,STRING)
	Paint.cord(v,PackedVector2Array([top,top+Vector2(3,11),p-Vector2(2,11)]),.47)
	Paint.Ink.Light.wash(v,p,Vector2(42,31),0.,Color("#ffc359b3"))
	Paint.charm(v,p)
	Paint.Ink.wash(v,p+Vector2(0,28),Vector2(19,19))
	v.center(p+Vector2(0,33),"C",14,Paint.GOLD,true)

func begin(g) -> void:
	dragging=false
	progress=0.
	words=""
	g.screen="fish_knot"

func hint(g) -> void:
	if g.room!="street":
		g.alert("娘说，这条鱼留在西岸。")
	elif g.hero.x>575:
		g.alert("网要挂起来晒，桥面上哪儿挂得住呢？")
	elif g.hero.y>608:
		g.alert("乌篷边的网还湿着。去家门口那一带看看。")
	else:
		g.alert("听见木头碰架子的声音了。靠近晾着网的地方。")

func stop(g) -> void:
	dragging=false
	g.screen="walk"
	g.focus=0

func fish_at(t: float) -> Vector2:
	return KNOT+Vector2.from_angle(PI+t)*(139.+t*8.2)

func next_step() -> int:
	return mini(3,floori((progress+.001)/STEP))

func move(g,t: float) -> void:
	var previous:=next_step()
	progress=clampf(t,0.,TAU)
	words=""
	if progress>=TAU-.08:
		dragging=false
		progress=TAU
		g.fact(NOTE)
		if g.folded_note.is_empty():g.folded_note=NOTE
		g.play_foley(preload("res://assets/little_bell.wav"))
		g.persist()
	elif next_step()>previous:
		g.play_foley(TAP)

func pull(g,p:Vector2) -> void:
	if p.distance_to(KNOT)<55.:
		words="绕着结走，别从中间穿过去。"
		return
	var angle:=KNOT.angle_to_point(p)
	var change:=angle_difference(last,angle)
	last=angle
	# Crossing the knot or teleporting a pointer cannot skip half a turn.
	if absf(change)>STEP+.04:
		dragging=false
		words="线还缠着，再从小鱼这里拉。"
		return
	move(g,progress+change)

func control(g,e:InputEvent) -> void:
	var done:=found(g)
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_ESCAPE,KEY_Q]:stop(g)
		elif done:
			if k in [KEY_E,KEY_ENTER,KEY_TAB,KEY_SPACE]:open_note(g)
		elif k in DIRECTIONS:
			dragging=false
			if DIRECTIONS[next_step()]==k:move(g,(next_step()+1)*STEP)
			else:words="先往亮的那边绕。"
	elif e is InputEventMouse:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e is InputEventMouseButton:
			if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:stop(g)
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if not e.pressed:
					if dragging:pull(g,p)
					dragging=false
				elif BACK.has_point(p):stop(g)
				elif done:
					if TAKE.has_point(p):open_note(g)
				elif p.distance_to(fish_at(progress))<=76.:
					dragging=true
					last=KNOT.angle_to_point(p)
					words=""
		elif dragging and e is InputEventMouseMotion:pull(g,p)
