extends RefCounted

# The dry bank stays clear around the hands. Sample the current room plate
# (home and tea share a texture) without reading back the viewport.
const WASH := preload("res://assets/talk_wash.tres")
const LIGHT := preload("res://room_light.gd")
const FLOAT := preload("res://assets/roll_float.webp")
const LAMP := preload("res://assets/lamp_body.tres")
const WIDTH := 332
const PITCH := 42
const LIMIT := 8
const GOLD := Color("#ffdc93")
const IVORY := Color("#fcf2d9")
const SOFT := Color("#b8ccc0")
const LABELS := {"lamp_detail":"木托旧灯", "eaves_order":"檐下的茶", "sketch_first":"豆子的画"}

static func position(g) -> Vector2:
	var spot: Dictionary = g.local_spots.get(g.source, {})
	if g.source == "rack": return Vector2(457, 620)
	if g.source == "lamp": return g.landing.float_box(g).get_center()
	if g.source == "outlet": return g.Channel.NORTH_POINTS[2]
	if g.source == "inlet": return g.ribbon.WORLD_INLET.get_center()
	return spot.get("p", g.hero) - Vector2(0, 16)

static func row_box(g) -> Rect2:
	var mid: float = ((position(g).x + g.hero.x) * .5 - g.cam.x) * g.zoom_factor
	var height := 165 + PITCH * mini(LIMIT, g.options.size() + 1)
	return Rect2(32 if mid >= 480 else 960 - WIDTH - 32, floorf((540 - height) * .5) + 112, WIDTH, PITCH)

static func first(g) -> int:
	# Conversation.prepare resets this cursor on every visit. Keep it stable
	# when hovering the top of a scrolled list, even after wrapping by key.
	return clampi(g.talk_first, maxi(0, g.focus - LIMIT + 1), mini(g.focus, maxi(0, g.options.size() + 1 - LIMIT)))

static func row_at(g, at: Vector2) -> int:
	var box := row_box(g)
	if at.distance_to(box.position + Vector2(53,-61)) < 44 and g.focus < g.options.size(): return g.focus
	var slot := floori((at.y - box.position.y) / PITCH)
	if slot < 0 or slot >= LIMIT or not box.has_point(at - Vector2(0, slot * PITCH)): return -1
	var index := first(g) + slot
	return index if index <= g.options.size() else -1

static func move(g, step: int, wrap: bool) -> void:
	var index: int = g.focus + step
	g.focus = posmod(index, g.options.size() + 1) if wrap else clampi(index, 0, g.options.size())
	g.talk_first = first(g)

static func key(g, k: Key) -> bool:
	match k:
		KEY_W, KEY_UP: move(g,-1,true)
		KEY_S, KEY_DOWN: move(g,1,true)
		KEY_PAGEUP: move(g,-LIMIT,false)
		KEY_PAGEDOWN: move(g,LIMIT,false)
		_: return false
	return true

static func detail(v, g, center: Vector2) -> void:
	var plate: Sprite2D = g.scene_view.painted_plate
	if plate.texture == null: return
	var region := plate.region_rect
	var radius := Vector2(111,111) / plate.scale
	var source := (region.position + position(g) / plate.scale).clamp(region.position + radius, region.end - radius)
	var points := PackedVector2Array()
	var coords := PackedVector2Array()
	for i in 48:
		var dir := Vector2.from_angle(TAU * i / 48.)
		points.append(center + dir * 42)
		coords.append((source + dir * radius) / plate.texture.get_size())
	v.draw_colored_polygon(points, Color.WHITE, coords, plate.texture)

