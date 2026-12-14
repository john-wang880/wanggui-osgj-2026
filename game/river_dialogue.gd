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
	var layout:=Vector2(width,size)
	if v.spoken_line==line and v.spoken_clue==phrase and v.spoken_format==layout:
		return v.spoken_layout
	var rows: PackedStringArray = v.page_rows(line, width, size)
	if rows.size() < 2: return rows
	var balanced:=balance(v,line,phrase,width,size,rows)
	v.spoken_line=line
	v.spoken_clue=phrase
	v.spoken_format=layout
	v.spoken_layout=balanced
	return balanced

static func balance(v,line:String,phrase:String,width:float,size:int,rows:PackedStringArray)->PackedStringArray:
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
	if g.lamp_fiber.invited(g):return g.lamp_fiber.THREAD
	if g.paper_current.invited(g):return g.paper_current.BANK
	if g.repair_drawer.invited(g):return g.repair_drawer.CABINET
	if not g.landing.phrase(g).is_empty(): return g.landing.phrase(g)
	var quay:String=g.lamp_bench.next_place(g)
	if quay!="":return quay
	if g.Map.Sill.next_stop(g):return g.Map.Sill.SEEK
	if g.fish_jamb.invited(g):return g.fish_jamb.PHRASE
	var door:String=g.door_wedge.phrase(g)
	if door!="":return door
	if g.window_knock.original(g): return g.window_knock.PHRASE
	return g.stub.phrase(g)

static func face_id(g, who: Dictionary) -> String:
	if g.speaker == "阿澄": return "acheng"
	if who.get("id","")==g.Map.Sill.ID and g.speaker=="阿芸":return "mother"
	if g.speaker == who.label or (who.id == "board_helper" and g.speaker == "茶伯"): return who.id
	return ""

static func anchor(g, who: Dictionary) -> Vector2:
	var foot: Vector2 = g.hero if g.speaker == "阿澄" else who.p
	return (foot - g.camera_target(g.hero)) * g.zoom_factor

static func baseline(lines: int) -> float:
	return BASELINE + (10. if lines == 1 else 0.)

