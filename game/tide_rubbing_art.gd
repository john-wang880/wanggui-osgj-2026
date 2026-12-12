extends RefCounted

# Coordinates shared by the close-up, the input controller and the saved impression.
static var SHORE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tide_rubbing.webp")
static var STONE_INK:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/tide_stone_ink.webp")
const STONE_PAPER := Rect2(126, 90, 292, 94)
const ROW_STEP := 50
const NAIL := Vector2(272, 158)
const MUD_HEIGHT := 211.0
const WATER_HEIGHT := 263.0
const TRAY := Rect2(637, 138, 278, 61)
const MAIN_BUTTON := Rect2(695, 398, 208, 37)
const ALT_BUTTON := Rect2(695, 444, 208, 32)
const COPY_COMPARISON := Rect2(505, 478, 223, 40)
const CLOSE_COMPARISON := Rect2(752, 478, 150, 40)
const INK := Color("#283d37")
const GOLD := Color("#efbf79")
const PAPER := Color("#eee3c6")
const PALE := Color("#c0cfbd")
const MUD_PROFILE := [0, 2, 1, -2, -3, -1, 0, 2, 2, -1, -2, 0, -1, -4, -4, -2, -1, 1, 0, -1, 1]

static func sheet_rect(slot:int) -> Rect2:
	return Rect2(STONE_PAPER.position + Vector2.DOWN * ROW_STEP * clampi(slot, 0, 2), STONE_PAPER.size)

static func paint(view, g) -> void:
	var rubbing = g.rubbing
	var slot:int = clampi(rubbing.slot, 0, 2)
	var site := sheet_rect(slot)
	_draw_shore(view)
	_landmarks(view)
	match rubbing.phase:
		"rub":
			_paper_shadow(view, site)
			impression(view, site, slot, rubbing.mask)
			var pad_x := site.position.x + site.size.x * (clampi(rubbing.pad, 0, 7) + 0.5) / 8.0
			_tampon(view, Vector2(pad_x, site.end.y - 2))
		"lift":
			_paper_shadow(view, TRAY)
			impression(view, TRAY, slot, rubbing.mask)
			_turned_corner(view, TRAY)
		_:
			_registration(view, site)
			_paper_shadow(view, TRAY)
			impression(view, TRAY, slot, 0)
			_turned_corner(view, TRAY)
	_draw_controls(view, g)

# Both sheets use the same stone scale, even when the player set them at different heights.
static func compare(view, g) -> void:
	view.draw_rect(Rect2(34, 28, 892, 500), Color("#203731f8"))
	view.label_text(Vector2(65, 74), "茶柜边的两张拓片", 28, PAPER, true)
	view.draw_line(Vector2(65, 92), Vector2(895, 92), Color("#859788"), 1)
	var scale_factor := 340.0 / STONE_PAPER.size.x
	var top := 167.0
	for level in 3:
		var y := top + (level * ROW_STEP + STONE_PAPER.size.y * 0.5) * scale_factor
		view.draw_line(Vector2(70, y), Vector2(890, y), Color("#768a796b"), 1)
		view.center(Vector2(480, y + 6), ["上段", "中段", "下段"][level], 15, PALE)
	for index in 2:
		var x := 79.0 if index == 0 else 541.0
		var slip:Dictionary = g.rubbing.saved(g.world, "tide_shop_print" if index == 0 else "tide_print")
		view.label_text(Vector2(x, 135), "柜边木夹" if index == 0 else "随身手记", 20, GOLD, true)
		var sheet := Rect2(Vector2(x, top + slip.slot * ROW_STEP * scale_factor), STONE_PAPER.size * scale_factor)
		_paper_shadow(view, sheet)
		impression(view, sheet, slip.slot, slip.mask)
		view.wrapped_text(Vector2(x, 422), g.rubbing.describe(slip.slot, slip.mask), 343, 16, PAPER, 22)
	var caption := "誊一张水尺笺"
	if g.rubbing.matches_letter(g.world):caption = "已誊入手记"
	elif not g.rubbing.tide_letter(g.world).is_empty():caption = "重誊水尺笺"
	_button(view, g.tide_window.ENTER, "F", "拿到窗前叠看", false)
	_button(view, COPY_COMPARISON, "R", caption, false)
	_button(view, CLOSE_COMPARISON, "E", "收起拓片", true)

static func _draw_shore(view) -> void:
	# The water contact is at 82% in the original print. Keep that edge under the gauge's lowest tick.
	var source_size:Vector2 = SHORE.get_size()
	var water_edge := roundf(source_size.y * 0.82)
	view.draw_texture_rect_region(SHORE, Rect2(0, 0, 960, WATER_HEIGHT),
		Rect2(0, 0, source_size.x, water_edge))
	view.draw_texture_rect_region(SHORE, Rect2(0, WATER_HEIGHT, 960, 352 - WATER_HEIGHT),
		Rect2(0, water_edge, source_size.x, source_size.y - water_edge))

