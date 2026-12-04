extends RefCounted

# Each action must also be available in this person's current conversation.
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
var slot:=-1
var item:=""
var origin:=Vector2.ZERO
var finger:=Vector2.ZERO
var dragging:=false

func cancel()->void:
	slot=-1;item="";dragging=false

func bound(g,i:int)->String:
	return g.pocket.readable(g.pocket.ties(g)[i],g.carried_items())

func target(g,at:Vector2)->String:
	if not Rect2(0,0,960,540).has_point(at):return ""
	if g.show_minimap and Rect2(g.minimap.position,g.minimap.SIZE).has_point(at):return ""
	return g.scene_walk.person_at(g,g.cam+at/g.zoom_factor)

func pointer(g,e:InputEventMouse,at:Vector2)->bool:
	if e is InputEventMouseMotion:
		if slot<0:return false
		finger=at;dragging=dragging or finger.distance_to(origin)>7
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if g.minimap.expanded or g.hold or g.punt.aboard(g):return false
		var i:int=g.pocket.walk_slot(g,at)
		if i<0:return false
		g.scene_walk.stop();g.scene_walk.hover_id=""
		slot=i;item=bound(g,i);origin=at;finger=at;dragging=false
		return true
	if slot<0:return false
	var was_dragged:=dragging or at.distance_to(origin)>7
	var selected:=item;var i:=slot
	cancel()
	if bound(g,i)!=selected:return true
	if not was_dragged:g.pocket.pull(g,i);return true
	var who:=target(g,at)
	if who=="":g.alert("我把"+selected+"收回包边。",1.7)
	else:g.scene_walk.carry_to(g,who,selected)
	return true

func deliver(g,who:String,selected:String)->void:
	if not g.carried_items().has(selected) or not g.local_spots.get(who,{}).get("person",false):return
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

func draw(v,g)->void:
	if not dragging:return
	var who:=target(g,finger)
	var label:="松手收回" if who=="" else "递给"+str(g.local_spots[who].label)
	var size_:Vector2=v.SANS.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15)+Vector2(20,5)
	var x:=finger.x+24 if finger.x<780 else finger.x-24-size_.x
	var box:=Rect2(Vector2(x,clampf(finger.y-45,7,533-size_.y)),size_)
	v.draw_rect(Rect2(box.position+Vector2(2,2),size_),Color("#26362b6d"))
	v.draw_texture_rect(g.piling.PAPER,box,false)
	v.center(box.get_center()+Vector2(0,5),label,15,Color("#51412d"))
	g.pocket.symbol(v,item,finger+Vector2(0,9),Vector2(69,54))
