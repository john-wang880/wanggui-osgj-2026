extends RefCounted

# A field trip holds a draft, not a deduction. Only the original
# close-up / inspection can add the corresponding observation.
const DRAFT := "witness_draft"
const ROUTE := "witness:check"
const SPOT := {"west":"witness_post", "east":"outlet"}
const PLACE := {"west":"西渡空桩", "east":"墙脚水口"}
const FACT := {"west":"bare_piling", "east":"mouth"}
const GO := Rect2(504,451,174,42)

static func saved(g) -> String:
	var draft = g.world.get(DRAFT)
	if not draft is Array or draft.size()!=3 or not draft[0] is String or not SPOT.has(draft[0]): return ""
	if not draft[1] is int or not draft[2] is int or draft[1]==draft[2]: return ""
	if mini(draft[1],draft[2])<0 or maxi(draft[1],draft[2])>3: return ""
	if g.notes.has("witness_"+draft[0]): return ""
	if draft[0]=="east" and not g.notes.has("witness_west"): return ""
	return draft[0]

static func guiding(g) -> bool:
	return g.guide_note==ROUTE and not g.guide_target.is_empty() and g.guide_target==saved(g)

static func allowed(g,page) -> bool:
	return page.pair.marked.size()==2 and SPOT.has(page.question) and not nearby(g,page.question)

static func nearby(g,bank:String) -> bool:
	if bank.is_empty() or g.room!="street" or not g.notes.has(FACT[bank]):return false
	var spot:Dictionary=g.local_spots.get(SPOT[bank],{})
	return not spot.is_empty() and g.hero.distance_squared_to(spot.p)<g.REACH_SQUARED

static func take(g,page) -> void:
	if not allowed(g,page):return
	var bank:String=page.question
	g.world[DRAFT]=[bank,page.pair.marked[0],page.pair.marked[1]]
	page.pending=-1
	page.question=""
	page.dragging=-1
	g.lines.clear()
	g.after=""
	g.focus=0
	g.chosen_spot=""
	g.guide_target=bank
	g.guide_note=ROUTE
	g.show_minimap=true
	g.screen="walk"
	g.alert("先去"+PLACE[bank]+"看看。",2.)
	if g.scene_walk.can_follow(g):g.scene_walk.toggle_pin(g)
	g.persist()

static func ready(g,id:String) -> bool:
	if id not in ["witness_post","outlet"]:return false
	var bank:=saved(g)
	return not bank.is_empty() and SPOT[bank]==id and nearby(g,bank)

static func resume(g) -> void:
	if not ready(g,g.closest().get("id","")):return
	var page=g.testimony
	var draft:Array=g.world[DRAFT]
	page.open(g,"walk")
	# Recheck testimony and placements; the player may have moved
	# a pin in the meantime. Never grant a conclusion just by walking.
	page.check_sheet(g)
	if page.question==draft[0]:
		page.pair.marked.assign(draft.slice(1))
		g.play_foley(preload("res://assets/paper_rustle.wav"))

static func finish(g,bank:String) -> void:
	if saved(g)!=bank:return
	if guiding(g):
		g.guide_target=""
		g.guide_note=""
	g.world.erase(DRAFT)

static func footer(v,page) -> void:
	var g=v.g
	if nearby(g,page.question):
		v.center(Vector2(590,477),"摸到两道空槽" if page.question=="west" else "亲眼见了刨花",16,page.RED,true)
	elif allowed(g,page):
		v.draw_texture_rect(g.piling.PAPER,GO,false,Color("#923e2b"))
		v.center(GO.get_center()+Vector2(0,6),"O  先去摸桩" if page.question=="west" else "O  先看水口",17,page.FILL,true)