static func mud_y(x:float) -> float:
	var step := (x - STONE_PAPER.position.x) / STONE_PAPER.size.x * (MUD_PROFILE.size() - 1)
	step = clampf(step, 0.0, MUD_PROFILE.size() - 1.001)
	return MUD_HEIGHT + lerpf(MUD_PROFILE[floori(step)], MUD_PROFILE[floori(step) + 1], fmod(step, 1.0))

static func _landmarks(view) -> void:
	# An engraved scale carries exactly one copper nail. The tag and paper never obscure its reference ticks.
	var x := 107.0
	view.draw_line(Vector2(x, 99), Vector2(x, 279), Color("#3d5247"), 2.2, true)
	view.draw_line(Vector2(x + 2, 99), Vector2(x + 2, 279), Color("#bdd0b5"), 1.0, true)
	for i in 7:
		var y := NAIL.y + (i - 2) * 26.25
		var length_ := 17 if i % 2 == 0 else 8
		view.draw_line(Vector2(x, y), Vector2(x + length_, y), Color("#3a4c41"), 2.0, true)
		view.draw_line(Vector2(x + 1, y + 2), Vector2(x + length_, y + 1.6), Color("#d0d0af"), 1.0, true)
	var shore := PackedVector2Array()
	var mud_top := PackedVector2Array()
	var mud_edge := PackedVector2Array()
	for i in 66:
		var at_x := 85.0 + i * 5.5
		var top := mud_y(at_x)
		var edge := clampf(minf(i / 8.0, (65 - i) / 8.0), 0.0, 1.0)
		mud_top.append(Vector2(at_x, top))
		mud_edge.append(Vector2(at_x, top + edge * (2.2 + (i * 19 % 6) * 0.47)))
		shore.append(Vector2(at_x, WATER_HEIGHT + sin(at_x * 0.055) * 1.45 + cos(at_x * 0.14) * 0.4))
	var wet_band := mud_top.duplicate()
	for i in range(mud_edge.size() - 1, -1, -1):
		wet_band.append(mud_edge[i])
	var soaked := mud_edge.duplicate()
	for i in range(mud_edge.size() - 1, -1, -1):
		var width_fraction := sin(PI * i / (mud_edge.size() - 1))
		var depth := (5 + (i * 5 % 7) * 0.9) * width_fraction
		soaked.append(mud_edge[i] + Vector2.DOWN * depth)
	view.draw_colored_polygon(soaked, Color("#445a5535"))
	view.draw_colored_polygon(wet_band, Color("#675d4d"))
	view.draw_polyline(mud_top, Color("#8e795a"), 1.4, true)
	for i in range(4, 63, 3):
		var dirt:Vector2 = mud_edge[i]
		view.draw_line(dirt, dirt + Vector2(-1.6, 1.8 + (i * 17 % 7)), Color("#746650a3"), 1.3, true)
	view.draw_polyline(shore, Color("#36584b"), 3, true)
	for i in range(3, 61, 7):
		view.draw_polyline(shore.slice(i, i + 4), Color("#a3c7bb"), 1.45, true)
	_nail(view)

static func _nail(view) -> void:
	var p := NAIL
	view.draw_circle(p + Vector2(2, 3), 10.7, Color("#243844a6"), true, -1, true)
	var head := PackedVector2Array()
	for i in 12:
		var a := i * TAU / 12.0
		head.append(p + Vector2(cos(a), sin(a)) * (8.9 + (i * 11 % 7) * 0.23))
	view.draw_colored_polygon(head, Color("#3a4c48"))
	view.draw_arc(p, 7.8, 0.6, 5.6, 22, Color("#b09359"), 2.1, true)
	view.draw_circle(p + Vector2(-1, -1), 5.6, Color("#9c855b"), true, -1, true)
	view.draw_line(p - Vector2(3.6, 2), p + Vector2(3.2, 2.4), Color("#454b47"), 1.8, true)
	view.draw_line(p + Vector2(-3.6, -3.7), p + Vector2(-0.4, -5.2), Color("#dfc48b"), 1.4, true)

