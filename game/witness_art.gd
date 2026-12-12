extends RefCounted

const Chart := preload("res://town_chart_art.gd")
const DEEP := Color("#102927")
const PEARL := Color("#fff0d6")
const GOLD := Color("#f8d28e")
const DIM := Color("#b9cfc3")
const RED := Color("#9d462d")
const THREAD := Color("#ae432a")
const EDGES := Color("#b4b89969")

static func wash(v, page) -> void:
	v.draw_rect(Rect2(0,0,960,540), DEEP)
	v.draw_texture_rect(page.SHEET, page.MAP, false)
	Chart.mist(v, Rect2(204,417,756,78), Color(DEEP,0), DEEP)
	Chart.mist(v, Rect2(204,0,756,54), Color("#47331a6c"), Color("#47331a00"))
	v.draw_rect(Rect2(204,0,23,495), DEEP)
	Chart.mist(v, Rect2(227,0,79,495), DEEP, Color(DEEP,0), true)
	v.label_text(Vector2(27,43), "水街见闻图", 28, PEARL, true)
	v.label_text(Vector2(28,72), "谁在哪里听见、看见了什么？", 15, DIM)
	v.draw_texture_rect(v.g.piling.PAPER, page.CLOSE.grow(3), false, Color("#102f35f8"))
	v.center(page.CLOSE.get_center()+Vector2(0,5), "Esc  收起", 15, PEARL)

static func portrait(v, page, i: int, pos: Vector2, bright: bool) -> void:
	v.draw_circle(pos + Vector2(1,2), 22, Color("#26160874"), true,-1,true)
	page.PORTRAITS.paint(v, page.PEOPLE[i], Rect2(pos - Vector2(18,18),Vector2(36,36)), true)
	v.draw_arc(pos, 19, 0, TAU, 48, GOLD if bright else PEARL, 2,true)
	if bright: v.draw_arc(pos, 22, -.61, 4.2, 38, Color("#f0cb88d7"),1.4,true)

static func quote(v, g, page, i: int) -> void:
	var box: Rect2 = page.card(i)
	var p := box.position
	var selected: bool = page.selected == i
	var heard: bool = page.heard(g, i)
	var pin: int = page.places(g)[i]
	if selected:
		v.draw_texture_rect(g.piling.PAPER, box.grow(-1), false, Color("#426568ec"))
	v.draw_line(p+Vector2(11,0), p+Vector2(208,0), EDGES, 1)
	portrait(v, page, i, p + Vector2(32,28), selected)
	v.label_text(p + Vector2(64,34), page.NAMES[i], 20, GOLD if selected else PEARL, true)
	if heard:
		var status: String = page.LANDMARKS[pin] if pin >= 0 else "待落笔"
		v.center(p + Vector2(177,33), status, 14, GOLD if pin >= 0 else DIM)
		for j in 2:
			v.label_text(p + Vector2(13,69 + j*21), page.QUOTES[i][j], 15, PEARL if selected else DIM)
	elif page.can_visit(g, i):
		var key := "O" if page.next_visit(g) == i else str(i + 1)
		v.label_text(p+Vector2(14,75), key + "   " + page.PROMPTS[i], 15, GOLD)
	else:
		v.label_text(p+Vector2(14,75), "还没听到这句话", 15, DIM)

static func thread(v, start: Vector2, end: Vector2) -> void:
	var points := PackedVector2Array()
	var length := start.distance_to(end)
	var middle := start.lerp(end,.5) + Vector2(0, minf(length*.16, 72))
	for j in 25:
		var t := j/24.
		points.append(start.lerp(middle,t).lerp(middle.lerp(end,t),t))
	v.draw_polyline(points,Color("#ffe2a480"),3,true)
	v.draw_polyline(points,THREAD,1.4,true)
	v.draw_circle(start, 5, GOLD, true, -1, true)
	v.draw_circle(start, 3, RED, true, -1, true)

