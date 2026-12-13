extends RefCounted

# A fully revealed drawing offers a walk to the witness. Reaching a
# witness never starts an interview or writes anything to the notebook.
const WITNESSES:={"west":"boatwoman","tea":"teaman","home":"mother"}
const AT:={"boatwoman":"street","teaman":"tea","mother":"home"}
const ASK:=Rect2(583,375,240,43)

static func leg(g,who:String)->String:
	if not AT.has(who) or not g.guide_target.is_empty() or g.punt.aboard(g) or g.walking_with_father():return ""
	if g.hold or g.mother_walk.hand.joined(g) or g.chestnuts.carrying(g):return ""
	if who=="boatwoman" and g.world.get("crew",false) and not g.world.get("rescued",false):return ""
	if who=="teaman" and g.board.helping(g.world):return ""
	if g.room==AT[who]:return who if g.local_spots.get(who,{}).get("person",false) else ""
	if g.room=="home" and who=="boatwoman" and g.Map.Supper.where(g.world)!="hand":return "exit"
	return ""

static func offer(g)->String:
	if g.came_from!="walk" or not g.reading_hint or g.hint_level!=3 or g.journal_page!=0 or g.pair_index>=0:return ""
	var who:String=WITNESSES.get(g.hint_topic,"")
	if who=="" or g.Hints.topic(g)!=g.hint_topic or leg(g,who)=="":return ""
	return who

static func start(g,who:String)->void:
	var id:=leg(g,who)
	if id.is_empty():return
	g.scene_walk.visit(g,id)
	g.scene_walk.hint_visit=who

static func begin(g)->void:
	var who:=offer(g)
	if who.is_empty():return
	g.screen="walk";g.focus=0;g.chosen_spot=""
	g.play_foley(g.repair_drawer.RUSTLE)
	start(g,who)

static func reach(g,walk)->void:
	var who:String=walk.hint_visit
	var id:String=walk.spot_id
	walk.stop()
	if id!=leg(g,who):return
	if id==who:
		g.chosen_spot=who
		g.renderer.queue_redraw()
		return
	if id=="exit" and g.room=="home":
		g.interact()
		if g.screen=="walk" and g.room=="street":start(g,who)
