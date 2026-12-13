extends RefCounted

const INK := Color("#092124")
const GOLD := Color("#ffdc91")
const PEARL := Color("#ffefd0")
const JADE := Color("#96e3d1")
const PAPYRUS := Color("#c1d2c7")

# Vertex colours feather the watercolour into the margins without a screen
# texture, extra passes over the whole scene, or a full-size overlay image.
static func mist(v, box: Rect2, start: Color, end: Color, horizontal := false) -> void:
	var corners := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y),
		box.end, Vector2(box.position.x, box.end.y)])
	var colours := [start, end, end, start] if horizontal else [start, start, end, end]
	v.draw_polygon(corners, PackedColorArray(colours))

static func water(v, chart) -> void:
	v.draw_rect(Rect2(0, 0, 960, 540), INK)
	v.draw_texture_rect(chart.IMAGE, chart.SHEET, false, Color("#74988e"))
	v.draw_rect(chart.SHEET, Color("#06273550"))
	mist(v, Rect2(0, 0, 774, 126), INK, Color(INK, 0))
	mist(v, Rect2(0, 390, 774, 102), Color(INK, 0), INK)
	v.draw_rect(Rect2(0, 492, 774, 48), INK)
	mist(v, Rect2(525, 0, 153, 540), Color(INK, 0), INK, true)
	v.draw_rect(Rect2(678, 0, 96, 540), INK)
	mist(v, Rect2(0, 0, 92, 540), Color(INK, .58), Color(INK, 0), true)
	v.journal_label(Vector2(33, 47), "柳桥堡", 30, PEARL, true)
	v.draw_line(Vector2(138, 25), Vector2(138, 48), Color(GOLD, .6), 1)
	v.journal_label(Vector2(152, 46), "水街图", 21, GOLD, true)
	v.journal_label(Vector2(479, 43), "A / D　翻看见闻", 16, GOLD if v.g.chart_thread.hover=="journal" else PAPYRUS)
	v.draw_line(Vector2(654, 43), Vector2(654, 462), Color(GOLD, .24), 1)
	for y in [38, 467]:
		v.draw_circle(Vector2(654, y), 2, GOLD, true, -1, true)

# One bend per road, in the same coordinates as the painted map. Trace
# the identical curve in either direction when the guide marks a crossing.
const BENDS := {
	"home/west": Vector2(178, 121), "west/bridge": Vector2(272, 191),
	"bridge/east": Vector2(396, 130), "west/shed": Vector2(121, 172),
	"west/market": Vector2(233, 254), "market/gauge": Vector2(324, 285),
	"market/marsh": Vector2(232, 356), "market/loft": Vector2(138, 300),
	"gauge/hide": Vector2(451, 371), "gauge/east": Vector2(425, 271),
	"marsh/hide": Vector2(362, 383), "east/tea": Vector2(511, 186),
	"east/quay": Vector2(467, 139), "tea/quay": Vector2(489, 84),
	"quay/hinge": Vector2(328, 57), "alley/mill": Vector2(643, 168),
	"east/alley": Vector2(590, 181), "shed/market": Vector2(150, 240),
	"market/court": Vector2(124, 397), "loft/court": Vector2(44, 390),
}

static func road(coords: Dictionary, start: String, end: String) -> PackedVector2Array:
	var a: Vector2 = coords[start]
	var b: Vector2 = coords[end]
	if (start == "hide" and end == "alley") or (start == "alley" and end == "hide"):
		var bend := Vector2(630, 385)
		var path_ := PackedVector2Array([coords.hide, coords.hide.lerp(bend, .5), bend,
			bend.lerp(coords.alley, .30), bend.lerp(coords.alley, .58), bend.lerp(coords.alley, .80), coords.alley])
		if start == "alley": path_.reverse()
		return path_
	var control: Vector2 = BENDS.get(start + "/" + end, BENDS.get(end + "/" + start, a.lerp(b, .5)))
	var points := PackedVector2Array()
	var count := maxi(8, ceili(a.distance_to(b) / 8))
	for i in range(count + 1):
		var t := float(i) / count
		points.append(a.lerp(control, t).lerp(control.lerp(b, t), t))
	return points