static func phrase_boxes(v, card: Rect2, line: String, phrase: String, layout_phrase:="") -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not card.has_area() or phrase.is_empty() or not line.contains(phrase): return result
	var first := line.find(phrase)
	var finish := first + phrase.length()
	var start := 0
	var rows := spoken_rows(v,line,phrase if layout_phrase.is_empty() else layout_phrase)
	var base := card.position + Vector2(FACE + INSET, baseline(rows.size()))
	for row in rows:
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
	# Keep E / Esc in the same slots even if the second sentence adds a
	# detour. A second tap at the edge of "continue" must never accept it.
	var compare:bool=g.journal_leaf.link.spoken(g)
	var door:bool=phrase in g.door_wedge.REQUESTS and g.wayslip.Match.invitation(g)
	if compare:
		result.append({"code":KEY_F,"key":"F","label":g.landing.TRIPS[g.landing.trip][1],"box":Rect2(start,Vector2(102,34))})
		result.append({"code":KEY_R,"key":"R","label":"对照","box":Rect2(start+Vector2(102,0),Vector2(74,34))})
	elif door:
		result.append({"code":KEY_P,"key":"P","label":"请娘画路","box":Rect2(start,Vector2(112,34))})
	elif phrase != "":
		var words := "追问西渡"
		if phrase == g.landing.phrase(g): words = g.landing.TRIPS[g.landing.trip][1]
		elif phrase == g.lamp_fiber.THREAD: words = "摸摸断绳"
		elif phrase == g.stub.CORNER: words = "去桌角看看"
		elif phrase == g.stub.BOWL: words = "回家问娘"
		elif phrase == g.paper_current.BANK: words = "一起放船"
		elif phrase == g.repair_drawer.CABINET: words = "去翻抽屉"
		elif phrase == g.lamp_bench.BRIDGE: words = "去贴栏听"
		elif phrase == g.lamp_bench.PLACE: words = "去借火点灯"
		elif phrase == g.Map.Sill.SEEK: words = "提灯找沈娘"
		elif phrase == g.fish_jamb.PHRASE: words = "去看门框"
		elif phrase in g.door_wedge.REQUESTS: words = "去给爹留门"
		elif phrase == g.window_knock.PHRASE: words = "去窗边听"
		result.append({"code":KEY_F, "key":"F", "label":words, "box":Rect2(start, Vector2(124, 34))})
	elif g.skiff.can_fetch_shen(g):
		result.append({"code":KEY_O,"key":"O","label":"划船找沈娘","box":Rect2(start,Vector2(124,34))})
	elif g.wayslip.Match.invitation(g):
		result.append({"code":KEY_P,"key":"P","label":"请娘画条路","box":Rect2(start,Vector2(124,34))})
	elif not offer.is_empty():
		result.append({"code":KEY_R, "key":"R", "label":offer, "box":Rect2(start, Vector2(124, 34))})
	result.append({"code":KEY_E,"key":"E","label":"继续" if g.lines.size()>1 else "听完","box":Rect2(start+Vector2(176,0),Vector2(78,34))})
	if door:
		result.append({"code":KEY_F,"key":"F","label":"留门","box":Rect2(start+Vector2(254,0),Vector2(72,34))})
	result.append({"code":KEY_ESCAPE,"key":"Esc","label":"收起","box":Rect2(start+Vector2(326,0),Vector2(80,34))})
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
	# Reserve the full line measure so the speaker stays still across
	# a long question and a much shorter reply.
	var w := MAX_WIDTH + margin + 2 * INSET
	var h := 89.0 + maxi(2,rows.size()) * LEADING
	var camera:Vector2 = g.camera_target(g.hero)
	var here: Vector2 = (g.hero - camera) * g.zoom_factor
	var other: Vector2 = (who.p - camera) * g.zoom_factor
	var head: float = minf(here.y, other.y) - (112 if g.room in g.Map.OUTDOORS else 127) * g.zoom_factor
	var y := clampf(head - h if head - h >= 13 else maxf(here.y, other.y) + 18, 13, 526 - h)
	return Rect2(roundf(clampf(at.x - w * .55, 16, 944 - w)), roundf(y), w, h)

static func key_at(v, g, card: Rect2, at: Vector2, fallback: Key = KEY_E) -> Key:
	if g.testimony.speech(g) and g.testimony.badge(card).has_point(at): return KEY_B
	if g.again.available(g) and g.again.area(card).has_point(at):return KEY_TAB
	for r in phrase_boxes(v, card, g.lines[0], clue(g)):
		if r.has_point(at): return KEY_F
	if g.journal_leaf.link.spoken(g):
		for r in phrase_boxes(v,card,g.lines[0],g.journal_leaf.link.POST,clue(g)):
			if r.has_point(at):return KEY_R
	for action in buttons(v, g, card):
		if action.box.has_point(at): return action.code
	return fallback

static func portrait(v, id: String, pos: Vector2) -> void:
	var frame := Rect2(pos - Vector2(39,39), Vector2(78,78))
	v.Portraits.paint(v, id, frame, true)
	v.draw_arc(pos, 40, 0, TAU, 80, Color("#e5cf9c"), 1.4, true)
	v.draw_arc(pos, 44, .19, 2.72, 40, FINE_LINE, 1, true)
	v.draw_arc(pos, 44, PI + .19, PI + 2.72, 40, FINE_LINE, 1, true)
	for end in [-1, 1]:
		v.draw_circle(pos + Vector2(44 * end, 0), 1.8, v.GOLD, true, -1, true)

# The same pool of ink is stretched behind one or several lines. The
# broken reflection points at the speaker on either side of the card.
static var pool:GradientTexture2D

