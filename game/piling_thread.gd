extends RefCounted

# Hold the paper or the loose strand, never the saved rubbing itself.
const EDGE := Rect2(598,158,67,223)
const HANDLE := Vector2(681,267)
const PRINT := Rect2(188,113,583,310)
const ROOT := Vector2(380,358)
const TIP := Vector2(558,345)
const ASK := Rect2(752,478,179,49)
const DISTANCE := 102.
const GLOW := Color("#ffda89")
const SHADE := Color("#112d29")
const Ink := preload("res://town_chart_art.gd")
var grip := ""
var start := Vector2.ZERO
var tip := TIP
var peeled := 0.0
var held := false

func reset() -> void:
	grip = ""
	held = false
	tip = TIP
	peeled = 0

func found(g) -> bool:
	return g.notes.has("piling_hemp")

func may_ask(g) -> bool:
	return found(g) and not g.notes.has("piling_twist") and g.room == "street" and g.local_spots.has("boatwoman")

func take(g, page) -> void:
	if found(g): return
	reset()
	g.fact("piling_hemp")
	g.play_foley(preload("res://assets/hemp_smooth.wav"))
	page.message = "两股麻反着捻，缝里还夹着一根细细的红丝。"
	g.persist()

func seek(g, page) -> void:
	if not may_ask(g): return
	page.rest(g)
	g.chosen_spot = ""
	g.guide_from_note("piling_hemp","找沈娘认一认")
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)

func tick(g, page, dt: float) -> void:
	if not held: return
	tip.x += dt * 134
	if tip.x >= TIP.x + DISTANCE: take(g,page)

func press(g, page, at: Vector2) -> bool:
	if page.lifted:
		if may_ask(g) and ASK.has_point(at):
			seek(g,page)
			return true
		if found(g) or not PRINT.has_point(at): return false
		if at.distance_to(tip) > 39:
			page.message = "看，宽印里有一截翘起来的麻头。"
			return true
		held = false
		grip = "strand"
		start = at - (tip - TIP)
		page.message = ""
	elif page.mounted and page.ready(g) and (EDGE.has_point(at) or at.distance_to(HANDLE) < 22):
		grip = "paper"
		start = at
		page.direction = 0
		page.rubbing = false
	else: return false
	return true

func drag(g, page, at: Vector2, release: bool) -> void:
	if grip == "paper":
		peeled = clampf(start.x - at.x,0.,page.SHEET.size.x)
		if release:
			var clear := peeled > 183.
			reset()
			if clear: page.lift(g)
			else: page.message = "捏住右边的纸角，往左揭过半张。"
	elif grip == "strand":
		var d := at - start
		tip = TIP + d.clamp(Vector2(-27,-72),Vector2(150,63))
		if release:
			var along := d.x >= DISTANCE and absf(d.y) <= 60.
			reset()
			if along: take(g,page)
			else: page.message = "往上挑会带起纸毛。捏住麻头，顺着宽印往右抽。"

# The fold lies halfway between the original edge and the finger. Show
# the unprinted reverse as the free edge travels back over the front.
func fold(v, page) -> void:
	var sheet: Rect2 = page.SHEET
	var width := maxf(peeled * .5, 12.)
	var crease := sheet.end.x-width
	var back := Rect2(crease-width,sheet.position.y,width,sheet.size.y)
	var source := Rect2(0,0,page.PRINT.get_width()*(1.-width/sheet.size.x),page.PRINT.get_height())
	# The charcoal plate is transparent between strokes.
	v.draw_texture_rect_region(page.PAPER, Rect2(sheet.position,sheet.size-Vector2(width,0)), source)
	page.ink(v,sheet,source)
	Ink.mist(v,Rect2(back.position-Vector2(13,-3),back.size+Vector2(8,-6)), Color("#24140300"),Color("#2414039a"),true)
	v.draw_texture_rect(page.PAPER,back,false)
	Ink.mist(v,back, Color("#fff9da24"), Color("#88501e8c"),true)
	v.draw_line(Vector2(crease,sheet.position.y+6),Vector2(crease,sheet.end.y-6),GLOW,2,true)
	if grip == "":
		var corner := HANDLE
		v.draw_circle(corner,19,Color("#102b26b8"),true,-1,true)
		v.draw_polyline(PackedVector2Array([corner+Vector2(4,-9),corner-Vector2(5,0),corner+Vector2(4,9)]),GLOW,2,true)

func strand(v, pos: Vector2, end: Vector2, scale: float, marked: bool) -> void:
	var path := PackedVector2Array()
	var slack := clampf(1.-(end.x-pos.x-178*scale)/(DISTANCE*scale),0.,1.)
	for i in 45:
		var t := i / 44.
		path.append(pos.lerp(end,t)+Vector2(0,slack*scale*(sin(t*PI*3)*7+sin(t*PI)*6+sin(t*PI*7)*2)))
	v.draw_polyline(path,Color("#502d18bc"),8*scale,true)
	v.draw_polyline(path,Color("#c88542"),5.5*scale,true)
	for j in range(0,43,2):
		v.draw_line(path[j]+Vector2(0,2)*scale,path[j+1]-Vector2(0,2)*scale,Color("#ffe1a2"),2.4*scale,true)
	if marked: v.draw_polyline(path,Color("#bf3527"),1.7*scale,true)
	for j in range(-2,3):
		v.draw_line(end,end+Vector2(14-abs(j)*3,j*4)*scale,Color("#a64227") if marked and j == -2 else Color("#bc7836"),1.7*scale,true)

func exhibit(v, g) -> void:
	if found(g):
		strand(v,Vector2(373,354),Vector2(591,347),1.,true)
		return
	strand(v,ROOT,tip,1.,false)
	v.draw_arc(tip,20,0,TAU,48,SHADE,3,true)
	v.draw_arc(tip,20,0,TAU,48,GLOW,1.6,true)
	var goal := TIP + Vector2(DISTANCE,0)
	if tip.x < goal.x-26:
		v.draw_dashed_line(tip+Vector2(23,0),goal,Color("#985330"),2,5,true,true)
		v.draw_polyline(PackedVector2Array([goal-Vector2(7,5),goal,goal-Vector2(7,-5)]),Color("#985330"),2,true)
