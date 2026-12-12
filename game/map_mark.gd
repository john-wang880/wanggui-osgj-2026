extends RefCounted

const ID := "my_mark"
const ARRIVAL := 14.0

static func restore(g,saved:Variant)->Dictionary:
	if not saved is Dictionary:return {}
	var room=saved.get("room")
	var foot=saved.get("p")
	if not room is String or not g.Map.SIZE.has(room) or not foot is Vector2:return {}
	if not foot.is_finite() or not Rect2(Vector2.ZERO,g.Map.SIZE[room]).has_point(foot):return {}
	var mark:={"room":room,"p":foot,"near":str(saved.get("near","")).left(20)}
	if saved.get("from_map",false)==true:
		mark["from_map"]=true
		var id=saved.get("landmark")
		if id is String and (g.minimap.LOCAL_NAMES[room].has(id) or g.minimap.LEGENDS[room].has(id)):
			mark["landmark"]=id
	return mark

static func landmark_name(g,id:String,expanded:bool=true)->String:
	var names:Dictionary=g.minimap.LOCAL_NAMES[g.room] if expanded else {}
	var legends:Dictionary=g.minimap.LEGENDS[g.room]
	if not names.has(id) and not legends.has(id):return ""
	match id:
		"quay_gate":
			if not g.world.get("quay_unlatched",false):return ""
		"dye_pass","net_pass":
			if not g.world.get("cat_home",false):return ""
		"bolt","backdoor":
			if not g.world.get("shortcut",false):return ""
		"gate":
			if not g.world.get("gate_open",false):return ""
		"reedgate":
			if not g.world.get("towpath",false):return ""
	if names.has(id):return names[id]
	return legends[id][0]

static func at_point(g,foot:Vector2,chart_names:bool=false)->Dictionary:
	var near:=""
	var best:=120.0*120.0
	for b in g.hotspots:
		if b.person or b.id=="measure_cart":continue
		var distance:float=foot.distance_squared_to(b.p)
		if distance>=best:continue
		var label:String=landmark_name(g,b.id) if chart_names else b.label
		if not label.is_empty():best=distance;near=label
	return {"room":g.room,"p":foot,"near":near}

# Two actions can share a doorstep. Only a named pin carries intent.
static func focus_on_arrival(g)->void:
	var id:String=g.map_mark.get("landmark","")
	if id.is_empty() or g.map_mark.room!=g.room or not g.local_spots.has(id):return
	if g.hero.distance_squared_to(g.local_spots[id].p)<g.REACH_SQUARED and not landmark_name(g,id).is_empty():
		g.chosen_spot=id

static func pin_point(g,foot:Vector2,landmark:="")->void:
	g.map_mark=at_point(g,foot,true)
	g.map_mark["from_map"]=true
	if g.local_spots.has(landmark):
		var place:=landmark_name(g,landmark)
		if not place.is_empty():
			g.map_mark["landmark"]=landmark
			g.map_mark["near"]=place
	g.guide_target=ID;g.guide_note=""
	g.chart_index=g.Guide.choices(g).find(ID)
	g.persist()

static func leave(g)->void:
	g.map_mark=at_point(g,g.hero)
	if g.guide_target==ID:g.guide_target="";g.guide_note=""
	g.chart_index=g.Guide.choices(g).find(ID)
	g.persist()

static func erase(g)->void:
	g.map_mark={}
	if g.guide_target==ID:g.guide_target="";g.guide_note=""
	g.chart_index=g.Guide.choices(g).size()-1
	g.persist()

static func detail(g)->String:
	var near:String=g.map_mark.near
	var place:String=g.Map.NAMES[g.map_mark.room]
	if g.map_mark.get("from_map",false):
		return "图上的落脚处在"+place+"。" + ("附近是「"+near+"」。" if not near.is_empty() else "青线会引到你圈下的位置。")
	return "你在"+place+"留下的记号。"+("落笔时就在「"+near+"」附近。" if not near.is_empty() else "回到这儿，还能站回原来的位置。")

static func chart_node(room:String,foot:Vector2)->String:
	match room:
		"street":return "west" if foot.x<545 else ("east" if foot.x>939 else "bridge")
		"market":return "market" if foot.x<768 else "gauge"
		"marsh":return "marsh" if foot.x<768 else "hide"
		_:return room

# Closed crossings with two public entrances must be approached on the marked
# side. The tuple contains the approach room, its entry hotspot, and the exit
# on this side of the crossing.
static func divided_entrance(g,room:String,foot:Vector2)->Array:
	if room=="hinge" and not g.board.locked(g.world):
		return ["market","market_board","hinge_east"] if foot.x>=g.board.EAST else ["quay","quay_board","hinge_west"]
	if room=="court" and g.Map.Court.layout(g.world)==0:
		var barrier:Rect2=g.Map.Court.CLOTH if foot.y<g.Map.Court.VAT.get_center().y else g.Map.Court.BASKETS
		return ["loft","loft_court","court_loft"] if foot.x<barrier.get_center().x else ["market","market_court","court_market"]
	return []

static func entrance_to_pin(g)->Array:
	if not g.map_mark.get("from_map",false):return []
	return divided_entrance(g,g.map_mark.room,g.map_mark.p)

static func other_bank_exit(g)->String:
	if g.room!=g.map_mark.get("room",""):return ""
	var goal:=entrance_to_pin(g)
	if goal.is_empty():return ""
	var here:=divided_entrance(g,g.room,g.hero)
	return str(here[2]) if here[0]!=goal[0] else ""

static func obstruction(g)->String:
	if g.room=="shed" and Geometry2D.is_point_in_polygon(g.map_mark.p,g.Map.Shed.obstruction(g.world)):return "湿网铺到了记号上。把下纲往池边挽一挽。"
	if g.room=="loft" and g.Loft.cart(g.world).has_point(g.map_mark.p):return "量布案压住了记号。去桌边挪开它。"
	if g.room=="mill" and not g.world.get("frame_dry",false) and g.Mill.STEP.has_point(g.map_mark.p):return "纸框挡着那个落脚处。靠近纸框看看。"
	if not g.Map.on_floor(g.room,g.map_mark.p,g.world):return "原先落脚的地方现在走不上去。看看附近的踏板或通道。"
	if not g.can_stand(g.map_mark.p):return "有人正站在记号上。先走到旁边。"
	return ""