static func water(v,card:Rect2,at:Vector2)->void:
	if not pool:
		var ramp:=Gradient.new()
		ramp.offsets=PackedFloat32Array([0.,.47,.71,.79,.91,1.])
		ramp.colors=PackedColorArray([Color("#122f32ff"),Color("#0e292cff"),Color("#092123fc"),Color("#081f23ee"),Color("#07191c72"),Color("#07191c00")])
		pool=GradientTexture2D.new()
		pool.gradient=ramp
		pool.width=384
		pool.height=192
		pool.fill=GradientTexture2D.FILL_SQUARE
		pool.fill_from=Vector2(.5,.5)
		pool.fill_to=Vector2(1.,.5)
	var span:=Vector2(card.size.x*.5+78.,card.size.y*.5+29.)
	v.draw_texture_rect(pool,Rect2(card.get_center()-span,span*2.),false)
	var above:=card.end.y<at.y
	var tip:=Vector2(clampf(at.x,card.position.x+24,card.end.x-24),card.end.y if above else card.position.y)
	var sign_:=1. if above else -1.
	v.Hud.Ink.Light.wash(v,tip,Vector2(42,16),0,Color("#ffc56946"))
	for side in [-1,1]:
		var extent:=minf(110.,card.end.x-tip.x if side==1 else tip.x-card.position.x)
		var root:=tip+Vector2(11.*side,0)
		v.draw_colored_polygon(PackedVector2Array([root-Vector2(0,.85),root+Vector2(0,.85),tip+Vector2(extent*side,0)]),FINE_LINE)
		v.draw_line(tip+Vector2(8*side,0),tip+Vector2(0,4*sign_),v.GOLD,1.55,true)
	v.Hud.Ink.drop(v,tip+Vector2(0,10*sign_),v.GOLD,3.8)
	v.Hud.Ink.drop(v,tip-Vector2(0,2*sign_),Color("#fff4cb"),4.)

