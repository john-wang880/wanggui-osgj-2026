extends RefCounted

const Paint := preload("res://carp_knot_art.gd")
const NOTE := "wooden_carp"
const PAGE := Rect2(717,171,211,126)
const FOOT := Vector2(111,496)
const NET := Rect2(22,313,153,144)
const REACH := 95.
const BACK := Rect2(20,18,117,44)
const TAKE := Rect2(341,397,278,54)
const KNOT := Vector2(480,253)
const STEP := PI*.5
const TAP := preload("res://assets/tea_wood_tap.wav")
const DIRECTIONS := [KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]
const MARK := Rect2(866,362,90,107)
var progress := 0.
var dragging := false
var last := 0.
var words := ""

func found(g) -> bool: return g.notes.has(NOTE)

func unlocked(g) -> bool:
	var slip=g.wayslip
	return slip.opened(g) and slip.route(g)=="west" and slip.stage(g,"west")==3

func back(g) -> bool:
	return unlocked(g) and g.wayslip.state(g).get("riddle",false)

func turn(g) -> void:
	var slip=g.wayslip
	var state: Dictionary=slip.state(g).duplicate()
	state["riddle"]=not back(g)
	if g.scene_walk.to_net: g.scene_walk.stop()
	g.world["wayside_slips"]=state
	g.play_foley(g.repair_drawer.RUSTLE)
	g.persist()

func near(g) -> bool:
	return g.room=="street" and g.hero.distance_to(FOOT)<REACH

func try_net(g) -> void:
	if not back(g) or found(g) or not near(g):return
	g.greeting.clear()
	g.scene_walk.stop()
	g.chosen_spot=""
	g.moving=false
	g.facing=3
	dragging=false
	progress=0.
	words=""
	g.screen="fish_knot"
	g.play_foley(TAP)
	g.renderer.queue_redraw()

func card_input(g,e: InputEvent) -> bool:
	if not unlocked(g):return false
	var looking:=back(g)
	if e is InputEventKey and e.pressed and not e.echo:
		var key:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if key in [KEY_PAGEUP,KEY_PAGEDOWN]:
			turn(g)
			return true
		if looking and key==KEY_L:
			study(g)
			return true
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var at: Vector2=g.renderer.make_input_local(e).position
	var paper: Vector2=at-g.wayslip.paper_offset(g)
	if PAGE.has_point(paper):
		turn(g)
		return true
	if not looking:return false
	if g.wayslip.COMPARE.has_point(paper):
		study(g)
		return true
	if g.wayslip.CARD.has_point(paper) or found(g) or g.room!="street":return false
	if not NET.has_point(g.cam+at/g.zoom_factor):return false
	if near(g):
		try_net(g)
	else:
		g.greeting.clear()
		g.scene_walk.stop()
		g.scene_walk.to_net=true
		g.scene_walk.route_to(g,FOOT)
	return true

func study(g) -> void:
	if found(g):
		open_note(g)
	elif near(g):
		try_net(g)
	elif g.room!="street":
		g.alert("娘说，这条鱼留在西岸。")
	elif g.hero.x>575:
		g.alert("网要挂起来晒，桥面上哪儿挂得住呢？")
	elif g.hero.y>608:
		g.alert("乌篷边的网还湿着。去家门口那一带看看。")
	else:
		g.alert("听见木头碰架子的声音了。靠近晾着网的地方。")

func open_note(g) -> void:
	g.scene_walk.stop()
	g.screen="walk"
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find(NOTE)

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
