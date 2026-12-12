extends RefCounted

# The glass enlarges the actual printed halves, including the offset and
# rotation of the loose stub. No separate "correct" image or answer hint.
const CENTER := Vector2(119, 225)
const STAMP := Vector2(460, 230)
const RADIUS := 83.0
const ZOOM := 1.70
const ASK := Rect2(334, 370, 292, 53)
const TRY := Rect2(767, 415, 160, 42)
const WASH := preload("res://assets/bowl_wash.tres")

var circle := PackedVector2Array()

func _init() -> void:
	for i in 72:
		circle.append(CENTER + Vector2.from_angle(TAU * i / 72) * RADIUS)

func inside(p: Vector2) -> bool:
	return p.distance_squared_to(CENTER) <= RADIUS * RADIUS

func layer(v, tex: Texture2D, box: Rect2, turned := false) -> void:
	var area := Rect2(CENTER + (box.position - STAMP) * ZOOM, box.size * ZOOM)
	var vertices := circle
	if not area.encloses(Rect2(CENTER - Vector2.ONE * RADIUS, Vector2.ONE * 2 * RADIUS)):
		var pieces := Geometry2D.intersect_polygons(circle, PackedVector2Array([
			area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)
		]))
		if pieces.is_empty(): return
		vertices = pieces[0]
	var uv := PackedVector2Array()
	for p in vertices:
		var coord: Vector2 = (p - area.position) / area.size
		uv.append(Vector2.ONE - coord if turned else coord)
	v.draw_colored_polygon(vertices, Color.WHITE, uv, tex)

func draw(v, ticket, solved: bool) -> void:
	v.draw_circle(CENTER + Vector2(3, 7), RADIUS + 8, Color("#3d230b81"), true, -1, true)
	v.draw_circle(CENTER, RADIUS + 8, Color("#493327"), true, -1, true)
	layer(v, ticket.DESK, Rect2(0,0,960,540))
	layer(v, ticket.HOME, ticket.SPREAD)
	if solved:
		layer(v, ticket.OTHERS[1], ticket.SPREAD)
	elif ticket.selected >= 0:
		var turned: bool = ticket.upside[ticket.selected]
		var pivot: Vector2 = ticket.SPREAD.size - ticket.ANCHOR if turned else ticket.ANCHOR
		layer(v, ticket.OTHERS[ticket.selected], Rect2(ticket.pos - pivot, ticket.SPREAD.size), turned)
	v.draw_arc(CENTER, RADIUS + 2, 0, TAU, 80, Color("#a16b37"), 5, true)
	v.draw_arc(CENTER, RADIUS + 6, 0, TAU, 80, Color("#d4ae71"), 1.6, true)
	v.draw_arc(CENTER, RADIUS + 2, 3.45, 5.46, 48, Color("#ffe4a3"), 2, true)
	v.draw_arc(CENTER, RADIUS - 3, .81, 2.83, 40, Color("#603d2d63"), 5, true)
	v.draw_arc(CENTER, RADIUS - 6, 3.48, 4.33, 24, Color("#fffbe667"), 5, true)
	v.draw_arc(CENTER, RADIUS - 6, 4.45, 4.58, 8, Color("#fffbe67a"), 5, true)

func label(v, g, box: Rect2, words: String, emphasis := false) -> void:
	v.draw_texture_rect(g.piling.PAPER, box.grow(1), false, Color("#122f34fa"))
	if emphasis: v.wick_cursor(box.position + Vector2(23, box.size.y * .5))
	v.center(box.get_center() + Vector2(8 if emphasis else 0, 6), words, 17, v.GOLD if emphasis else v.CREAM, true)

func numbers(v, ticket) -> void:
	for i in 3:
		var at: Vector2 = ticket.TRAY[i] + Vector2(0, 58)
		var chosen: bool = i == ticket.selected
		v.draw_circle(at, 11, Color("#873d2a") if chosen else Color("#372714d9"), true, -1, true)
		if chosen: v.draw_arc(at, 13, 0, TAU, 32, v.GOLD, 1, true)
		v.center(at + Vector2(0, 5), str(i + 1), 14, v.CREAM, true)

func footer(v, g, ticket, help: String, counter: bool) -> void:
	v.draw_texture_rect(WASH, Rect2(0, 431, 960, 109), false)
	v.label_text(Vector2(29,498), help, 18, v.CREAM, true)
	var hint := ""
	if counter:
		numbers(v, ticket)
		hint = "拖存根到纸边　·　1 / 2 / 3 取一张　·　方向键挪动　 R 调头　 E 对合"
		if ticket.selected >= 0:
			var near: bool = ticket.pos.distance_to(ticket.SEAT) <= ticket.FIT
			hint = "在放大的印上拖动，细调纸边　·　方向键挪动　 R 调头　 E 对合"
			label(v, g, ticket.ROTATE, "R  转半圈")
			label(v, g, TRY, "E  对合", near)
	elif g.ticket_light.source_at(g).is_empty():
		hint = "纸里透着细丝。到家里后窗，或带一盏点着的旧灯，再把它举起来。"
	if ticket.can_ask(g):
		label(v, g, ASK, "F  问沈娘，爹的船回来了吗？", true)
	if not hint.is_empty(): v.label_text(Vector2(30,525), hint, 14, v.MINT)