static func landmarks(v, g, page) -> void:
	var pins: Array = page.places(g)
	var held: bool = page.dragging >= 0
	var aiming: int = page.spot(page.finger) if held else page.target
	for i in 4:
		var at: Vector2 = page.MARKS[i]
		var hot := aiming == i
		var color := RED if hot else DEEP
		v.draw_circle(at, 9, color, true, -1, true)
		v.draw_arc(at, 10, 0, TAU, 32, PEARL, 2, true)
		if hot:
			v.draw_arc(at, 16, 0, TAU, 40, RED, 2, true)
			v.draw_arc(at, 18, 0, TAU, 40, PEARL, 1, true)
		v.draw_circle(at, 4 if hot else 2.5, GOLD, true, -1, true)
		var width: float = v.SERIF.get_string_size(page.LANDMARKS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 23
		var caption := Rect2(minf(at.x-width*.5, 948-width), at.y+20, width, 29)
		v.draw_texture_rect(g.piling.PAPER, caption.grow(1), false, Color("#a64d33") if hot else Color("#183837f8"))
		v.center(caption.get_center()+Vector2(0,6), page.LANDMARKS[i], 16, PEARL, true)
	for i in 3:
		if not page.heard(g, i) or pins[i] < 0 or i == page.dragging: continue
		var pos: Vector2 = page.pin_at(g,i)
		v.draw_line(pos, page.MARKS[pins[i]], Color("#693722"), 2, true)
		portrait(v, page, i, pos, page.selected == i)
	if held: portrait(v,page,page.dragging,page.finger-Vector2(0,32),true)

static func decision(v, g, page) -> void:
	v.draw_rect(Rect2(0,0,960,540), Color("#081c1d99"))
	v.draw_texture_rect(g.piling.PAPER, Rect2(186,142,594,291), false, Color("#112c31fc"))
	v.center(Vector2(483,196), "这几句话，能确定哪一件事？", 24, PEARL, true)
	v.draw_line(Vector2(235,217),Vector2(735,217),EDGES,1)
	var choices: Array = page.answers()
	for j in 2:
		var box: Rect2 = page.ANSWERS[j]
		var active: bool = page.reply == j
		if active:
			v.draw_texture_rect(g.piling.PAPER,box,false,Color("#375959"))
			v.wick_cursor(box.position + Vector2(28,26))
		v.label_text(box.position + Vector2(53,32), choices[j], 19, GOLD if active else DIM)
	v.center(Vector2(483,393), "↑ ↓ 选择　 E 落笔　 Esc 回图上", 14, DIM)

static func draw(v, g, page) -> void:
	wash(v,page)
	for i in 3: quote(v,g,page,i)
	var pin: int = page.places(g)[page.selected]
	if page.dragging >= 0 or pin >= 0:
		var start: Vector2 = page.card(page.selected).position + Vector2(220,26)
		var end: Vector2 = page.finger-Vector2(0,32) if page.dragging >= 0 else page.pin_at(g,page.selected)
		thread(v,start,end)
	landmarks(v,g,page)
	v.wick_cursor(page.CHECK.position+Vector2(20,23))
	v.label_text(page.CHECK.position+Vector2(42,28),"F   对照原话",19,GOLD,true)
	if g.notes.has("witness_west"): page.button(v,page.WEST,"G  去西渡看桩")
	if g.notes.has("witness_east"): page.button(v,page.EAST,"H  去东岸看水口")
	var tip: String = page.words
	if tip.is_empty():
		tip = "拖头像到图上　·　W / S 选人　 A / D 选地方　 E 落笔"
		if pin >= 0: tip += "　 X 取下"
		if page.dragging >= 0: tip = "移到地名旁再松手。已放好的头像可以拖回原话，也可以换个地方。"
	v.label_text(Vector2(317,511),tip,15,PEARL)
	if page.question != "": decision(v,g,page)
