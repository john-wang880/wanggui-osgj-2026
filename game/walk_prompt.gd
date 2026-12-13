extends RefCounted

# One source of rectangles for drawing and pointer input. Classify the
# secondary action at the same place as the primary one, before layout.
const Marker := preload("res://talk_marker.gd")
const Waypost := preload("res://waypost.gd")
const ZONE := Rect2(0,451,389,89)
const RICE := Color("#fff2d8")
const AMBER := Color("#ffdb91")
const JADE := Color("#c1ded3")
const INK := Color("#0e2826")
const KEYS := {"E":KEY_E,"R":KEY_R,"N":KEY_N,"L":KEY_L,"F":KEY_F,"按住 E":KEY_E,"松开 E":KEY_E,"空格":KEY_SPACE}
var hover := KEY_NONE
var holding := false
const Song:=preload("res://slab_steps.gd")
var beat:=Song.OFF
var corner:=KEY_NONE

func sync_song(g)->void:
	var current:=Song.cue(g)
	if current==beat:return
	beat=current
	if hover==KEY_SPACE:hover=KEY_NONE
	g.renderer.queue_redraw()

# Fold only the labels. Keep both hit areas and keyboard actions live.
func quiet(g)->bool:
	if g.screen!="walk" or g.minimap.expanded or g.active!="hands" or not g.guide_target.is_empty() or g.world.has("pocket_ties"):return false
	if g.room=="home":return g.show_first_steps
	return g.room=="street" and not g.punt.aboard(g) and not g.handoff.dragging and not g.umbrella.dragging

func point_corner(g,at:Vector2)->void:
	var key:=KEY_NONE
	if quiet(g):
		if g.glance.BUTTON.has_point(at):key=KEY_X
		if g.pocket.BAG_BUTTON.has_point(at) or g.pocket.HELP.has_point(at):key=KEY_Q
	if key!=corner:
		corner=key
		g.renderer.queue_redraw()

func reset() -> void:
	corner=KEY_NONE
	hover = KEY_NONE
	holding = false

func active_spot(g) -> Dictionary:
	if g.scene_walk.taking_yoke or g.chestnuts.returning(g) or not g.scene_walk.pin_id.is_empty():return {}
	if g.screen != "walk" or g.punt.aboard(g) or g.minimap.expanded or g.handoff.dragging or g.bowl_setting.dragging_bowl(): return {}
	var b: Dictionary = g.closest()
	if b.is_empty() or g.greeting.reply.opened or (b.id == g.hoop.ID and g.hoop.upright): return {}
	return b

func choice(v, name: String, words: String, x: float, y: float, small := false) -> Dictionary:
	var n := 15 if small else 17
	var radius := 12 if small else 14
	var icon: float = float(radius*2) if name.length() == 1 else v.SANS.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+15.
	var width: float = icon+v.SANS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x+25.
	return {"code": KEYS.get(name, KEY_NONE), "name":name,"words":words,"icon":icon,"small":small,
		"box":Rect2(x,y,width,34 if small else 38)}

func first_question(g) -> bool:
	return g.show_first_steps and g.guide_target.is_empty() and not g.bowl_setting.drag_from_room \
		and g.scene_walk.pin_id.is_empty() and g.bowl_setting.first_offer(g) \
		and g.local_spots.has("mother") and g.mother_walk.location=="" and not g.notes.has("departure")

func at_berth(g,b:Dictionary)->bool:
	return b.get("id","") in g.ford.IDS and g.mother_walk.mode in ["tied","offer"] \
		and g.mother_walk.on_step(g) and not g.hold and g.chosen_spot.is_empty()

func layout(v,g,b: Dictionary) -> Array:
	if g.scene_walk.taking_yoke or g.chestnuts.returning(g) or not g.scene_walk.pin_id.is_empty():return []
	if g.mother_walk.hand.Boards.lead(g):return [step_button(v)]
	var rows := []
	if b.is_empty():
		if first_question(g):
			rows.append(choice(v,"E","去问娘",145,488))
		elif not g.guide_target.is_empty() and g.bowl_setting.first_offer(g):
			rows.append(choice(v,"空格","给爹留饭",145,488))
		return rows
	var alt: Dictionary = {} if g.hold else g.next_spot(b)
	if at_berth(g,b):
		var step:=choice(v,"E","过汀步",18,492,true)
		rows.append(step)
		if not alt.is_empty():rows.append(choice(v,"F","换目标",step.box.end.x+9,492,true))
		return rows
	var y := 456 if not alt.is_empty() else 488
	var primary: String = v.nearby_caption(b)
	var split := primary.find("　")
	var name := primary.left(split) if split > 0 else "E"
	var words := primary.substr(split+1) if split > 0 else primary
	var first := choice(v,name,words,18,y)
	rows.append(first)
	var second: Array = v.secondary_action(b)
	if not second.is_empty():
		rows.append(choice(v,second[0],second[1],first.box.end.x+6,y))
	if not alt.is_empty():
		rows.append(choice(v,"F",v.next_target_label(alt),18,495,true))
	return rows

func hit(v,g,at: Vector2) -> Key:
	if Waypost.visible(g,g.scene_walk.spot_id): return KEY_NONE
	if g.active=="float":
		var cue:=Song.cue(g)
		if Song.aim(g,at,cue):return KEY_SPACE
		if cue!=Song.OFF and ZONE.has_point(at):
			return KEY_SPACE if cue>=0 and song_button(v).box.has_point(at) else KEY_NONE
	if not ZONE.has_point(at) or g.screen != "walk" or g.minimap.expanded or g.punt.aboard(g) or g.handoff.slot >= 0 or g.bowl_setting.drag_from_room: return KEY_NONE
	for item in layout(v,g,active_spot(g)):
		if item.box.has_point(at): return item.code
	return KEY_NONE