static func path(v, line: PackedVector2Array) -> void:
	var mid := floori(line.size() / 2.0)
	var forward := line[mid-1].direction_to(line[mid+1])
	var tip := line[mid]
	v.draw_polyline(line, Color("#0a352eb7"), 6, true)
	v.draw_polyline(line, JADE, 2.6, true)
	v.draw_colored_polygon(PackedVector2Array([tip + forward*7,
		tip - forward*5 + forward.orthogonal()*5, tip - forward*5 - forward.orthogonal()*5]), JADE)

static func compass(v) -> void:
	var at := Vector2(337, 234)
	var brass:=GOLD
	v.draw_texture_rect(preload("res://assets/river_compass.svg"),Rect2(at-Vector2(32,32),Vector2(64,64)),false)
	for sign_ in [-1, 1]:
		v.draw_colored_polygon(PackedVector2Array([at + Vector2(0, sign_*18),
			at + Vector2(-5, 0), at + Vector2(5, 0)]), brass if sign_ < 0 else Color("#d5724c"))
	v.draw_circle(at, 3, INK, true, -1, true)
	v.draw_circle(at, 1.7, PEARL, true, -1, true)
	v.center(at - Vector2(0, 34), "北", 14, PEARL, true)

# A circle with antialiasing submits several individual primitives. All
# beads on a trail share one feathered stamp, so they can batch together.
static var bead: GradientTexture2D
const SEALS:=preload("res://assets/bank_signs.svg")
const EMBLEMS:=["home","west","bridge","tea","market","gauge","marsh","hide","mill","alley","shed","quay","loft","court","hinge","east"]

static func seal(v,hub:String,at:Vector2,lit:bool)->void:
	var index:=EMBLEMS.find(hub)
	var size:=27. if lit else 24.
	var src:=Rect2(Vector2(index%4,floori(index/4.))*128.,Vector2(128,128))
	var box:=Rect2(at-Vector2.ONE*size*.5,Vector2.ONE*size)
	v.draw_texture_rect_region(SEALS,box,src,Color.WHITE if lit else Color("#ecebdc"))

static func stamp(stops: PackedFloat32Array, colors: PackedColorArray) -> GradientTexture2D:
	var ink := Gradient.new()
	ink.offsets = stops
	ink.colors = colors
	var tex := GradientTexture2D.new()
	tex.gradient = ink
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5,.5)
	tex.fill_to = Vector2(1,.5)
	return tex

static func roads(v, g, coords: Dictionary, options: Array, leg: Array, onward: Array) -> void:
	compass(v)
	if bead == null:
		bead = stamp([0.,.48,.80,1.],[Color.WHITE,Color.WHITE,Color(1,1,1,.49),Color(1,1,1,0)])
	var beads := PackedVector2Array()
	for link in g.Guide.LINKS:
		if link[0] not in options or link[1] not in options: continue
		if link[1] == "alley" and not g.world.gate_open: continue
		var line := road(coords, link[0], link[1])
		v.draw_polyline(line, Color("#0f282975"), 1.3, true)
		beads.append_array(line)
	for point in beads:
		v.draw_texture_rect(bead, Rect2(point-Vector2(2.15,2.15),Vector2(4.3,4.3)), false, Color("#e3d8af84"))
	var opened := Color("#9cd7c9")
	if g.board.locked(g.world): v.draw_line(coords.hinge, coords.market, opened, 1.6, true)
	if g.world.get("quay_unlatched", false): v.draw_line(coords.quay, coords.alley, opened, 1.6, true)
	if g.world.shortcut: v.draw_line(coords.tea, coords.alley, opened, 1.6, true)
	if g.world.get("towpath", false):
		v.draw_polyline(road(coords, "hide", "alley"), opened, 1.6, true)
	for i in range(1,onward.size()):
		var line:=road(coords,onward[i-1],onward[i])
		v.draw_polyline(line,Color(INK,.87),4.4,true)
		v.draw_polyline(line,Color(GOLD,.93),1.8,true)
		for j in range(1,line.size()-1,3):
			v.draw_texture_rect(bead, Rect2(line[j]-Vector2(2.7,2.7),Vector2(5.4,5.4)),false,PEARL)
	for i in range(1, leg.size()):
		if leg[i-1] in options and leg[i] in options:
			path(v, road(coords, leg[i-1], leg[i]))

