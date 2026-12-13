extends RefCounted

# A tap keeps the map open until dismissed. Holding M keeps its original
# momentary behaviour, including allowing the player to walk as they read.
const CLOSE := Rect2(379,2,119,38)
const GO := Rect2(327,254,171,46)
const FIRST := Rect2(0,0,168,37)
const COMPASS := Vector2(26,18)
const TAB := Rect2(95,0,73,27)
const STILL:=3.6
var still_time:=0.
var keep_open:=false
var reading:=false
var latched := false
var dragging := false
var hover := Vector2.INF
var grab := Vector2.INF
var focused := ""

# A pause on an unmarked walk leaves just the needle. Keep the map
# open while a player is looking at it or explicitly asked to see it.
func at_rest(map,delta:float,free:bool)->bool:
	var g=map.g
	if map.room!=g.room:reading=false
	if map.room!=g.room or not free or map.expanded or not g.show_minimap or keep_open:
		still_time=0.
	elif g.moving or g.scene_walk.destination.is_finite():
		still_time=0.
	elif not reading:
		still_time=minf(STILL,still_time+minf(.12,delta))
	return still_time>=STILL

func cycle(map,step:int)->void:
	var choices:=PackedStringArray()
	for entry in map.legends:
		if entry.box.has_area():choices.append(entry.id)
	if choices.is_empty():return
	var index:=choices.find(focused)
	if index<0:index=-1 if step==1 else 0
	focused=choices[posmod(index+step,choices.size())]
	map.pencil.position=map.map_point(map.g.local_spots[focused].p)
	map.pencil.visible=not map.Names.Seal.SIGNS.has(focused)
	map.queue_redraw()

func select(map,id:String)->void:
	hover=Vector2.INF
	map.aiming=false
	focused=""
	map.pencil.visible=false
	map.picker.choose(map.g,map.g.local_spots[id].p,id)
	map.queue_redraw()

func point_name(map,at:Vector2)->String:
	if not latched or not map.cached_expanded or map.aiming or not at.is_finite():return ""
	for item in map.legends:
		if item.box.has_area() and item.box.grow(-3.).has_point(at):return item.id
	# A tap on the seal carries the same intent as the written name.
	# The surrounding paper still takes an exact mark, including drags.
	for item in map.legends:
		if map.Names.Seal.SIGNS.has(item.id) and item.point.distance_squared_to(at)<=8.8*8.8:
			return item.id
	return ""

func preview(map)->String:
	if map.aiming:return focused
	if dragging and grab.distance_squared_to(hover)>25.:return ""
	return point_name(map,hover)

func reset() -> void:
	reading=false
	focused=""
	latched = false
	dragging = false
	hover = Vector2.INF

func covers(map, local: Vector2) -> bool:
	if map.first_fold:return FIRST.has_point(local)
	if map.cached_expanded: return Rect2(Vector2.ZERO, map.OPEN_SIZE).has_point(local)
	return (Rect2(Vector2.ZERO, map.SIZE) if map.cached_open else TAB).has_point(local)

func open(map) -> void:
	map.g.greeting.reply.close()
	map.g.scene_walk.stop()
	map.g.scene_walk.hover_id=""
	map.g.prompts.reset()
	map.picker.feedback=""
	map.picker.rejected=false
	map.expanded=true
	latched=true
	map.sync()
	map.g.renderer.queue_redraw()

func close(map) -> void:
	map.cancel_map_key()
	map.sync()
	map.g.renderer.queue_redraw()

func on_trip(g) -> bool:
	return g.scene_walk.pin_id == g.Mark.ID

# Only the name marked during this opening of the chart can be tapped
# again to walk. Never treat a saved pin or a rejected attempt as a tap.
func confirmed(map)->String:
	var p=map.picker
	if not latched or p.pending or p.rejected or p.feedback.is_empty():return ""
	if map.g.guide_target!=map.g.Mark.ID or map.g.map_mark.get("room","")!=map.g.room:return ""
	return p.landmark if map.g.map_mark.get("landmark","")==p.landmark else ""

func can_go(map) -> bool:
	var g = map.g
	if dragging or map.picker.pending or map.picker.rejected: return false
	var name:=preview(map)
	if not name.is_empty() and name!=confirmed(map):return false
	if g.guide_target != g.Mark.ID or g.map_mark.get("room","") != g.room: return false
	if not g.map_mark.get("from_map",false) or g.punt.aboard(g) or g.hold: return false
	return not g.scene_walk.at_pin(g,g.Mark.ID)

func follow(map) -> void:
	if not can_go(map): return
	var g=map.g
	map.cancel_map_key()
	g.greeting.doorstep_time=0
	g.scene_walk.toggle_pin(g)
	map.sync()
	g.renderer.queue_redraw()

func control(map, e: InputEvent) -> bool:
	var g = map.g
	if not g or g.screen!="walk": return false
	if not map.expanded:
		if e is InputEventMouseMotion:reading=map.cached_open and covers(map,map.make_input_local(e).position)
		if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT: return false
		if g.hold or g.handoff.dragging or g.bowl_setting.drag_from_room or g.umbrella.dragging: return false
		if not covers(map,map.make_input_local(e).position):return false
		open(map)
		return true
	if not map.cached_expanded: return false
	if e is InputEventKey and e.pressed:
		var k: Key = e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k==KEY_O:
			if not e.echo: follow(map)
			return true
		if (k==KEY_ESCAPE and not map.aiming) or (k==KEY_M and latched):
			if not e.echo: close(map)
			return true
		if k==KEY_TAB: dragging=false
		return false
	if not e is InputEventMouse:return false
	var at: Vector2=map.make_input_local(e).position
	var on_paper: bool=map.paper_rect().has_point(at)
	if e is InputEventMouseMotion:
		var before:=preview(map)
		var changed:=GO.has_point(hover)!=GO.has_point(at) or CLOSE.has_point(hover)!=CLOSE.has_point(at)
		hover=at
		if changed or before!=preview(map):map.queue_redraw()
		if not map.aiming:
			map.pencil.visible=on_paper
			if on_paper:
				var id:=preview(map)
				map.pencil.visible=not map.Names.Seal.SIGNS.has(id)
				map.pencil.position=map.map_point(g.local_spots[id].p) if g.local_spots.has(id) else at
		return true
	if not e is InputEventMouseButton: return false
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
		close(map)
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if dragging:
			dragging=false
			map.pencil.visible=on_paper
			var id:=point_name(map,at)
			if on_paper and not id.is_empty() and grab.distance_squared_to(at)<=25. and id==point_name(map,grab) and g.local_spots.has(id):
				if id==confirmed(map) and can_go(map):
					map.pencil.visible=false
					follow(map)
					return true
				select(map,id)
			elif on_paper:map.try_place(at)
			map.queue_redraw()
		return true
	if CLOSE.has_point(at) or (latched and not Rect2(Vector2.ZERO,map.OPEN_SIZE).has_point(at)):
		close(map)
	elif on_paper:
		grab=at;hover=at;focused=""
		dragging=true
		map.aiming=false
		map.pencil.visible=true
		map.pencil.position=at
		map.queue_redraw()
	elif GO.has_point(at): follow(map)
	return true