func pointer(g, e: InputEventMouse, at: Vector2) -> bool:
	if e is InputEventMouseMotion:
		var next := hit(g.renderer,g,at)
		if next != hover:
			hover = next
			g.renderer.queue_redraw()
		if hover != KEY_NONE:
			g.scene_walk.hover_id = ""
			return true
		return false
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if not holding: return false
		holding = false
		g.release_plank()
		return true
	if g.hold: return false
	var code := hit(g.renderer,g,at)
	# A tap just after the beat must never walk the player to the corner.
	if code==KEY_NONE and Song.cue(g)==Song.WAIT and song_button(g.renderer).box.has_point(at):return true
	if code == KEY_NONE: return false
	if code==KEY_SPACE and Song.step(g):return true
	g.scene_walk.stop()
	g.scene_walk.hover_id = ""
	hover = KEY_NONE
	g.walk_action(code)
	holding = g.hold
	return true

func paint_choice(v, item: Dictionary) -> void:
	var box: Rect2 = item.box
	var icon: float = item.icon
	var hot: bool = item.code == hover
	var small: bool = item.small
	var text := JADE if small else RICE
	var gold := AMBER if not small else JADE
	var point := Vector2(box.position.x+6+icon*.5,box.get_center().y)
	if hot:
		v.Hud.underline(v,Vector2(box.position.x+icon+20,point.y+13),item.get("underline",box.size.x-icon-15))
		text = AMBER
	if item.name.length() == 1:
		v.Hud.token(v,(2 if small else 0)+(1 if hot else 0),point,icon*40./28.)
		v.center(point+Vector2(0,5),item.name,14 if small else 15,INK if hot else gold,true)
	else:
		var key := Rect2(point-Vector2(icon*.5,13),Vector2(icon,26))
		v.draw_rect(key,AMBER if hot else Color("#0b2427c4"))
		v.draw_rect(key,gold,false,1.1,true)
		v.center(point+Vector2(0,5),item.name,14,INK if hot else gold,true)
	v.label_text(Vector2(box.position.x+icon+16,point.y+6),item.words,15 if small else 17,text)

func step_button(v)->Dictionary:
	var step:=choice(v,"空格","迈一步",18,488)
	step.underline=step.box.size.x-step.icon-15.
	step.box.size.x=256.
	return step

func song_button(v)->Dictionary:
	return choice(v,"空格","踩水光",18,488)

func paint(v,g) -> void:
	var cue:=Song.cue(g)
	if cue!=Song.OFF:
		v.Hud.actions(v,164,false)
		if cue>=0:paint_choice(v,song_button(v))
		else:v.label_text(Vector2(29,513),"看石缝里的水光",16,JADE,true)
		return
	if g.mother_walk.hand.Boards.lead(g):
		v.Hud.actions(v,287,false)
		paint_choice(v,step_button(v))
		g.mother_walk.hand.Boards.counter(v,g,hover==KEY_SPACE)
		return
	var b := active_spot(g)
	if Waypost.visible(g,g.scene_walk.spot_id): return
	if not b.is_empty() and Waypost.visible(g,b.id):
		if b.id != g.scene_walk.hover_id and b.id != g.scene_walk.spot_id:
			Waypost.gleam(v,g,b.id,false)
	elif not b.is_empty() and (not at_berth(g,b) or g.scene_walk.hover_id==b.id) and not Waypost.visible(g,g.scene_walk.hover_id):
		var pin: Vector2 = (v.focus_point(b)-g.cam)*g.zoom_factor
		if b.get("person",false):
			pin.y -= 80 if b.id=="douzi" else 111
			if (g.greeting.speaker != "" and (g.chosen_spot == "" or g.greeting.speaker == g.chosen_spot)) or g.scene_walk.hover_id==b.id or g.testimony.ask.available(g): pin.y = -100
		if Rect2(13,65,934,390).has_point(pin) and (g.notice_time <= 0 or pin.y < 409):
			if b.get("person",false):Marker.paint(v,g,pin)
			elif b.id!="loose_caltrop" and not (b.id=="bridge" and g.mother_walk.hand.Boards.available(g)):
				v.prompt_icon(pin,false)
	var first: bool = not g.minimap.expanded and g.show_first_steps and g.closest().is_empty() and not g.greeting.reply.opened
	if b.is_empty() and not first: return
	var choices := layout(v,g,b)
	var right := 142.
	var y := 488.
	for item in choices:
		right = maxf(right,item.box.end.x)
		y = minf(y,item.box.position.y)
	v.Hud.actions(v,right,y<488)
	if first:
		v.label_text(Vector2(24,513),"WASD",16,AMBER,true)
		v.label_text(Vector2(90,513),"走动",17,RICE)
	for item in choices: paint_choice(v,item)
	if not b.is_empty() and b.id == g.scene_walk.hover_id and not choices.is_empty() and hover == KEY_NONE:
		var primary: Dictionary = choices[0]
		var box: Rect2 = primary.box
		v.Hud.underline(v,Vector2(box.position.x+primary.icon+20,box.get_center().y+13),box.size.x-primary.icon-15)