static func _registration(view, site:Rect2) -> void:
	# Open corners, so that moving the paper never covers the evidence before it is attached.
	for i in 4:
		var at := Vector2(site.position.x if i % 2 == 0 else site.end.x, site.position.y if i < 2 else site.end.y)
		var dx := Vector2.RIGHT * (1 if i % 2 == 0 else -1)
		var dy := Vector2.DOWN * (1 if i < 2 else -1)
		var bracket := PackedVector2Array([at + dx * 14, at, at + dy * 9])
		view.draw_polyline(bracket, INK, 3, true)
		view.draw_polyline(bracket, GOLD, 1.5, true)

static func _paper_shadow(view, card:Rect2) -> void:
	view.draw_colored_polygon(PackedVector2Array([
		card.position + Vector2(3, 4), Vector2(card.end.x + 4, card.position.y + 4),
		card.end + Vector2(4, 5), Vector2(card.position.x + 3, card.end.y + 3)
	]), Color("#28392d94"))

static func _turned_corner(view, card:Rect2) -> void:
	var e := card.end
	var fold := PackedVector2Array([e - Vector2(24, 0), e - Vector2(0, 16), e - Vector2(3, 4)])
	view.draw_colored_polygon(fold, Color("#bcbba1"))
	view.draw_line(fold[0], fold[1], Color("#f6ecce"), 1.7, true)

static func _paper_outline(card:Rect2) -> PackedVector2Array:
	var torn := PackedVector2Array()
	for edge in 2:
		for i in 33:
			var u := i / 32.0 if edge == 0 else 1.0 - i / 32.0
			var fiber := ((i * 31 + edge * 7) % 13) / 13.0
			var v := 0.012 + fiber * 0.017 if edge == 0 else 0.991 - fiber * 0.018
			torn.append(card.position + Vector2(u, v) * card.size)
	return torn

static func _onto(card:Rect2, site:Rect2, point:Vector2) -> Vector2:
	return card.position + (point - site.position) / site.size * card.size

# The journal calls this with the two values actually saved. An untouched band stays bare.
static func impression(view, card:Rect2, slot:int, mask:int, paper_opacity:float=1.0) -> void:
	if card.size.x < 1 or card.size.y < 1:
		return
	var site := sheet_rect(slot)
	var scale_ := minf(card.size.x / site.size.x, card.size.y / site.size.y)
	view.draw_colored_polygon(_paper_outline(card), Color(PAPER, paper_opacity))
	for i in 21:
		var pos := Vector2((i * 41 % 97 + 1) / 100.0, (i * 23 % 79 + 11) / 100.0)
		var fiber := card.position + pos * card.size
		view.draw_line(fiber, fiber + Vector2(card.size.x * 0.014, -scale_), Color("#a7a28a71"), maxf(0.6, scale_), true)
	for band in 8:
		if mask & (1 << band):
			_ink_band(view, card, site, band, slot, scale_)

static func _ink_band(view, card:Rect2, site:Rect2, band:int, slot:int, scale_:float) -> void:
	var left := site.position.x + site.size.x * band / 8.0
	var width_ := site.size.x / 8.0
	# This transparent ink plate samples the very same carved stone visible under the sheet.
	# A slight top and bottom margin keeps the raw deckled edge white.
	var source := Rect2((left - STONE_PAPER.position.x) * 2,
		(site.position.y - STONE_PAPER.position.y + 3) * 2, width_ * 2, (site.size.y - 6) * 2)
	var origin := _onto(card, site, Vector2(left, site.position.y + 3))
	var size_ := Vector2(card.size.x / 8.0, card.size.y * (site.size.y - 6) / site.size.y)
	view.draw_texture_rect_region(STONE_INK, Rect2(origin, size_), source)
	if slot <= 1 and band in [3, 4]:
		var side := -1.0 if band == 3 else 1.0
		var half_nail := PackedVector2Array()
		for i in 15:
			var a := -PI * 0.5 + i * PI / 14.0
			var radius := 9.1 + (i * 11 % 5) * 0.24
			half_nail.append(_onto(card, site, NAIL + Vector2(side * cos(a), sin(a)) * radius))
		view.draw_colored_polygon(half_nail, INK)
		view.draw_polyline(half_nail, Color("#45575a"), maxf(0.8, 1.5 * scale_), true)
		var worn_rim := PackedVector2Array()
		for i in 8:
			var a := 0.12 + i * 0.15
			worn_rim.append(_onto(card, site, NAIL + Vector2(side * cos(a), sin(a)) * 6.5))
		view.draw_polyline(worn_rim, Color("#b4b9a5"), maxf(0.6, 1.25 * scale_), true)
		var middle := _onto(card, site, NAIL)
		view.draw_line(middle, _onto(card, site, NAIL + Vector2(side * 4.8, side * 3.2)), PAPER, maxf(0.7, 1.45 * scale_), true)
	if slot >= 1:
		var mud := PackedVector2Array()
		for i in 12:
			var x := left + i * width_ / 11.0
			mud.append(_onto(card, site, Vector2(x, mud_y(x))))
		view.draw_polyline(mud, Color("#354b51"), maxf(0.85, 2.5 * scale_), true)
		for i in 4:
			var at_x := left + (i + 0.5) * width_ / 4
			var at_y := mud_y(at_x)
			view.draw_line(_onto(card, site, Vector2(at_x, at_y)), _onto(card, site, Vector2(at_x - 1, at_y + (i * 3 + band * 5) % 8 + 1)), Color("#5d665a"), maxf(0.65, 1.7 * scale_), true)
	if slot == 2:
		# Feathered bleeding at the present water level is distinct from the dry, jagged silt line.
		for i in 6:
			var x := left + (i + 0.55) * width_ / 6.0
			var top := WATER_HEIGHT + sin(x * 0.055) * 1.45
			var depth := 2.0 + (i * 7 + band * 5) % 11
			view.draw_line(_onto(card, site, Vector2(x - 1.4, top)), _onto(card, site, Vector2(x + 1.1, top + depth)), Color("#6a888797"), maxf(0.8, 3.7 * scale_), true)