static func flag(v, at: Vector2) -> void:
	v.draw_line(at + Vector2(0, -18), at, PEARL, 1.4, true)
	v.draw_colored_polygon(PackedVector2Array([at + Vector2(0,-18), at + Vector2(14,-14),
		at + Vector2(0,-9)]), GOLD)

static func foot(v, at: Vector2) -> void:
	v.draw_circle(at, 6.5, PEARL, true, -1, true)
	v.draw_circle(at, 5.0, Color("#c75337"), true, -1, true)
	v.draw_circle(at, 1.8, PEARL, true, -1, true)

static func selected(v, at: Vector2) -> void:
	v.draw_circle(at, 20, Color(GOLD, .13), true, -1, true)
	v.draw_circle(at, 13, INK, false, 4, true)
	v.draw_circle(at, 13, GOLD, false, 2, true)
	for d in [Vector2.LEFT, Vector2.RIGHT]:
		v.draw_line(at + d*14, at + d*21, GOLD, 1.6, true)

static func label(v, at: Vector2, name_: String, active: bool) -> void:
	var size := 17 if active else 15
	var width: float = v.SERIF.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := (at + Vector2(-width/2, 31 if active else 28)).round()
	v.draw_string_outline(v.SERIF, origin, name_, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color("#0c2728d9"))
	v.journal_label(origin, name_, size, GOLD if active else PEARL, true)

