extends RefCounted

const FACE := 100.0
const INSET := 16.0
const BASELINE := 57.0
const TEXT_SIZE := 19
const LEADING := 27.0
const CINNABAR := Color("#fb9976")
const FINE_LINE := Color("#c7af7c88")

const MAX_WIDTH := 400.

# Keep a clue together and prefer a spoken pause over a one-character last line.
# Never mutate the cached rows shared with the notebook.
static func spoken_rows(v, line: String, phrase: String, width := MAX_WIDTH, size := TEXT_SIZE) -> PackedStringArray:
	var rows: PackedStringArray = v.page_rows(line, width, size)
	if rows.size() < 2: return rows
	var first := line.find(phrase)
	if rows.size() == 2:
		var best := -1
		var score := INF
		for i in range(1, rows[0].length() + 1):
			if i > first and i < first + phrase.length(): continue
			if line[i] in "。？！，、…：」’”" or line[i - 1] in "「‘“": continue
			var cost := absf(i - line.length() * .54)
			if line[i - 1] in "，。！？…：": cost -= 5
			if cost >= score: continue
			if v.SANS.get_string_size(line.substr(i), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width: continue
			best = i
			score = cost
		if best > 0: return PackedStringArray([line.left(best), line.substr(best)])
	var end := 0
	for i in rows.size():
		var start := end
		end += rows[i].length()
		if first > start and first < end and first + phrase.length() > end:
			var out := rows.slice(0, i)
			out.append(line.substr(start, first - start))
			out.append_array(v.page_rows(line.substr(first), width, size))
			return out
	return rows

static func clue(g) -> String:
	if not g.landing.phrase(g).is_empty(): return g.landing.phrase(g)
	if g.window_knock.original(g): return g.window_knock.PHRASE
	return g.stub.phrase(g)

static func face_id(g, who: Dictionary) -> String:
	if g.speaker == "阿澄": return "acheng"
	if g.speaker == who.label or (who.id == "board_helper" and g.speaker == "茶伯"): return who.id
	return ""

static func anchor(g, who: Dictionary) -> Vector2:
	var foot: Vector2 = g.hero if g.speaker == "阿澄" else who.p
	return (foot - g.cam) * g.zoom_factor

static func phrase_boxes(v, card: Rect2, line: String, phrase: String) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not card.has_area() or phrase.is_empty() or not line.contains(phrase): return result
	var first := line.find(phrase)
	var finish := first + phrase.length()
	var start := 0
	var base := card.position + Vector2(FACE + INSET, BASELINE)
	for row in spoken_rows(v, line, phrase):
		var end := start + row.length()
		var a := maxi(start, first)
		var b := mini(end, finish)
		if a < b:
			var left: float = v.SANS.get_string_size(row.left(a - start), HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x
			var width: float = v.SANS.get_string_size(line.substr(a, b - a), HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x
			result.append(Rect2(base + Vector2(left, -20), Vector2(width, 26)))
		start = end
		base.y += LEADING
	return result

# Keys and mouse targets use the same layout. A clue is an invitation to do
# something in the room, so its label describes the action before the player taps.
static func inset(v, g) -> float:
	return FACE if v.Portraits.has_face(face_id(g, g.Conversation.partner(g))) else 0.

static func buttons(v, g, card: Rect2) -> Array[Dictionary]:
	var start := Vector2(card.position.x + INSET + inset(v, g) - 5, card.end.y - 39)
	var result: Array[Dictionary] = []
	var phrase := clue(g)
	var offer: String = g.present_label(g.source)
	if phrase != "":
		var words := "追问西渡"
		if phrase == g.landing.phrase(g): words = g.landing.TRIPS[g.landing.trip][1]
		elif phrase == g.stub.CORNER: words = "去桌角看看"
		elif phrase == g.window_knock.PHRASE: words = "去窗边听"
		result.append({"code":KEY_F, "key":"F", "label":words, "box":Rect2(start, Vector2(124, 34))})
	elif g.wayslip.Match.invitation(g):
		result.append({"code":KEY_P,"key":"P","label":"请娘画条路","box":Rect2(start,Vector2(124,34))})
	elif not offer.is_empty():
		result.append({"code":KEY_R, "key":"R", "label":offer, "box":Rect2(start, Vector2(124, 34))})
	if not result.is_empty(): start.x += 124
	result.append({"code":KEY_E, "key":"E", "label":"继续" if g.lines.size() > 1 else "听完", "box":Rect2(start, Vector2(78,34))})
	start.x += 78
	result.append({"code":KEY_ESCAPE, "key":"Esc", "label":"收起", "box":Rect2(start, Vector2(87,34))})
	return result

static func box(v, g) -> Rect2:
	var who: Dictionary = g.Conversation.partner(g)
	if who.is_empty() and g.speaker == "阿澄" and not g.landing.phrase(g).is_empty():
		who = {"p":g.hero}
	if who.is_empty() or g.lines.is_empty() or face_id(g, who).is_empty(): return Rect2()
	var at := anchor(g, who)
	var line: String = g.lines[0]
	var margin := inset(v, g)
	var rows := spoken_rows(v, line, clue(g))
	var width := 291.0
	for row in rows:
		width = maxf(width, v.SANS.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x)
	var w := width + margin + 2 * INSET
	var h := 89.0 + rows.size() * LEADING
	var here: Vector2 = (g.hero - g.cam) * g.zoom_factor
	var other: Vector2 = (who.p - g.cam) * g.zoom_factor
	var head: float = minf(here.y, other.y) - (112 if g.room in g.Map.OUTDOORS else 127) * g.zoom_factor
	var y := clampf(head - h if head - h >= 13 else maxf(here.y, other.y) + 18, 13, 526 - h)
	return Rect2(roundf(clampf(at.x - w * .55, 16, 944 - w)), roundf(y), w, h)

static func key_at(v, g, card: Rect2, at: Vector2) -> Key:
	if g.again.available(g) and g.again.area(card).has_point(at):return KEY_TAB
	for r in phrase_boxes(v, card, g.lines[0], clue(g)):
		if r.has_point(at): return KEY_F
	for action in buttons(v, g, card):
		if action.box.has_point(at): return action.code
	return KEY_E

static func portrait(v, id: String, pos: Vector2) -> void:
	var frame := Rect2(pos - Vector2(39,39), Vector2(78,78))
	v.Portraits.paint(v, id, frame, true)
	v.draw_arc(pos, 40, 0, TAU, 80, Color("#e5cf9c"), 1.4, true)
	v.draw_arc(pos, 44, .19, 2.72, 40, FINE_LINE, 1, true)
	v.draw_arc(pos, 44, PI + .19, PI + 2.72, 40, FINE_LINE, 1, true)
	for end in [-1, 1]:
		v.draw_circle(pos + Vector2(44 * end, 0), 1.8, v.GOLD, true, -1, true)

static func paint(v, g, card: Rect2) -> void:
	var who: Dictionary = g.Conversation.partner(g)
	var at := anchor(g, who)
	var margin := inset(v, g)
	var line: String = g.lines[0]
	var phrase := clue(g)
	var sheet: Texture2D = g.piling.PAPER
	v.draw_texture_rect(sheet, card.grow(5), false, Color("#07191680"))
	v.draw_texture_rect(sheet, card.grow(2), false, Color("#132f32fa"))
	var edge := card.end.y if card.end.y < at.y else card.position.y
	var tip := Vector2(clampf(at.x, card.position.x + 18, card.end.x - 18), edge)
	var arrow := Vector2(0, 9 if edge == card.end.y else -9)
	v.draw_colored_polygon(PackedVector2Array([tip - Vector2(9,0), tip + Vector2(9,0), tip + arrow]), v.GOLD)
	v.draw_circle(tip + arrow * 1.43, 1.5, v.GOLD, true, -1, true)
	if margin > 0:
		if g.again.available(g):g.again.draw(v,face_id(g,who),card)
		else:portrait(v, face_id(g, who), card.position + Vector2(57, card.size.y * .5))
	var name_at := card.position + Vector2(INSET + margin, 27)
	v.label_text(name_at, g.speaker, 19, v.GOLD, true)
	var rule := name_at + Vector2(v.SERIF.get_string_size(g.speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 15, -6)
	var end := card.end.x - (157 if g.testimony.speech(g) else 24)
	v.draw_circle(rule, 2, v.GOLD, true, -1, true)
	v.draw_line(rule + Vector2(6, 0), Vector2(end, rule.y), FINE_LINE, 1)
	var base := card.position + Vector2(INSET + margin, BASELINE)
	for row in spoken_rows(v, line, phrase):
		v.label_text(base, row, TEXT_SIZE, Color("#fff4de"))
		base.y += LEADING
	for r in phrase_boxes(v, card, line, phrase):
		v.draw_line(Vector2(r.position.x, r.end.y - 2), r.end - Vector2(1, 3), CINNABAR, 1.8, true)
		v.draw_circle(r.end - Vector2(1,3), 2.2, CINNABAR, true, -1, true)
	for action in buttons(v, g, card):
		var row: Rect2 = action.box
		var pos := row.position + Vector2(5,22)
		var color: Color = CINNABAR if action.code == KEY_F else (v.MINT if action.code == KEY_ESCAPE else v.GOLD)
		v.label_text(pos, action.key, 15, color, true)
		v.label_text(pos + Vector2(33 if action.code == KEY_ESCAPE else 19, 0), action.label, 15, color)
	if g.testimony.speech(g):
		var badge: Rect2 = g.testimony.badge(card)
		v.center(badge.get_center() + Vector2(0, 6), "B  摊开见闻图", 15, v.MINT)

# Ambient calls stay small enough to walk past, and follow the speaker.
# A voice in the room has no card edge. Let the room show through at
# either end and leave the speaker's eyes below the tip of the line.
static func callout(v, _g, r: Rect2, who_x: float) -> void:
	var tip := Vector2(clampf(who_x,r.position.x+16,r.end.x-16),r.end.y-2)
	var middle := r.get_center()
	v.Hud.Ink.wash(v,middle,Vector2(r.size.x*.73+15, r.size.y*.98),.98)
	var ink := Color("#efcf939e")
	for side in [-1.,1.]:
		var x := minf(tip.x-r.position.x if side<0. else r.end.x-tip.x,72.)
		var root := tip+Vector2(side*7.,0)
		v.draw_colored_polygon(PackedVector2Array([root-Vector2(0,.7),root+Vector2(0,.7),tip+Vector2(side*x,-2)]),ink)
	v.Hud.Ink.drop(v,tip,Color("#ffdb91"),4.2)