static func _tampon(view, base:Vector2) -> void:
	# A small indigo silk rubbing pad; the hand leaves the recorded band visible above it.
	var shape := PackedVector2Array()
	for p:Vector2 in [Vector2(-19, 1), Vector2(-17, -7), Vector2(-12, -15), Vector2(-5, -21), Vector2(-7, -30), Vector2(-1, -32), Vector2(6, -26), Vector2(4, -20), Vector2(12, -15), Vector2(18, -7), Vector2(20, 0), Vector2(12, 4), Vector2(-9, 5)]:
		shape.append(base + p)
	view.draw_colored_polygon(shape, Color("#385b52"))
	view.draw_polyline(shape, Color("#829694"), 1.4, true)
	for i in 4:
		view.draw_line(base + Vector2(i - 4, -18), base + Vector2(i * 8 - 14, -2), Color("#648a8c"), 1.3, true)
	view.draw_line(base + Vector2(-6, -21), base + Vector2(5, -20), Color("#d5b87b"), 2, true)
	view.draw_line(base + Vector2(-15, 2), base + Vector2(13, 2), Color("#293e36"), 2.4, true)

static func _draw_controls(view, g) -> void:
	var rubbing = g.rubbing
	view.draw_rect(Rect2(0, 352, 960, 188), Color("#243a37"))
	view.draw_line(Vector2(0, 352), Vector2(960, 352), Color("#8fab95"), 1.4)
	view.label_text(Vector2(43, 390), "南市石尺", 27, PAPER, true)
	var title:String
	var instruction:String
	match rubbing.phase:
		"rub":
			title = "拓印"
			instruction = "A / D 移动拓包，或按住鼠标横擦纸面。"
		"lift":
			title = "揭纸"
			instruction = "纸上留下了刚才擦过的痕迹。" if rubbing.mask != 0 else "薄纸揭起来，正反面都还是白的。"
		_:
			title = "铺纸"
			instruction = "W / S 挪纸，或点石面换高度。"
	view.label_text(Vector2(179, 388), title, 18, GOLD)
	view.label_text(Vector2(44, 428), instruction, 18, PAPER)
	var feedback:String = rubbing.feedback
	if not feedback.is_empty():
		view.draw_multiline_string(view.SANS, Vector2(44, 463), feedback, HORIZONTAL_ALIGNMENT_LEFT, 610, 17, 2, PALE)
	if rubbing.phase == "lift":
		view.label_text(Vector2(44, 516), "Esc  起身", 15, PALE)
	_button(view, MAIN_BUTTON, "E", rubbing.primary(g), true)
	var secondary:String = rubbing.secondary()
	if not secondary.is_empty():
		_button(view, ALT_BUTTON, "R" if rubbing.phase == "lift" else "Esc", secondary, false)

static func _button(view, box:Rect2, key:String, caption:String, primary:bool) -> void:
	var fill := PAPER if primary else Color("#345249")
	var text_color := INK if primary else PAPER
	view.draw_rect(box, fill)
	view.draw_rect(box, GOLD if primary else Color("#779595"), false, 1)
	view.draw_line(box.position + Vector2(35, 6), Vector2(box.position.x + 35, box.end.y - 6), Color("#879486"), 1)
	view.center(Vector2(box.position.x + 18, box.get_center().y + 5.5), key, 15, text_color)
	view.center(Vector2(box.get_center().x + 16, box.get_center().y + 6.5), caption, 17, text_color)
