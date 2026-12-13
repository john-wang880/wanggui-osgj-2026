extends RefCounted

# Each action must also be available in this person's current conversation.
const Lantern := preload("res://hand_lantern.gd")
const ACTIONS:={
	"窗前的双面画笺":["sill:show"],
	"荷叶包的八两豆腐":["tofu:give"],
	"缠蓝线的竹茶则":["scoop:give"],
	"沈娘的两段缆绳":["lines:return"],
	"自己抄的鱼纹纸":["vat:gift","vat:boat"],
	"荷叶粢饭团":["ricewrap:give"],
	"爹留下的渡条":["guest_ticket:match","guest_ticket:mother","guest_ticket:guest"],
	"给茶伯的字条":["eaves:show"],"纸包桂花":["eaves:home"],
	"扣盖的茶碗":["teabrew:give"],"木托旧灯":["showlamp","motherlamp"],
	"红布木浮":["teafloat"],"爹削的竹哨":["whistle:teach","whistle:father"],
	"小满的染样":["riverpost:deliver"],"盛银鲫的鱼篓":["steam_carp"],
	"蓝花包袱":["bundle:give","bundle:fill"]}
const FROM_BAG := 2
const OFFER := Rect2(362, 474, 236, 46)
const VERBS := {
	Lantern.ITEM:"拿灯给",
	"爹留下的渡条":"递渡条给", "给茶伯的字条":"递字条给",
	"荷叶包的八两豆腐":"递豆腐给", "纸包桂花":"递桂花给"
}
var hover_slot := -1
var over_offer := false
var slot:=-1
var item:=""
var origin:=Vector2.ZERO
var finger:=Vector2.ZERO
var dragging:=false

func cancel()->void:
	slot=-1;item="";dragging=false
	hover_slot = -1
	over_offer = false

func bound(g,i:int)->String:
	return g.pocket.readable(g.pocket.ties(g)[i],g.carried_items())

func target(g,at:Vector2)->String:
	if not Rect2(0,0,960,540).has_point(at):return ""
	if g.minimap.fold.covers(g.minimap,at-g.minimap.position):return ""
	return g.scene_walk.person_at(g,g.cam+at/g.zoom_factor)

# Invitations are contextual. Conversation actions remain the authority for
# which items can actually change hands, including when a walk is interrupted.
func suggestion(g) -> String:
	if g.screen != "walk" or g.minimap.expanded or g.hold or slot >= 0 or g.greeting.reply.opened or g.pocket.edge.opened() \
			or g.scene_walk.destination.is_finite() or g.punt.aboard(g): return ""
	var person: Dictionary = g.closest()
	if not person.get("person", false): return ""
	var id: String = person.id
	if g.world.get("home_stub", false):
		if not g.notes.has("ferry_guest_pair"):
			if id == "boatwoman" and g.room == "street": return g.stub.ITEM
		elif id in ["chengsu", "douzi"] and not g.told.get("stub_" + id, false):
			return g.stub.ITEM
	if id == "teaman" and g.umbrella.stage(g) == "note": return g.umbrella.NOTE
	if id == "mother":
		if Lantern.beside(g):return Lantern.ITEM
		if g.umbrella.stage(g) == "packet": return g.umbrella.PACKET
		if g.room == "home" and g.tofu.carrying(g): return g.tofu.ITEM
	return ""

func offer(g) -> bool:
	var selected := suggestion(g)
	if selected.is_empty(): return false
	var who: String = g.closest().id
	cancel()
	g.scene_walk.hover_id = ""
	g.scene_walk.carry_to(g, who, selected)
	return true

func take(g, selected: String, at: Vector2, source: int) -> void:
	g.scene_walk.stop()
	g.scene_walk.hover_id = ""
	slot = source
	item = selected
	origin = at
	finger = at
	dragging = false

func pointer(g,e:InputEventMouse,at:Vector2)->bool:
	if e is InputEventMouseMotion:
		if slot < 0:
			var over := OFFER.has_point(at) and not suggestion(g).is_empty()
			var i: int = g.pocket.walk_slot(g, at)
			if over != over_offer or i != hover_slot:
				over_offer = over
				hover_slot = i
				g.renderer.queue_redraw()
			if over: g.scene_walk.hover_id = ""
			return over
		finger=at;dragging=dragging or finger.distance_to(origin)>7
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if g.minimap.expanded or g.hold or g.punt.aboard(g):return false
		if OFFER.has_point(at) and offer(g): return true
		var i:int=g.pocket.walk_slot(g,at)
		if i<0:return false
		take(g,bound(g,i),at,i)
		return true
	if slot<0:return false
	var was_dragged:=dragging or at.distance_to(origin)>7
	var selected:=item;var i:=slot
	cancel()
	if i==FROM_BAG:
		if not g.carried_items().has(selected):return true
		if not was_dragged:g.use_carried(selected);return true
		if not ACTIONS.has(selected):return true
	else:
		if bound(g,i)!=selected:return true
		if not was_dragged:g.pocket.pull(g,i);return true
	var who:=target(g,at)
	if who=="":g.alert("我把"+selected+("收回行囊。" if i==FROM_BAG else "收回包边。"),1.7)
	else:g.scene_walk.carry_to(g,who,selected)
	return true

