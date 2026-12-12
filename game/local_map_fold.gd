extends RefCounted

# A tap keeps the map open until dismissed. Holding M keeps its original
# momentary behaviour, including allowing the player to walk as they read.
const CLOSE := Rect2(379,2,119,38)
const GO := Rect2(327,254,171,46)
const FIRST := Rect2(0,0,168,37)
const COMPASS := Vector2(26,18)
const TAB := Rect2(95,0,73,27)
var latched := false
var dragging := false
var hover := Vector2.INF

func reset() -> void:
	latched = false
	dragging = false
	hover = Vector2.INF

func covers(map, local: Vector2) -> bool:
	if map.first_fold:return FIRST.has_point(local)
	if map.cached_expanded: return Rect2(Vector2.ZERO, map.OPEN_SIZE).has_point(local)
	return (Rect2(Vector2.ZERO, map.SIZE) if map.cached_open else TAB).has_point(local)

func open(map) -> void:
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

func can_go(map) -> bool:
	var g = map.g
	if dragging or map.picker.pending or map.picker.rejected: return false
	if g.guide_target != g.Mark.ID or g.map_mark.get("room","") != g.room: return false
	if not g.map_mark.get("from_map",false) or g.punt.aboard(g) or g.hold: return false
	return not g.scene_walk.at_pin(g,g.Mark.ID)

func follow(map) -> void:
	if not can_go(map): return
	var g=map.g
	map.cancel_map_key()
	g.scene_walk.toggle_pin(g)
	map.sync()
	g.renderer.queue_redraw()

func control(map, e: InputEvent) -> bool:
	var g = map.g
	if not g or g.screen!="walk": return false
	if not map.expanded:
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
		if GO.has_point(hover)!=GO.has_point(at) or CLOSE.has_point(hover)!=CLOSE.has_point(at):
			map.queue_redraw()
		hover=at
		if not map.aiming:
			map.pencil.visible=on_paper
			if on_paper: map.pencil.position=at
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
			if on_paper: map.try_place(at)
			map.queue_redraw()
		return true
	if CLOSE.has_point(at) or (latched and not Rect2(Vector2.ZERO,map.OPEN_SIZE).has_point(at)):
		close(map)
	elif on_paper:
		dragging=true
		map.aiming=false
		map.pencil.visible=true
		map.pencil.position=at
		map.queue_redraw()
	elif GO.has_point(at): follow(map)
	return true
