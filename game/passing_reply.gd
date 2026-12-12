extends RefCounted

const BOWL_LINE := "筷子齐了，还差你爹的碗。"
const SET_LINE := "他一回来，正好坐这儿吃。"
const WATER_LINE := "水打着转儿，把什么抵在桩边了？"
const HOOK_LINE := "上头差一截。底下那级还露着。"
const LABELS := {"bowl":"我去拿碗。","place":"我去摆好。","door":"我给爹留门。","ask":"爹几时走的？","look":"我去低阶看看。","net":"沈娘，帮我撑网吧。"}
const SPOTS := {"bowl":"rice_bench","place":"chair","door":"exit","ask":"mother","look":"lamp","net":"boatwoman"}
var opened := false
var hovered := -1

func close()->void:
	opened=false;hovered=-1

func actions(g)->Array:
	var talk=g.greeting
	if g.screen!="walk" or g.minimap.expanded or g.hold or g.handoff.dragging or g.bowl_setting.drag_from_room:return []
	if g.chosen_spot!="" and g.chosen_spot!=talk.speaker:return []
	if talk.speaker=="mother" and g.room=="home" and talk.words in [BOWL_LINE,SET_LINE] and g.mother_walk.location=="" and not g.notes.has("departure") and not g.world.get("father_home",false):
		return [{"bench":"bowl","hand":"place","table":"door"}.get(g.Map.Supper.where(g.world),"door"),"ask"]
	if talk.speaker=="boatwoman" and g.room=="street" and talk.words in [WATER_LINE,HOOK_LINE] and not g.world.lamp:
		return ["look","net"]
	return []

func say_box(v,g)->Rect2:
	var person:Vector2=(g.local_spots[g.greeting.speaker].p-g.cam)*g.zoom_factor
	var w:float=v.SANS.get_string_size(g.greeting.words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+94
	var x:=clampf(person.x-w*.5,15,945-w)
	var y:=clampf(person.y-153,14,365)
	if g.show_minimap and x+w>756 and y<129:x=maxf(15,745-w)
	return Rect2(x,y,w,38)

func answers_box(g)->Rect2:
	var person:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor
	var x:float=person.x+33 if person.x<662 else person.x-225
	return Rect2(clampf(x,15,750),clampf(person.y-65,147,338),193,76)

func row(g,i:int)->Rect2:
	var b:=answers_box(g)
	return Rect2(b.position+Vector2(0,i*40),Vector2(b.size.x,36))

func draw(v,g,options:Array)->void:
	var balloon:=say_box(v,g)
	var who:Vector2=(g.local_spots[g.greeting.speaker].p-g.cam)*g.zoom_factor
	var tail:=Vector2(clampf(who.x,balloon.position.x+14,balloon.end.x-14),balloon.end.y)
	var paper:=Color("#f2e7cc")
	v.draw_rect(Rect2(balloon.position+Vector2(1,3),balloon.size),Color("#32312567"))
	v.draw_colored_polygon(PackedVector2Array([tail-Vector2(7,1),tail+Vector2(6,-1),tail+Vector2(1,7)]),paper)
	v.draw_rect(balloon,paper)
	v.label_text(balloon.position+Vector2(12,25),g.greeting.words,17,Color("#374137"))
	var button:=Rect2(balloon.end.x-68,balloon.position.y+6,60,26)
	v.draw_rect(button,Color("#d5c8a8"))
	v.center(button.get_center()+Vector2(0,5),"收起" if opened else "Y  回话",14,Color("#3b493b"))
	if not opened:return
	for i in options.size():
		var b:=row(g,i)
		var ink:=Color("#47695e") if hovered==i else Color("#304b43f2")
		if i==0:
			var left:bool=b.get_center().x>(g.drawn_hero.x-g.cam.x)*g.zoom_factor
			var side:=Vector2(b.position.x if left else b.end.x,b.get_center().y)
			var dx:=1. if left else -1.
			v.draw_colored_polygon(PackedVector2Array([side+Vector2(dx,-5),side+Vector2(-8*dx,2),side+Vector2(dx,7)]),ink)
		v.draw_rect(b,ink);v.draw_line(b.position+Vector2(28,8),b.position+Vector2(28,28),Color("#afbe9d"),1.,true)
		v.center(b.position+Vector2(15,23),str(i+1),14,Color("#e1cfa2"))
		v.label_text(b.position+Vector2(39,24),LABELS[options[i]],16,Color("#fcf0d7"))

func choose(g,action:String)->void:
	var target:String=SPOTS[action]
	g.greeting.clear()
	if not g.local_spots.has(target):return
	g.scene_walk.stop();g.scene_walk.spot_id=target;g.scene_walk.reply_action=action
	g.scene_walk.route_to(g,g.local_spots[target].p)

func reach(g,action:String)->void:
	var id:String=SPOTS[action]
	g.source=id
	match action:
		"bowl":
			if g.Map.Supper.where(g.world)=="bench":g.Map.Supper.handle(g,id)
		"place":
			if g.bowl_setting.may_open(g):g.bowl_setting.open(g)
		"ask":g.Story.run(g,"asktime")
		"door":g.door_wedge.open(g)
		"look":
			if not g.world.lamp:g.landing.open(g,"hook" if g.active=="hook" else "look")
		"net":
			if not g.world.lamp:g.landing.unfold(g)

func input(g,e:InputEvent)->bool:
	if g.screen!="walk":close();return false
	if e is InputEventKey and e.pressed and not e.echo and KEY_Y in [e.keycode,e.physical_keycode]:g.greeting.recall(g)
	var options:=actions(g)
	if options.is_empty():close();return false
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k==KEY_Y:opened=not opened;hovered=-1;return true
		if not opened:return false
		if k in [KEY_1,KEY_2,KEY_ENTER,KEY_E]:
			choose(g,options[1 if k==KEY_2 else 0]);return true
		close();return k in [KEY_ESCAPE,KEY_Q,KEY_SPACE]
	if not e is InputEventMouse:return false
	var p:Vector2=g.renderer.make_input_local(e).position
	if e is InputEventMouseMotion:
		if opened:
			var before:=hovered
			hovered=0 if row(g,0).has_point(p) else (1 if row(g,1).has_point(p) else -1)
			if hovered!=before:g.renderer.queue_redraw()
			if hovered>=0:return true
		return false
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if opened:
		for i in options.size():
			if row(g,i).has_point(p):choose(g,options[i]);return true
	if say_box(g.renderer,g).has_point(p):
		opened=not opened;hovered=-1;return true
	close();return false