func deliver(g,who:String,selected:String)->void:
	if not g.carried_items().has(selected):return
	if selected==g.Story.ITEMS.carp and who=="home" and g.fishing.can_cook(g):
		g.interact()
		if g.room=="home" and g.screen=="walk" and g.local_spots.get("mother",{}).get("person",false):
			g.scene_walk.carry_to(g,"mother",selected)
		return
	if not g.local_spots.get(who,{}).get("person",false):return
	if who==g.Map.Sill.ID and selected==Lantern.ITEM and g.Map.Sill.offer(g)==g.Map.Sill.SHOW:
		g.Map.Sill.present(g);return
	g.prepare_options(who)
	var allowed:Array=ACTIONS.get(selected,[])
	for i in g.options.size():
		if allowed.has(g.options[i][1]):
			g.screen="interact";g.focus=i;g.select();return
	var who_name:String=g.local_spots[who].label
	if selected==g.stub.ITEM:
		if who=="teaman":
			g.say(who_name,"这是西渡沈娘的印。她自己守着木柜，哪一班船都有存根。");return
		if who=="boatwoman":
			g.say(who_name,"存根搁在西渡的木柜里。等上了岸，你拿来，咱们对着日光看。");return
	g.say("阿澄","我把"+selected+"拿给"+who_name+"瞧了瞧，又收回了包边。")

func face_slot(g,i:int)->void:
	var person:Dictionary=g.Conversation.partner(g)
	var selected:=bound(g,i)
	if selected!="" and not person.is_empty():deliver(g,person.id,selected)

func rect(panel:Rect2,i:int)->Rect2:
	return Rect2(panel.position.x+i*163,panel.end.y+7,159,36)

func click(g,panel:Rect2,at:Vector2)->bool:
	for i in 2:
		if bound(g,i)!="" and rect(panel,i).has_point(at):face_slot(g,i);return true
	return false

func pockets(v,g,panel:Rect2)->void:
	if not g.world.has("pocket_ties"):return
	for i in 2:
		var selected:=bound(g,i)
		if selected=="":continue
		var box:=rect(panel,i)
		v.draw_rect(Rect2(box.position+Vector2(2,2),box.size),Color("#27352b66"))
		v.draw_texture_rect(g.piling.PAPER,box,false)
		v.label_text(box.position+Vector2(6,23),str(i+1),14,Color("#925036"),true)
		g.pocket.symbol(v,selected,box.position+Vector2(34,18),Vector2(31,28))
		v.label_text(box.position+Vector2(56,23),"递"+selected,14,Color("#483c30"))

func invitation(v, g, selected: String) -> void:
	var at := OFFER.get_center()
	var person: Dictionary = g.closest()
	var words: String = VERBS[selected] + ("娘" if person.id == "mother" else str(person.label))
	var light := Color("#fff0b3") if over_offer else Color("#dcb579")
	v.draw_texture_rect(g.pocket.WASH, OFFER.grow_individual(38, 3, 38, 3), false)
	for side in [-1, 1]:
		var pos: Vector2 = at + Vector2(0, side * 23)
		v.draw_line(pos - Vector2(98, 0), pos + Vector2(98, 0), Color(light, .48), 1)
		v.draw_colored_polygon(PackedVector2Array([pos - Vector2(6,0), pos - Vector2(0,2), pos + Vector2(6,0), pos + Vector2(0,2)]), light)
	g.pocket.symbol(v, selected, at - Vector2(89, 0), Vector2(42, 32))
	var key := "回车" if g.umbrella.open_air(g) or g.kite.held(g) else "空格"
	v.draw_key(at - Vector2(57, 10), key, 40)
	v.label_text(at + Vector2(-5, 6), words, 18, light if over_offer else v.CREAM, true)

func draw(v,g)->void:
	if not dragging:
		var selected := suggestion(g)
		if not selected.is_empty(): invitation(v, g, selected)
		return
	var who:=target(g,finger) if slot!=FROM_BAG or ACTIONS.has(item) else ""
	var label:="松手收回" if who=="" else "递给"+str(g.local_spots[who].label)
	var size_:Vector2=v.SANS.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15)+Vector2(20,5)
	var x:=finger.x+24 if finger.x<780 else finger.x-24-size_.x
	var box:=Rect2(Vector2(x,clampf(finger.y-45,7,533-size_.y)),size_)
	v.draw_rect(Rect2(box.position+Vector2(2,2),size_),Color("#26362b6d"))
	v.draw_texture_rect(g.piling.PAPER,box,false)
	v.center(box.get_center()+Vector2(0,5),label,15,Color("#51412d"))
	g.pocket.symbol(v,item,finger+Vector2(0,9),Vector2(69,54))
