extends RefCounted

var feedback := ""
var pending := false
var rejected := false
var pending_point := Vector2.ZERO
var pending_room := ""
var landmark := ""
var previous_target := ""
var previous_note := ""
var previous_mark: Dictionary = {}


# Project the same approaches for a hover and a confirmed mark. Do not
# touch the live navigation target or save state until a mark is accepted.
func quick_path(g, nav, at: Vector2, id: String) -> PackedVector2Array:
	if id.is_empty():return nav.links.short_path(g,g.hero,at,nav.people)
	var path:PackedVector2Array=nav.early_path(g,g.local_spots[id])
	if path.is_empty() and g.can_stand(at):
		path=nav.links.short_path(g,g.hero,at,nav.people)
	return path


func choose(g, world_point: Vector2, name_id := "") -> void:
	landmark = name_id
	pending = false
	rejected = false
	if not world_point.is_finite() or not Rect2(Vector2.ZERO, g.Map.SIZE[g.room]).has_point(world_point) or (landmark.is_empty() and not g.Map.on_floor(g.room, world_point, g.world)):
		finish(g, "这里落不了脚。",true)
		return
	if landmark.is_empty() and not g.can_stand(world_point):
		finish(g, "这里有人挡着，往旁边挪一点。",true)
		return
	pending_room = g.room
	pending_point = world_point
	previous_target = g.guide_target
	previous_note = g.guide_note
	previous_mark = g.map_mark.duplicate()
	pending = true
	var nav = g.minimap.walking_route
	nav.configure(g)
	var path:=quick_path(g,nav,world_point,landmark)
	if not path.is_empty():
		g.Mark.pin_point(g, path[-1], landmark)
		nav.use_mark_path(g.Mark.ID,path,true)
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
	var path:=PackedVector2Array()
	if not landmark.is_empty():
		# A name can sit over water or a roof. Use the same reachable approach
		# as an interaction, then mark the last stone on the path without acting.
		if g.local_spots.has(landmark) and not g.Mark.landmark_name(g,landmark).is_empty():
			path=nav.find_path(g,g.local_spots[landmark])
			if not path.is_empty():pending_point=path[-1]
	elif g.can_stand(pending_point):
		path=nav.find_path(g,{"id":g.Mark.ID,"p":pending_point})
	if path.is_empty():
		finish(g, "从这边走不到那里。",true)
		return
	g.Mark.pin_point(g, pending_point, landmark)
	nav.use_mark_path(g.Mark.ID,path,false)
	finish(g, "已记下落脚处。")


func finish(g, words: String, blocked := false) -> void:
	rejected = blocked
	pending = false
	feedback = words
	if not g.minimap.expanded:
		g.alert(words)
