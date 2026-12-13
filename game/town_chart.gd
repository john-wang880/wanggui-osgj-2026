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
	var nodes:Array=[here]
	add_bank(nodes,g.Mark.chart_node(g.room,spot.p))
	if first=="landing" and g.Guide.room_for(g,id)!="mill":return nodes
	var next:=landing(g,g.room,first)
	if not next.is_empty():add_bank(nodes,g.Mark.chart_node(next[0],next[1]))
	return nodes

static func add_bank(nodes:Array,to:String)->void:
	var here:String=nodes.back()
	if here==to:return
	if (here=="west" and to=="east") or (here=="east" and to=="west"):nodes.append("bridge")
	nodes.append(to)

# The step after an ordinary door is its actual spawn. Hand-operated
# gates only need a side of the street to make the next routing decision.
static func landing(g,room:String,door:String)->Array:
	if g.Excursion.EXITS.has(door):return g.Excursion.EXITS[door]
	match door:
		"home","tea":return [door,Vector2(383,862)] if room=="street" else []
		"exit":return ["street",Vector2(317 if room=="home" else 1233,465)]
		"gateback":return ["street",Vector2(1444,477)] if g.world.gate_open else []
		"gate":return ["alley",Vector2(152,717)] if g.world.gate_open else []
		"wallgate","quay_gate","backdoor","mill_exit":return ["alley",Vector2.ZERO]
		"reedgate":return ["marsh",Vector2(1174,224)]
		"alley_quay":return ["quay",Vector2.ZERO]
		"bolt":return ["tea",Vector2(204,500)]
		"net_pass":return ["market",Vector2(211,458)]
		"dye_pass":return ["street",Vector2(71,495)]
		"landing":return ["mill",Vector2(101,579)] if room=="alley" else []
	return []

# The gold thread starts at the end of the live green segment. Stop at
# an unknown gate instead of inventing a crossing or revealing a new room.
static func onward(g,id:String,leg:Array,options:Array)->Array:
	if leg.is_empty() or id=="":return []
	var goal:String=g.Guide.room_for(g,id)
	if goal==g.room:return []
	var end:=physical_node(g,id)
	var first:String=g.Guide.next_id(g,id)
	var next:=landing(g,g.room,first)
	var nodes:Array=[leg.back()]
	var seen:={}
	while not next.is_empty():
		var room:String=next[0]
		var at:Vector2=next[1]
		if room==goal:
			add_bank(nodes,end)
			for node in nodes:
				if node not in options:return []
			return nodes if nodes.size()>1 else []
		var door:String=g.Guide.from_foot(g,id,room,at)
		if door=="" or seen.has(door+room):return []
		seen[door+room]=true
		var found:=false
		for spot in g.Map.objects(room,g.world):
			if spot.id==door:
				add_bank(nodes,g.Mark.chart_node(room,spot.p))
				found=true
				break
		if not found:return []
		next=landing(g,room,door)
		if next.is_empty():return []
		add_bank(nodes,g.Mark.chart_node(next[0],next[1]))
	return []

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
