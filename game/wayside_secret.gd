extends RefCounted

# Each itinerary remembers which side of its paper was showing.
# Keep "riddle" for saves made with the original west-bank slip.
const PAGE := Rect2(717,171,211,126)
const REACH := 95.
const BACK := Rect2(20,18,117,44)
const TAP := preload("res://assets/tea_wood_tap.wav")
var itinerary: String
var flag: String
var room: String
var target: Rect2
var foot: Vector2
var note: String

func _init(id:String,where:String,patch:Rect2,stand:Vector2,page:String) -> void:
	itinerary=id
	flag="riddle" if id=="west" else "tea_riddle"
	room=where
	target=patch
	foot=stand
	note=page

func found(g) -> bool: return g.notes.has(note)

func unlocked(g) -> bool:
	var slip=g.wayslip
	return slip.opened(g) and slip.route(g)==itinerary and slip.stage(g,itinerary)==3

func back(g) -> bool:
	return unlocked(g) and g.wayslip.state(g).get(flag,false)

func turn(g) -> void:
	var slip=g.wayslip
	var state: Dictionary=slip.state(g).duplicate()
	state[flag]=not back(g)
	if g.scene_walk.to_secret: g.scene_walk.stop()
	g.world["wayside_slips"]=state
	g.play_foley(g.repair_drawer.RUSTLE)
	g.persist()

func near(g) -> bool:
	return g.room==room and g.hero.distance_to(foot)<REACH

func revealed(g)->bool:return back(g)

func reach(g) -> void:
	if not revealed(g) or found(g) or not near(g):return
	g.greeting.clear()
	g.scene_walk.stop()
	g.chosen_spot=""
	g.moving=false
	g.facing=3
	begin(g)
	g.play_foley(TAP)
	g.renderer.queue_redraw()

func begin(_g) -> void:pass
func hint(_g) -> void:pass

func card_input(g,e: InputEvent) -> bool:
	if not unlocked(g):return false
	var looking:=back(g)
	if e is InputEventKey and e.pressed and not e.echo:
		var key:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if key in [KEY_PAGEUP,KEY_PAGEDOWN]:
			turn(g)
			return true
		if looking and key==KEY_L:
			study(g)
			return true
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var at: Vector2=g.renderer.make_input_local(e).position
	var paper: Vector2=at-g.wayslip.paper_offset(g)
	if PAGE.has_point(paper):
		turn(g)
		return true
	if not looking:return false
	if g.wayslip.COMPARE.has_point(paper):
		study(g)
		return true
	if g.wayslip.CARD.has_point(paper) or found(g) or g.room!=room:return false
	if not target.has_point(g.cam+at/g.zoom_factor):return false
	approach(g)
	return true

func approach(g)->void:
	if near(g):
		reach(g)
	else:
		g.greeting.clear()
		g.scene_walk.stop()
		g.scene_walk.to_secret=true
		g.scene_walk.route_to(g,foot)

func study(g) -> void:
	if found(g):open_note(g)
	elif near(g):reach(g)
	else:hint(g)

func open_note(g) -> void:
	g.scene_walk.stop()
	g.screen="walk"
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find(note)