static func landmarks(v, g, options: Array, id: String) -> void:
	var coords: Dictionary = g.Guide.CHART
	var current: String = g.Mark.chart_node(g.room, g.hero)
	var focus: String = g.Chart.physical_node(g, id)
	for hub in coords:
		if hub not in options: continue
		var at: Vector2 = coords[hub]
		if hub == current:foot(v, at)
		else:seal(v,hub,at,hub==focus)
		if hub == focus: selected(v, at)
		if g.chart_thread.hover==hub:
			for side in [-1,1]:
				var start:float=0. if side>0 else PI
				v.draw_arc(at,16.,start-.64,start+.64,14,INK,4.,true)
				v.draw_arc(at,16.,start-.64,start+.64,14,JADE,2.,true)
			var w:float=v.SERIF.get_string_size(g.Guide.PLACES[hub][0],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x*.5
			v.draw_line(at+Vector2(-w,34),at+Vector2(w,34),JADE,1.,true)
		label(v, at, g.Guide.PLACES[hub][0], hub == focus)
	if not g.guide_target.is_empty() and g.chart_thread.target != g.guide_target:
		flag(v, coords[g.Chart.physical_node(g, g.guide_target)] + Vector2(9, -5))
	if not g.map_mark.is_empty():
		var mark: Vector2 = coords[g.Chart.physical_node(g, g.Mark.ID)] - Vector2(8, 8)
		v.draw_circle(mark, 6, INK, true, -1, true)
		for k in [-1, 1]:
			v.draw_line(mark - Vector2(3, k*3), mark + Vector2(3, k*3), JADE, 1.8, true)

static func legend(v, g) -> void:
	foot(v, Vector2(42, 468))
	selected(v, Vector2(163, 468))
	path(v, PackedVector2Array([Vector2(259, 468), Vector2(277, 468), Vector2(294, 468)]))
	v.draw_line(Vector2(403,468),Vector2(435,468),GOLD,2.,true)
	for x in [406,418,430]:
		v.draw_circle(Vector2(x,468),2.,PEARL,true,-1,true)
	flag(v, Vector2(550, 475))
	for item in [[58, "脚下"], [188, "选中"], [305, "先走这段"], [447, "沿途"], [574, "路签"]]:
		v.label_text(Vector2(item[0], 473), item[1], 14, PAPYRUS)
	v.draw_line(Vector2(34, 489), Vector2(928, 489), Color("#c7ba8e57"), 1)
	v.journal_label(Vector2(34, 518), g.chart_thread.tip(g), 15, GOLD if g.chart_thread.held else PAPYRUS)
	v.journal_label(Vector2(818, 518), "G / Esc  合上", 15, GOLD if g.chart_thread.hover=="close" else PAPYRUS)

static func preview(v, g, id: String) -> void:
	var hub: String = g.Chart.physical_node(g, id)
	var area: String = g.Guide.PLACES[hub][1]
	var spot: Vector2 = g.Chart.VIEWS[hub]
	if id == g.Mark.ID or id.is_empty():
		spot = g.map_mark.p if id == g.Mark.ID else g.hero
		spot.y -= 45
		if area == "tea": spot.x += 768
	var tex := preload("res://room_paintings.gd").fetch(hub)
	var sample := Vector2(636, 318)
	var origin := (spot - sample*.5).clamp(Vector2.ZERO, tex.get_size() - sample)
	if area in ["tea", "home"]:
		origin.x = maxf(origin.x, 768) if area == "tea" else minf(origin.x, 768 - sample.x)
	v.draw_texture_rect_region(tex, Rect2(656, 64, 304, 152), Rect2(origin, sample))
	mist(v, Rect2(656, 64, 35, 152), INK, Color(INK, 0), true)
	mist(v, Rect2(915, 64, 45, 152), Color(INK, 0), INK, true)
	mist(v, Rect2(656, 64, 304, 26), INK, Color(INK, 0))
	mist(v, Rect2(656, 165, 304, 51), Color(INK, 0), INK)
	v.journal_label(Vector2(682, 52), g.Chart.name_of(g, id), 27, GOLD, true)
	if id == g.guide_target and not id.is_empty(): flag(v, Vector2(905, 50))

static func command(v, area: Rect2, key: String, text: String, active := false) -> void:
	var origin:=area.position+Vector2(12,24)
	var action=v.g.chart_thread
	var hot:bool=action.hover==key
	var chosen:bool=hot or (active and action.hover not in action.ACTIONS)
	var tint:=Color("#ff9775") if key=="X" and v.g.Guide.choices(v.g)[v.g.chart_index]==v.g.Mark.ID else GOLD
	if hot:
		mist(v,area,Color(tint,.02),Color(tint,.11),true)
		v.draw_line(area.end-Vector2(0,9),area.end-Vector2(0,26),tint,1.3,true)
	if chosen:v.wick_cursor(origin+Vector2(9,-6))
	var at:=origin+Vector2(40,-6)
	v.draw_circle(at,11.,Color(tint,.17 if chosen else .04),true,-1,true)
	v.draw_arc(at,11.4,0,TAU,28,Color(tint,1. if chosen else .56),1.,true)
	v.center(at+Vector2(0,5),key,15,tint)
	v.journal_label(origin+Vector2(66,0),text,17,tint if chosen else PEARL,true)

static func draw(v, g) -> void:
	var chart = g.Chart
	var options: Array = g.Guide.choices(g)
	var id: String = options[clampi(g.chart_index, 0, options.size() - 1)]
	var leg: Array = [] if g.chart_thread.held and g.chart_thread.target.is_empty() else chart.first_road(g, id)
	water(v, chart)
	roads(v, g, g.Guide.CHART, options, leg,chart.onward(g,id,leg,options))
	if not g.chart_thread.held:landmarks(v, g, options, id)
	legend(v,g)
	if g.swatch.thread.made(g):g.swatch.thread.ribbon(v,g)
	preview(v, g, id)
	var desc := "收起路签，随处走走。"
	if id == g.Mark.ID: desc = g.Mark.detail(g)
	elif not id.is_empty(): desc = g.Guide.PLACES[id][3]
	var step: String = chart.opening_step(g, id, leg)
	var end: float = v.wrapped_text(Vector2(681, 220), desc, 253, 16, PEARL, 22)
	if step != desc and not step.is_empty():
		v.wrapped_text(Vector2(681, maxf(279, end + 4)), step, 259, 15, JADE, 19)
	v.draw_line(Vector2(683, 309), Vector2(928, 309), Color(GOLD, .34), 1)
	var confirm := "自由行走" if id.is_empty() else "设为路签"
	if id == g.Mark.ID: confirm = "前往落脚处" if g.map_mark.get("from_map", false) else "回到记号"
	command(v, chart.CONFIRM, "E", confirm, true)
	if chart.can_depart(g): command(v, chart.DEPART, "O", "沿路签出发")
	elif id == g.Mark.ID and g.scene_walk.at_pin(g, id):
		v.journal_label(Vector2(748, 374), "记号就在脚下", 15, Color("#a0b3aa"))
	command(v, chart.MARK_BUTTON, "F", "在脚下留记号")
	if id == g.Mark.ID: command(v, chart.CLEAR_BUTTON, "X", "擦去我的记号")
	elif not id.is_empty(): command(v, chart.CLEAR_BUTTON, "X", "自由探索")
