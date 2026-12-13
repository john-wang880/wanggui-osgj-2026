extends RefCounted

static var IMAGE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/town_chart.webp")
# Each view frames the landmark itself. A personal mark instead shows the recorded foot.
const VIEWS = {"west":Vector2(530,692),"home":Vector2(317,244),"bridge":Vector2(758,498),"east":Vector2(1250,263),
	"tea":Vector2(1156,221),"market":Vector2(255,304),"gauge":Vector2(1113,640),"alley":Vector2(850,486),
	"mill":Vector2(898,229),"marsh":Vector2(578,199),"hide":Vector2(1336,321),"shed":Vector2(805,511),
	"quay":Vector2(752,651),"loft":Vector2(415,463),"court":Vector2(785,533),"hinge":Vector2(777,512)}
const SHEET := Rect2(-36, 0, 810, 540)
const CONFIRM := Rect2(670, 312, 263, 36)
const DEPART := Rect2(670, 350, 263, 36)
const MARK_BUTTON := Rect2(670, 390, 263, 36)
const CLEAR_BUTTON := Rect2(670, 428, 263, 36)
const JOURNAL := Rect2(456, 12, 179, 49)
const CLOSE := Rect2(786, 484, 159, 46)

static func can_depart(g) -> bool:
	var choices: Array = g.Guide.choices(g)
	var id: String = choices[clampi(g.chart_index, 0, choices.size() - 1)]
	if id.is_empty() or g.came_from != "walk" or g.punt.aboard(g): return false
	var next := str(g.Guide.next_id(g, id))
	return not next.is_empty() and not g.scene_walk.at_pin(g, next)

static func depart(g) -> void:
	if not can_depart(g): return
	g.pin_selection()
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)

static func physical_node(g,id:String)->String:
	if id==g.Mark.ID:return g.Mark.chart_node(g.map_mark.room,g.map_mark.p)
	if id.is_empty():return g.Mark.chart_node(g.room,g.hero)
	return id

static func select_in_direction(g,delta:Vector2)->void:
	var options:Array=g.Guide.choices(g)
	var current:String=physical_node(g,options[g.chart_index])
	var start:Vector2=g.Guide.CHART[current]
	var best:=-1
	var score:=INF
	for i in options.size():
		var id:String=options[i]
		if id.is_empty() or id==g.Mark.ID or id==current:continue
		var offset:Vector2=g.Guide.CHART[id]-start
		var forward:=delta.dot(offset)
		if forward<3:continue
		var sideways:=absf(delta.cross(offset))
		if sideways>forward*1.4:continue
		var weight:=forward+sideways*2.6
		if weight<score:best=i;score=weight
	if best>=0:g.chart_index=best

static func name_of(g,id:String)->String:
	return "自由探索" if id=="" else ("我的记号" if id==g.Mark.ID else str(g.Guide.PLACES[id][0]))

static func hit(g,at:Vector2)->String:
	if not g.map_mark.is_empty():
		var marked:Vector2=g.Guide.CHART[physical_node(g,g.Mark.ID)]+Vector2(-8,-8)
		if at.distance_squared_to(marked)<6*6:return g.Mark.ID
	var nearest:=""
	var best:=INF
	for id in g.Guide.choices(g):
		if id=="" or id==g.Mark.ID:continue
		var p:Vector2=g.Guide.CHART[id]
		var w:=maxf(27,g.renderer.SERIF.get_string_size(name_of(g,id),HORIZONTAL_ALIGNMENT_LEFT,-1,17).x*.5+5)
		if not Rect2(p-Vector2(w,12),Vector2(2*w,43)).has_point(at):continue
		var d:=at.distance_squared_to(p+Vector2(0,4))
		if d<best:nearest=id;best=d
	return nearest

static func clear_selection(g) -> void:
	var options: Array = g.Guide.choices(g)
	if options[clampi(g.chart_index, 0, options.size() - 1)] == g.Mark.ID: g.Mark.erase(g)
	else: g.chart_index = options.find("")

static func click(g,at:Vector2)->void:
	if CLOSE.has_point(at):g.screen=g.came_from;g.focus=0;return
	if JOURNAL.has_point(at):g.journal_page=0;return
	if g.swatch.thread.made(g) and g.swatch.thread.RIBBON.has_point(at):
		g.swatch.thread.preview(g)
		return
	if CONFIRM.has_point(at):g.pin_selection();return
	if DEPART.has_point(at):depart(g);return
	if MARK_BUTTON.has_point(at):g.Mark.leave(g);return
	if CLEAR_BUTTON.has_point(at):
		clear_selection(g)
		return
	var target:=hit(g,at)
	if target!="":g.chart_index=g.Guide.choices(g).find(target)

# Trace just the leg chosen by the live guide. Recompute when the player's bank or a gate changes.
static func first_road(g,id:String)->Array:
	if id.is_empty():return []
	var here:String=g.Mark.chart_node(g.room,g.hero)
	var first:String=g.Guide.next_id(g,id)
	var spot:Dictionary=g.local_spots.get(first,{})
	if first==g.Mark.ID:spot={"p":g.map_mark.p}
	if spot.is_empty():return []
	var bank:String=g.Mark.chart_node(g.room,spot.p)
	var nodes:Array=[here]
	if g.room=="street" and here!=bank and "bridge" not in [here,bank]:nodes.append("bridge")
	if bank!=here:nodes.append(bank)
	var next:=""
	if g.Excursion.EXITS.has(first):
		var dest:Array=g.Excursion.EXITS[first]
		next=g.Mark.chart_node(dest[0],dest[1])
	elif g.room=="street" and first in ["home","tea"]:next=first
	elif first=="exit":next="west" if g.room=="home" else "east"
	else:
		# These crossings use an interaction instead of a map-edge trigger.
		match first:
			"wallgate", "quay_gate", "gate", "backdoor", "mill_exit": next = "alley"
			"reedgate": next = "hide"
			"gateback": next = "east"
			"alley_quay": next = "quay"
			"bolt": next = "tea"
			"net_pass": next = "market"
			"dye_pass": next = "west"
			"landing":
				if g.Guide.room_for(g, id) == "mill": next = "mill"
	if next!="" and next!=nodes.back():nodes.append(next)
	return nodes

static func crossing_caption(g,road:Array)->String:
	if road.size()<2:return ""
	match g.room:
		"market":
			if road[0] in ["market","gauge"] and road[1] in ["market","gauge"]:
				return "先过南市石桥，到"+("东岸。" if road[1]=="gauge" else "西岸。")
		"street":
			if road[1]=="bridge":return "先沿水街走上柳桥。"
			if road[0]=="bridge":return "沿柳桥下到"+("东岸。" if road[1]=="east" else "西岸。")
	return ""

static func opening_step(g,id:String,road:Array)->String:
	if id=="":return "收起路签，随处走走。"
	var crossing:=crossing_caption(g,road)
	if crossing!="":return crossing
	if id==g.Mark.ID and g.map_mark.room==g.room:return g.Mark.detail(g)
	var first:=str(g.Guide.next_id(g,id))
	if g.local_spots.has(first):
		if g.Guide.room_for(g,id)==g.room:return "在这里找 · "+str(g.local_spots[first].label)
		return "先走 · "+str(g.local_spots[first].label)
	return ""
