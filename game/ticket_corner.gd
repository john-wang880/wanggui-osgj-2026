extends RefCounted

const WASH := preload("res://assets/bowl_wash.tres")

const Light := preload("res://room_light.gd")
const Ink := preload("res://glance_ink.gd")
const KNOT := preload("res://assets/bundle_knot.webp")
const RUSTLE := preload("res://assets/paper_rustle.wav")
const REST := Vector2(422, 207)
const ANGLE := -.15
const SCALE := .72
const BAG := Rect2(157, 278, 179, 159)
const CLOSE := Rect2(818, 14, 122, 40)
const WINDOW := Rect2(43,16,233,133)
const KEEP := Rect2(648, 442, 115, 46)
const FOLLOW := Rect2(776, 442, 169, 46)
const PRINTS := [Vector2(-67,-41), Vector2(108,-14)]
const OBSERVATIONS := [
	"候船条上印着「西渡」。就在水街西头。",
	"红印断在纸茬上。沈娘手里该有另一半。"
]

var paper := REST
var grip := Vector2.INF
var selected := -1

func open(g) -> void:
	if g.room != "home" or not g.local_spots.has(g.stub.ID): return
	if g.hero.distance_squared_to(g.stub.FOOT) >= g.REACH_SQUARED: return
	release()
	selected = -1
	g.scene_walk.stop()
	g.source = g.stub.ID
	g.moving = false
	g.screen = "ticket_corner"
	g.play_foley(RUSTLE)

func release() -> void:
	paper = REST
	grip = Vector2.INF

func close(g) -> void:
	release()
	g.screen = "walk"
	g.chosen_spot = g.stub.ID

func take(g, follow: bool) -> void:
	close(g)
	g.chosen_spot = ""
	if not g.stub.collect(g): return
	if follow and can_visit(g):
		follow_to_ferry(g)
	else:
		g.alert("收好了。去西渡，给沈娘看看这半张渡条。" if can_visit(g) else "收好了。等沈娘回到渡口再问她。", 3.2)
		g.persist()

func follow_to_ferry(g) -> void:
	g.guide_from_note("ferry_guest_stub", "去找")
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)

func to_window(g) -> void:
	if not g.local_spots.has("home_window"): return
	close(g)
	if not g.stub.collect(g): return
	g.chosen_spot = ""
	g.persist()
	g.scene_walk.carry_to_window(g)

func can_visit(g) -> bool:
	return not g.world.get("crew", false) or g.world.get("rescued", false)

func key(g, k: Key) -> void:
	match k:
		KEY_A, KEY_LEFT: selected = 0
		KEY_D, KEY_RIGHT: selected = 1
		KEY_ESCAPE: close(g)
		KEY_E, KEY_ENTER, KEY_SPACE: take(g, false)
		KEY_L: to_window(g)
		KEY_O:
			if can_visit(g): take(g, true)

func over_bag() -> bool:
	return grip.is_finite() and BAG.grow(18).has_point(paper)

func pointer(g, e: InputEventMouse, at: Vector2) -> void:
	if e is InputEventMouseMotion:
		if grip.is_finite():
			paper = (at - grip).clamp(Vector2(107, 68), Vector2(852, 407))
		return
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return
	if not e.pressed:
		if not grip.is_finite(): return
		if WINDOW.has_point(at) or WINDOW.has_point(paper): to_window(g)
		elif BAG.grow(10).has_point(at) or over_bag(): take(g, false)
		else: release()
		return
	if CLOSE.has_point(at): close(g)
	elif WINDOW.has_point(at): to_window(g)
	elif KEEP.has_point(at): take(g, false)
	elif FOLLOW.has_point(at) and can_visit(g): take(g, true)
	elif BAG.has_point(at): take(g, false)
	else:
		var local := (at - REST).rotated(-ANGLE) / SCALE
		if not Rect2(-173,-127,343,255).has_point(local): return
		selected = 0 if local.x < 58 else 1
		grip = at - REST
		g.play_foley(RUSTLE)

func draw(v, g) -> void:
	var bowl = g.bowl_setting
	bowl.draw_table(v)
	if g.Map.Supper.where(g.world) == "table":
		v.draw_circle(bowl.RING+Vector2(3, 6), bowl.RADIUS, Color("#38261572"), true, -1, true)
		v.draw_set_transform(bowl.RING, (bowl.WINDOW - bowl.RING).angle(), Vector2.ONE)
		v.draw_texture_rect(bowl.BOWL, Rect2(-55,-55,110,110), false)
		v.draw_set_transform(Vector2.ZERO)
	var lit := grip.is_finite() and WINDOW.has_point(paper)
	if g.local_spots.has("home_window"):
		var sun := WINDOW.get_center()
		if lit: Light.wash(v,sun,Vector2(236,166),0,Color("#ffeab6ed"))
		else: Ink.wash(v,sun,Vector2(128,52))
		for i in 2:
			v.draw_arc(sun,155 if lit else 61,i*PI+.2,i*PI+2.4,30,Color("#fff4c9da"),2,true)
		if not lit: v.center(sun+Vector2(0,6),"L  举到窗前",17,v.CREAM,true)
	var bag := BAG.grow(5) if over_bag() else BAG
	v.draw_texture_rect(KNOT, Rect2(bag.position + Vector2(4, 7), bag.size), false, Color("#38261585"))
	v.draw_texture_rect(KNOT, bag, false)
	var lift := 12 if grip.is_finite() else 0
	var scale_ := SCALE * 1.06 if grip.is_finite() else SCALE
	v.draw_set_transform(paper, ANGLE, Vector2.ONE * scale_)
	var size := Vector2(645, 255)
	var origin := Vector2(-173, -127)
	v.draw_texture_rect(g.stub.HOME, Rect2(origin+Vector2(4+lift, 6+lift), size), false, Color("#361c107e"))
	v.draw_texture_rect(g.stub.HOME, Rect2(origin, size), false, Color("#fff7e7"))
	if selected >= 0 and not grip.is_finite():
		var point: Vector2 = PRINTS[selected]
		var half := Vector2(39, 51) if selected == 1 else Vector2(78, 34)
		for direction in [Vector2(-1,-1), Vector2(1,-1), Vector2(-1,1), Vector2(1,1)]:
			var mark: Vector2 = point + half * direction
			var lines := PackedVector2Array([mark - Vector2(0, 16*direction.y), mark, mark - Vector2(16*direction.x, 0)])
			v.draw_polyline(lines, Color("#8f432bcc"), 2.1, true)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(WASH, Rect2(0, 360, 960, 180), false)
	var line: String = "爹留下的半张渡条。另一半呢？"
	if selected >= 0: line = OBSERVATIONS[selected]
	if grip.is_finite():
		line = "松手，收进包里。" if over_bag() else "把纸移向窗光，或放到蓝花包袱上。"
		if lit: line = "松手去后窗，看看纸里藏着什么。"
	v.journal_label(Vector2(32, 475), line, 20, v.CREAM, true)
	v.label_text(Vector2(33, 516), "点字或红印细看　·　A / D 换一处　·　拖到包袱上收好", 15, v.MINT)
	v.wick_cursor(KEEP.position + Vector2(17, 25))
	v.journal_label(KEEP.position + Vector2(34, 30), "E  收好", 18, v.GOLD, true)
	if can_visit(g): v.journal_label(FOLLOW.position + Vector2(8, 30), "O  带去找沈娘", 18, v.GOLD, true)
	Ink.wash(v,CLOSE.get_center(),Vector2(118,56))
	v.center(CLOSE.get_center()+Vector2(0,5),"Esc  放回",16,v.CREAM,true)
