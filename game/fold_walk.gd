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

static func walking(v,g,note: String) -> void:
	var who: String = g.Conversation.FOLDS[note][0]
	var to: String = g.Conversation.NAMES[who]
	var box := Rect2(387,18,184,41)
	v.Hud.tag(v,box,true)
	portrait(v,g,who,box.position+Vector2(26,20))
	v.label_text(box.position+Vector2(53,26),"带着折页去问"+to,15,v.Hud.RICE,true)
