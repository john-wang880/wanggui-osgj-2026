extends RefCounted

# These three rooms are connected by ordinary doors. Outside them, keep
# the fold available without walking the player through a puzzle or a ferry.
const ROOMS := ["home","street","tea"]
const AT := {"mother":"home","boatwoman":"street","teaman":"tea"}
const ASK := Rect2(337,333,306,40)

static func answered(g,note:String)->bool:
	if note=="quay_carp":return not g.fishing.print_page.can_show(g)
	if note=="pear_fold":return g.world.get("pear_hairpin",false)
	if note in g.seed_rain.PAGES:
		var i:int=g.seed_rain.PAGES.find(note)
		return g.seeds.Gift.carried(g,i) or g.notes.has(g.seeds.Gift.PAGES[i])
	return (note=="moon_cup" and g.notes.has("cup_mate")) or (note=="cup_together" and g.notes.has("cup_mended"))

static func destination(g, note: String) -> String:
	if g.room not in ROOMS or g.punt.aboard(g) or g.walking_with_father() or g.minimap.expanded: return ""
	if not g.Conversation.FOLDS.has(note) or not g.notes.has(note): return ""
	var who: String = g.Conversation.FOLDS[note][0]
	if not AT.has(who): return ""
	if answered(g,note):return ""
	if note=="plank" and (not g.world.get("tested_bridge_wood",false) or g.told.has("asked/mother/tell_bridge_test")):return ""
	if note=="owner" and (not g.world.identified or g.notes.has("report") or g.told.has("mother")): return ""
	if who=="teaman" and g.board.helping(g.world): return ""
	if who=="boatwoman" and g.world.get("crew",false) and not g.world.get("rescued",false): return ""
	var room: String = AT[who]
	if who=="mother":
		var outing: Dictionary = g.world.get("mother_walk",{})
		if outing.get("mode","")=="waiting": room=outing.get("room",room)
		if g.mother_walk.location!="":
			if g.mother_walk.mode!="waiting" or g.mother_walk.moving: return ""
			room=g.mother_walk.location
		if note=="fold_ferry_word" and room!="home": return ""
	if room not in ROOMS: return ""
	if g.room==room: return who if g.local_spots.get(who,{}).get("person",false) else ""
	if g.room=="home" and g.Map.Supper.where(g.world)=="hand": return ""
	if g.mother_walk.hand.joined(g) or g.chestnuts.carrying(g): return ""
	return room if g.room=="street" else "exit"

static func begin(g) -> void:
	if g.journal_page!=0 or g.pair_index>=0 or g.reading_hint or g.came_from!="walk": return
	carry(g,g.current_note())

static func carry(g,note:String) -> void:
	var target := destination(g,note)
	if target.is_empty(): return
	g.folded_note=note
	g.play_foley(g.repair_drawer.RUSTLE)
	g.screen="walk"
	g.focus=0
	g.chosen_spot=""
	g.persist()
	g.scene_walk.visit(g,target,note)

static func reach(g, walk) -> void:
	var note: String = walk.folded_visit
	var target: String = walk.spot_id
	walk.stop()
	if g.folded_note!=note or destination(g,note)!=target: return
	var room: String = g.room
	g.interact()
	# On arrival the player still picks the question, including F. Only
	# an actual door transition may schedule the next walk.
	if g.screen!="walk" or g.room==room: return
	var next := destination(g,note)
	if not next.is_empty(): g.scene_walk.visit(g,next,note)

static func portrait(v,g,who: String, at: Vector2) -> void:
	v.draw_circle(at,19.,Color("#a66b3a"),true,-1,true)
	v.draw_circle(at,17.8,Color("#ebd6a5"),true,-1,true)
	v.Portraits.paint(v,who,Rect2(at-Vector2(17,17),Vector2(34,34)),true)

const ON_FOOT := Rect2(365,16,230,46)

static func control(g,e:InputEvent)->bool:
	if e is InputEventMouse:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			var at:Vector2=g.renderer.make_input_local(e).position
			g.scene_walk.stop()
			g.scene_walk.hover_id=""
			if e.button_index==MOUSE_BUTTON_LEFT and not ON_FOOT.has_point(at):
				g.scene_walk.click_world(g,at)
			g.renderer.queue_redraw()
		return true
	if e is InputEventKey and e.pressed:
		var key:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if key in [KEY_E,KEY_F,KEY_SPACE,KEY_ENTER]:return true
		if key==KEY_T:
			if not e.echo:
				g.scene_walk.stop()
				g.renderer.queue_redraw()
			return true
	return false

static func walking(v,g,note: String) -> void:
	var who: String = g.Conversation.FOLDS[note][0]
	var to: String = g.Conversation.NAMES[who]
	var base:=ON_FOOT.position
	v.Hud.tag(v,ON_FOOT,true)
	portrait(v,g,who,base+Vector2(25,23))
	v.label_text(base+Vector2(52,29),"去问"+to,16,v.Hud.RICE,true)
	v.draw_line(base+Vector2(137,13),base+Vector2(137,33),Color("#d6b57288"),1.)
	v.label_text(base+Vector2(152,29),"T   停步",15,v.MINT,true)
