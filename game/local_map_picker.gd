extends RefCounted

var feedback := ""
var pending := false
var pending_point := Vector2.ZERO
var pending_room := ""
var previous_target := ""
var previous_note := ""
var previous_mark: Dictionary = {}


func choose(g, world_point: Vector2) -> void:
	pending = false
	if not world_point.is_finite() or not Rect2(Vector2.ZERO, g.Map.SIZE[g.room]).has_point(world_point) or not g.Map.on_floor(g.room, world_point, g.world):
		finish(g, "这里落不了脚。")
		return
	if not g.can_stand(world_point):
		finish(g, "这里有人挡着，往旁边挪一点。")
		return
	pending_room = g.room
	pending_point = world_point
	previous_target = g.guide_target
	previous_note = g.guide_note
	previous_mark = g.map_mark.duplicate()
	pending = true
	var nav = g.minimap.walking_route
	nav.configure(g)
	# A continuous walkable segment proves reachability without a room-wide grid.
	if nav.clear_line(g, g.hero, world_point, 2.0):
		g.Mark.pin_point(g, world_point)
		finish(g, "已记下落脚处。")
	elif nav.built:
		confirm(g, nav)
	else:
		feedback = "在图上找通路……"


func tick(g, expanded: bool) -> void:
	if not pending and not expanded:
		return
	if g.screen != "walk" or (pending and (g.room != pending_room or previous_target != g.guide_target or previous_note != g.guide_note or previous_mark != g.map_mark)):
		pending = false
		feedback = ""
		return
	var nav = g.minimap.walking_route
	nav.configure(g)
	# update() already builds one slice when a marked destination is visible.
	if not nav.built and nav.target.is_empty():
		nav.fill_slice(g)
	if pending and nav.built:
		confirm(g, nav)


func confirm(g, nav) -> void:
	if not g.can_stand(pending_point) or not nav.can_reach_foot(g, pending_point):
		finish(g, "从这边走不到那里。")
		return
	g.Mark.pin_point(g, pending_point)
	finish(g, "已记下落脚处。")


func finish(g, words: String) -> void:
	pending = false
	feedback = words
	if not g.minimap.expanded:
		g.alert(words)