static func medallion(v, g, p: Vector2) -> void:
	var action: String = g.options[g.focus][1] if g.focus < g.options.size() else ""
	v.draw_circle(p, 43, Color("#284643"), true, -1, true)
	LIGHT.wash(v, p, Vector2(66,66), 0, Color("#f5ce8680"))
	match action:
		"light", "mounted", "bench:read": v.draw_texture_rect(LAMP, Rect2(p-Vector2(23,39), Vector2(46,78)), false)
		"racklook":
			v.draw_set_transform(p, -.18, Vector2(.52,.52))
			g.lamp_bench.rag(v,Vector2.ZERO)
			v.draw_set_transform(Vector2.ZERO)
		"makefloat", "launch", "reverse", "ditchmark", "ditchsouth":
			v.draw_texture_rect(FLOAT,Rect2(p-Vector2(32,32),Vector2(64,64)),false)
		"catch","mouth","channelwait","ditchdrop","ditchlook":
			v.draw_texture_rect(g.ribbon.CHIP,Rect2(p-Vector2(36,8),Vector2(72,16)),false)
			v.draw_line(p+Vector2(-22,14),p+Vector2(10,14),SOFT,1.4,true)
			v.draw_line(p+Vector2(6,19),p+Vector2(26,19),SOFT,1,true)
		"borrow": v.draw_texture_rect(g.duck_course.POLE, Rect2(p-Vector2(38,41), Vector2(76,82)), false)
		"duck:open": v.draw_texture_rect(g.duck_course.DUCK, Rect2(p-Vector2(40,14), Vector2(81,28)), false)
		"reach","floatlook": v.draw_texture_rect(g.landing.FLOAT, Rect2(p-Vector2(41,21), Vector2(82,42)), false)
		_: detail(v, g, p)
	v.draw_arc(p, 43, 0, TAU, 60, Color("#d7be89"), 1.5, true)
	v.draw_arc(p, 47, .34, 3.9, 36, Color("#dbb7779e"), 1, true)
	v.draw_circle(p + Vector2.from_angle(.34) * 47, 2.8, GOLD, true, -1, true)

static func draw(v, g) -> void:
	var box := row_box(g)
	var origin := box.position
	if origin.x > 480: v.draw_set_transform(Vector2(960,0), 0, Vector2(-1,1))
	v.draw_texture_rect(WASH, Rect2(0,0,536,540), false)
	v.draw_set_transform(Vector2.ZERO)
	medallion(v, g, origin + Vector2(53,-61))
	var spot: Dictionary = g.local_spots.get(g.source,{})
	var title: String = spot.get("label", LABELS.get(g.source,"细看"))
	var area: String = g.Map.NAMES.get(g.room,"水街")
	v.label_text(origin + Vector2(121,-71), area, 15, SOFT)
	v.label_text(origin + Vector2(120,-34), title, mini(29, floori(205./maxi(1,title.length()))), IVORY, true)
	var start := first(g)
	var count: int = g.options.size()+1
	var visible_rows := mini(count,LIMIT)
	v.draw_line(origin + Vector2(8,-5), origin + Vector2(WIDTH-10,-5), Color("#dec48a70"), 1)
	for i in visible_rows:
		var index := start+i
		var pos := origin + Vector2(0, i*PITCH)
		var hot: bool = index == g.focus
		var back: bool = index == g.options.size()
		var words: String = "收手" if back else g.options[index][0]
		if hot:
			v.draw_texture_rect(v.TITLE_SHADE, Rect2(pos, Vector2(WIDTH,PITCH)), false, Color("#eac5838f"))
			v.wick_cursor(pos + Vector2(18,22))
		var size := 20 if hot else 18
		while size > 12 and v.SERIF.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > WIDTH-44: size -= 1
		v.label_text(pos + Vector2(39,28), words, size, GOLD if hot else (SOFT if back else IVORY), true)
	var bottom := origin + Vector2(9,visible_rows*PITCH+6)
	v.draw_line(bottom, bottom+Vector2(WIDTH-18,0), Color("#c7bd9663"), 1)
	v.label_text(bottom+Vector2(4,28), "↑ ↓  选择　　 E  动手　　 Esc  收手", 14, SOFT)
	if count > LIMIT: v.label_text(bottom+Vector2(270,28), "%d / %d" % [g.focus+1,count], 14, GOLD)