static func choice(v,g,action:Dictionary)->void:
	var row:Rect2=action.box
	var code:Key=action.code
	var hot:bool=g.voice_focus.hot(code)
	var color:Color=CINNABAR if code==KEY_F else (v.MINT if code==KEY_ESCAPE else v.GOLD)
	if hot:
		v.Hud.Ink.Light.wash(v,row.get_center(),Vector2(row.size.x*.76,24),0,Color(color,.22))
	var pos:=row.position+Vector2(14,17)
	if code==KEY_ESCAPE:
		v.label_text(row.position+Vector2(5,22),"Esc",15,color,true)
	else:
		v.draw_circle(pos,10.3,color if hot else Color("#102626"),true,-1,true)
		v.draw_arc(pos,10.3,.08,TAU-.08,30,color,1.3,true)
		v.center(pos+Vector2(0,5),action.key,14,Color("#0e2224") if hot else color,true)
	var left:=38 if code==KEY_ESCAPE else 31
	var size:=16
	while size>12 and v.SERIF.get_string_size(action.label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>row.size.x-left:size-=1
	v.label_text(row.position+Vector2(left,23),action.label,size,Color("#fff8dd") if hot else color,true)
	if hot:v.Hud.underline(v,row.position+Vector2(7,30),row.size.x-14)

# The two things Shen is looking at are already painted on the quay.
# Use the same props and camera as walking, even when the tray is in the net.
static func quay_prop(g,card:Rect2,code:Key)->Rect2:
	if g.landing.trip not in ["eddy","caught"] or g.landing.phrase(g).is_empty():return Rect2()
	var prop:Rect2
	if code==KEY_R:
		if not g.local_spots.has("witness_post") or not g.journal_leaf.link.spoken(g):return Rect2()
		prop=g.testimony.PROP
	else:
		prop=g.landing.float_box(g)
	var box:=Rect2((prop.position-g.cam)*g.zoom_factor,prop.size*g.zoom_factor)
	if card.grow(6).intersects(box) or not Rect2(0,0,960,540).has_point(box.get_center()):return Rect2()
	return box

static func glint_at(field:Rect2)->Vector2:
	return Vector2(field.get_center().x,field.position.y-6)

static func quay_key(g,card:Rect2,at:Vector2)->Key:
	if g.room!="street" or g.source!="boatwoman" or card.has_point(at):return KEY_NONE
	for code:Key in [KEY_R,KEY_F]:
		var field:=quay_prop(g,card,code)
		if field.has_area() and (field.grow(6).has_point(at) or glint_at(field).distance_squared_to(at)<=100.):return code
	return KEY_NONE

static func glint(v,g,card:Rect2,code:Key)->void:
	var field:=quay_prop(g,card,code)
	if not field.has_area():return
	var hot:bool=g.voice_focus.hot(code)
	var tide:=CINNABAR if code==KEY_F else Color("#ffdf8d")
	var mid:=field.get_center()
	var top:=glint_at(field)
	v.Hud.Ink.drop(v,top,Color("#13302d"),7.5)
	v.Hud.Ink.drop(v,top,tide,5.)
	if not hot:return
	v.Hud.Ink.Light.wash(v,mid,field.size*.86+Vector2(12,10),0,Color(tide,.34))
	for side:float in [-1.,1.]:
		var a:=mid+Vector2(side*(field.size.x*.5+4),0)
		var points:=PackedVector2Array()
		for i in range(-6,7):
			var t:=float(i)/6.
			points.append(a+Vector2(-side*8.*t*t,t*14.))
		v.draw_polyline(points,Color("#0a2322bf"),3.7,true)
		v.draw_polyline(points,tide,1.6,true)
		v.Hud.Ink.drop(v,a,tide,4.)
		v.Hud.Ink.drop(v,points[0],tide,2.6)

static func paint(v, g, card: Rect2) -> void:
	if g.room=="street" and g.source=="boatwoman":
		glint(v,g,card,KEY_F)
		glint(v,g,card,KEY_R)
	var who: Dictionary = g.Conversation.partner(g)
	var at := anchor(g, who)
	var margin := inset(v, g)
	var line: String = g.lines[0]
	var phrase := clue(g)
	if g.speaker=="阿澄":at.x+=g.scene_view.stance.goal*g.zoom_factor
	water(v,card,at)
	if margin > 0:
		if g.voice_focus.hot(KEY_TAB):
			v.Hud.Ink.Light.wash(v,g.again.area(card).get_center(),Vector2(73,71),0.,Color("#f7ca6144"))
		if g.again.available(g):g.again.draw(v,face_id(g,who),card)
		else:portrait(v, face_id(g, who), card.position + Vector2(57, card.size.y * .5 - 12))
	var name_at := card.position + Vector2(INSET + margin, 27)
	v.label_text(name_at, g.speaker, 19, v.GOLD, true)
	var rule := name_at + Vector2(v.SERIF.get_string_size(g.speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 15, -6)
	var end := card.end.x - (157 if g.testimony.speech(g) else 24)
	v.Hud.Ink.drop(v,rule,v.GOLD,4.)
	if end>rule.x+9:v.Hud.underline(v,rule+Vector2(7,0),end-rule.x-7.)
	var rows := spoken_rows(v, line, phrase)
	var base := card.position + Vector2(INSET + margin, baseline(rows.size()))
	for row in rows:
		v.label_text(base, row, TEXT_SIZE, Color("#fff4de"))
		base.y += LEADING
	for r in phrase_boxes(v, card, line, phrase):
		v.draw_line(Vector2(r.position.x, r.end.y - 2), r.end - Vector2(1, 3), CINNABAR, 1.8, true)
		v.draw_circle(r.end - Vector2(1,3), 2.2, CINNABAR, true, -1, true)
	if g.journal_leaf.link.spoken(g):
		for r in phrase_boxes(v,card,line,g.journal_leaf.link.POST,phrase):
			v.Hud.underline(v,Vector2(r.position.x,r.end.y-2),r.size.x)
	for action in buttons(v,g,card):choice(v,g,action)
	if g.testimony.speech(g):
		var badge: Rect2 = g.testimony.badge(card)
		if g.voice_focus.hot(KEY_B):v.Hud.underline(v,badge.position+Vector2(17,25),101)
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
