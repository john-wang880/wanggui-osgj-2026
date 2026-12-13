extends ColorRect

const Ink := preload("res://glance_ink.gd")
var text_rows := {}
var thread := preload("res://glance_thread.gd").new()
var pointer_at := Vector2.INF
const Landmarks := preload("res://glance_landmarks.gd")
const LENS_SHIFT := 0.16
const BUTTON:=Rect2(15,14,97,32)
const LEAVE:=Rect2(820,17,118,35)
const BOUNDS:=Rect2(4,4,952,532)
const PAPER:=preload("res://assets/piling_paper.webp")
const STOW:=Rect2(693,17,116,35)
var reply:=""
var eye:=Vector2(480,237)
var points:Array[Dictionary]=[]
var inspected := -1
var card_box := Rect2()

func _ready()->void:
	size=Vector2(960,540);mouse_filter=Control.MOUSE_FILTER_IGNORE;hide()
	var glass:=ShaderMaterial.new()
	glass.shader=preload("res://scene_glance.gdshader");material=glass
	glass.set_shader_parameter("lens_shift", LENS_SHIFT)

func available(g)->bool:
	return g.screen=="walk" and g.Map.NAMES.has(g.room) and not g.minimap.expanded and not g.hold and not g.punt.aboard(g) and not g.handoff.dragging and not g.umbrella.dragging and not g.bowl_setting.drag_from_room

func glance_key(g) -> Key:
	return KEY_I if g.umbrella.spread(g) or g.whistle.available(g) else KEY_X

func add_point(g,id:String,world:Vector2,title:String,words:String)->void:
	if not g.local_spots.has(id):return
	var at:Vector2=(world-g.cam)*g.zoom_factor
	if BOUNDS.has_point(at):
		points.append({"id":id, "at":at, "title":title, "words":words,
			"way":Landmarks.WAYS.has(id) or id == "exit"})

func person(g,id:String,words:String)->void:
	if not g.local_spots.has(id):return
	var body:Dictionary=g.local_spots[id]
	add_point(g,id,body.p-Vector2(0,54),body.label,words)

func gather(g)->void:
	points.clear()
	match g.room:
		"home":
			person(g,"mother","娘把布巾折了又展开。刚理过一遍的桌子，她又回头看。" if not g.world.get("father_home",false) else "娘在饭桌旁，给爹留的筷子仍朝里摆着。")
			var spoken:bool=g.told.get("heard_stub",false)
			add_point(g,g.stub.ID,g.stub.PROP.get_center(),"娘说的那半张渡条" if spoken else "碗边的半张纸","娘说爹昨晚把它搁在桌角。红印只剩半边，得拿起来才能读清。" if spoken else "纸边起了毛，上头露出一点红。离得太远，看不清写了什么。")
			add_point(g,g.rice.ID,g.rice.PROP.get_center(),"饭桌上的蒸笼","笼边有一圈竹箍，白糯米堆得快要冒出来。")
			add_point(g,"chair",g.Map.Supper.TABLE+Vector2(33,-77),"筷子留着的位置","筷尖朝里摆，碗正扣在旁边。" if g.Map.Supper.where(g.world)=="table" else "两根筷子并排搁着，留出了放碗的位置。")
			add_point(g,"rice_bench",g.Map.Supper.BENCH-Vector2(0,30),"矮凳上的青碗" if g.Map.Supper.where(g.world)=="bench" else "腾空的矮凳","倒扣的碗底还挂着水。" if g.Map.Supper.where(g.world)=="bench" else "刚端起来的青碗，底圈在凳上留了水印。")
			add_point(g,g.repair_drawer.ID,g.repair_drawer.FACE.get_center(),"有铜拉手的木屉","铜拉手下露出一点擦灯布。")
			add_point(g,"home_window",g.home_window.CORD.get_center(),"后窗的拉绳","细绳从窗格垂下来。顺着往上看，是朝西渡开的后窗。")
			add_point(g,g.heel_trail.HOME_ID,g.heel_trail.HOME_FOOT,"门槛里的泥印","湿泥粘住了一道草鞋纹。要走到门边才能看清。")
			add_point(g,"exit",Vector2(383,952),"敞着的门","再走几步就是门外的石路。")
		"street":
			person(g,"boatwoman","沈娘就在这儿。渡条上的红印是不是她的，当面问才晓得。" if g.world.get("home_stub",false) and not g.notes.has("ferry_guest_pair") else "沈娘坐在西岸，身边就是借用台。")
			if not g.world.lamp:
				add_point(g,"scoop_post" if g.world.get("landing_in_net",false) and g.active!="hook" else "lamp",g.landing.float_box(g).get_center(),"水上的木托","木边慢慢打着转，中间像是搁着什么。得下到低阶才够得着。")
				if not g.world.get("landing_in_net",false):
					add_point(g,"scoop_post",g.landing.HOOP,"竹圈兜网","竹圈上打了个红结。网口的缆绳，一直牵到沈娘脚边。")
			var dip=g.wayslip.prints.pear
			var words:="白花落在瓮里，慢慢打着转。小时候我踮着脚，刚好能够到瓮沿。"
			if g.notes.has(dip.NOTE):words="一瓮春天。隔着这么多年，掌心里好像还握着那根瓢把。"
			if g.world.get("pear_hairpin",false):words="当时我光顾着数花，怎么就没瞧见，娘鬓边空了呢。"
			add_point(g,dip.JAR,dip.LIP,"白花下的瓮",words)
			add_point(g,"rack",Vector2(454,620),"木埠借用台","挂钩处露着一道浅浅的木色。" if g.world.hook else "一根细长的钩柄横在木架边，伸手便能取下来。")
			add_point(g,g.fog_ferry.ID,g.fog_ferry.WORLD_BOAT.get_center(),"卖豆腐的小船","豆腐盘上还冒着热汽，船家把桨横搭在舷边。")
			add_point(g,"witness_post",g.testimony.PROP.get_center(),"西渡的缆桩","木头上横着两道不同宽窄的旧槽。")
			add_point(g,g.heel_trail.WEST_ID,g.heel_trail.WEST_FOOT,"岔开的泥印","一行泥点朝桥，一行往低阶。足印的细纹要凑近看。")
			add_point(g,"inlet",g.ribbon.WORLD_INLET.get_center(),"墙边的渠口","木沿只容得下一块小木浮，水从这里钻进墙底。")
			add_point(g,"outlet",g.Channel.NORTH_POINTS[2],"墙根的石嘴","石头下面湿漉漉的，刨花顺着水往外翻。")
			add_point(g,"plank",g.bridge_trial.WORLD_WOOD.get_center(),"桥下的木片","一角浸着水，另一角靠在木桩边。")
			add_point(g,"drift_west",g.west_catch.WORLD_BRANCH.get_center(),"低阶旁的浮枝","几根枝条拦住顺着水面漂来的东西。")
			add_point(g,"bridge",Vector2(749,480),"柳桥的石栏","扶住低栏朝下看，两岸的声音都听得见。")
		"tea":
			if g.Map.Hinge.helping(g.world):
				add_point(g,"teaman",Vector2(391,450),"茶伯的空椅","茶伯去后渠帮我扶绳了。椅子还朝着柜台。")
			else: person(g,"teaman","茶伯在柜前。后墙水口的响声，问他最清楚。")
			add_point(g,"tea_paper",Vector2(326,335),"柜沿的拓片","纸贴着木边，墨色深的地方露出几行旧纹。")
			add_point(g,"kettle",Vector2(639,315),"炉上的铜壶","壶口冒着热汽。得绕到灶边去才能伸手。")
			add_point(g,"exit",Vector2(383,952),"茶铺门槛","过门槛就回到桥东水街。")
	Landmarks.collect(self, g)

func aim(at:Vector2)->void:
	eye=at.clamp(BOUNDS.position,BOUNDS.end)
	material.set_shader_parameter("focus",eye/size)
	var detail := nearest()
	if detail >= 0 and detail != inspected:
		inspected = detail
		if thread.origin < 0: card_box = place_card()

func nearest()->int:
	var best:=-1;var distance:=33.
	for i in points.size():
		var d:=eye.distance_to(points[i].at)
		if d<distance:distance=d;best=i
	return best

# Prefer details straight ahead. A nearby detail just off axis is still reachable.
func next_detail(origin: Vector2, direction: Vector2, current: int = -1) -> int:
	var best := -1
	var best_score := INF
	for i in points.size():
		if i == current: continue
		var offset: Vector2 = points[i].at - origin
		var forward := offset.dot(direction)
		if direction != Vector2.ZERO and forward <= 0: continue
		var score := offset.length() + 2.0 * absf(offset.cross(direction))
		if direction == Vector2.ZERO and points[i].way: score += 1200.0
		if score < best_score:
			best_score = score
			best = i
	return best

func follow_direction(direction: Vector2) -> void:
	var index := next_detail(eye, direction, nearest())
	if index >= 0: aim(points[index].at)

# This is recomputed only on selection changes. Crossing empty space on the
# way to the button must leave the card in place.
func place_card() -> Rect2:
	var point: Vector2 = points[inspected].at
	var anchor: int = thread.origin
	var preferred := 20 if point.x > 480 else 527
	var best := Rect2()
	var least := INF
	for y in [384, 57, 218]:
		for x in [preferred, 547 - preferred]:
			var box := Rect2(x, y, 413, 143)
			var score := 0.0 if y == 384 else (.5 if y == 57 else 2.)
			if box.grow(75).has_point(point): score += 100
			if box.has_point(point): score += 1000
			if anchor >= 0:
				if box.grow(24).has_point(points[anchor].at): score += 90
				for end in thread.links[anchor].ends:
					if box.grow(24).has_point(points[end].at): score += 90
			for p in points:
				if box.grow(16).has_point(p.at): score += 1
			if score < least:
				least = score
				best = box
	return best

func reading_card() -> Rect2:
	return card_box

func walk_button() -> Rect2:
	return Rect2(reading_card().get_center()+Vector2(-124,29), Vector2(104,34))

func link_button() -> Rect2:
	return Rect2(reading_card().get_center()+Vector2(-7,29), Vector2(128,34))

func open(g)->void:
	if not available(g):return
	g.scene_walk.stop();g.scene_walk.hover_id="";g.kite.release();g.moving=false
	g.screen="scene_glance";g.drawn_hero=g.hero;g.cam=g.camera_target();g.scene_view.sync();g.minimap.sync()
	reply = ""
	inspected = -1
	gather(g)
	thread.prepare(self,g)
	pointer_at = Vector2.INF
	var origin: Vector2 = (g.hero - g.cam) * g.zoom_factor - Vector2(0, 78)
	var first := next_detail(origin, Vector2.ZERO)
	var nearby: String = g.closest().get("id", "")
	for j in points.size():
		if points[j].id == nearby and not points[j].way:
			first = j
			break
	aim(points[first].at if first >= 0 else origin)
	show()

func close(g)->void:
	thread.reset()
	text_rows.clear()
	hide();points.clear();inspected = -1;g.screen="walk";g.minimap.sync()

func walk_over(g, i: int)->void:
	if i<0:return
	var id:String=points[i].id
	var take_hook:=thread.landing(self)
	var take_net:=thread.net(self)
	close(g)
	if take_net:
		g.landing.walk_to(g,"scoop_post")
		return
	if take_hook and g.scene_walk.lamp_trip.offered(g):
		g.scene_walk.lamp_trip.begin(g)
		return
	if not g.local_spots.has(id):return
	g.scene_walk.stop();g.scene_walk.spot_id=id
	g.scene_walk.route_to(g,g.local_spots[id].p)

func compare_here(g)->void:
	var i:=nearest()
	if i<0:
		reply="把目光挪到河岸上的东西，再和画对一眼。";return
	reply=g.float_sketchbook.compare(g,points[i].id)
	if g.float_sketchbook.carried(g).is_empty():
		close(g);g.alert(reply,4)

func key(g,k:Key,echo:bool)->void:
	thread.grip=-1
	pointer_at = Vector2.INF
	if k == KEY_SPACE or (k == KEY_ESCAPE and thread.origin >= 0):
		if not echo: thread.toggle(self,k == KEY_SPACE)
		return
	if thread.found and k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_F,KEY_A,KEY_S,KEY_W,KEY_D]:
		thread.toggle(self)
	if k in [KEY_X,KEY_I,KEY_ESCAPE]:
		if not echo:close(g)
		return
	if k==KEY_Q and not g.float_sketchbook.carried(g).is_empty():
		if not echo:g.float_sketchbook.put_away(g);close(g)
		return
	var shift:=Vector2.ZERO
	match k:
		KEY_LEFT:follow_direction(Vector2.LEFT)
		KEY_A:shift.x=-15
		KEY_RIGHT:follow_direction(Vector2.RIGHT)
		KEY_D:shift.x=15
		KEY_UP:follow_direction(Vector2.UP)
		KEY_W:shift.y=-15
		KEY_DOWN:follow_direction(Vector2.DOWN)
		KEY_S:shift.y=15
		KEY_F:
			if not points.is_empty():aim(points[(inspected+1)%points.size()].at)
		KEY_E,KEY_ENTER:
			if not echo:
				if thread.origin >= 0 and not thread.found: thread.try_point(self,g)
				elif g.float_sketchbook.carried(g).is_empty():walk_over(g, inspected)
				else:compare_here(g)
	if shift!=Vector2.ZERO:aim(eye+shift)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	pointer_at = at
	if thread.grip>=0:
		if e is InputEventMouseMotion:
			thread.pull(self,g,at,false)
			return
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			thread.pull(self,g,at,true)
			return
		thread.grip=-1
	var reading: bool = inspected >= 0 and g.float_sketchbook.carried(g).is_empty() and reading_card().has_point(at)
	if e is InputEventMouseMotion:
		if not reading and not thread.found: aim(at)
		return
	if not e is InputEventMouseButton or not e.pressed:return
	if e.button_index==MOUSE_BUTTON_RIGHT:close(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if LEAVE.has_point(at):close(g);return
	if reading:
		if walk_button().has_point(at): key(g,KEY_E,false)
		elif link_button().has_point(at):
			key(g,KEY_SPACE if thread.origin >= 0 or thread.links.has(inspected) else KEY_F,false)
		return
	if thread.origin >= 0:
		if thread.found:
			if at.distance_to(points[inspected].at) < 33:
				if not thread.start(self,at):walk_over(g,inspected)
			else:
				thread.toggle(self)
				aim(at)
		else:
			aim(at)
			thread.try_point(self,g)
		return
	if not g.float_sketchbook.carried(g).is_empty():
		if STOW.has_point(at):g.float_sketchbook.put_away(g);close(g);return
		aim(at);compare_here(g)
	else:
		aim(at)
		if not thread.start(self,at):walk_over(g,nearest())

func control(g,e:InputEvent)->bool:
	if g.screen=="scene_glance":
		if e is InputEventKey and e.pressed:key(g,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		elif e is InputEventMouse:pointer(g,e,g.renderer.make_input_local(e).position)
		return true
	if not available(g):return false
	if e is InputEventKey and e.pressed and not e.echo and glance_key(g) in [e.physical_keycode, e.keycode]:
		open(g);return true
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and BUTTON.has_point(g.renderer.make_input_local(e).position):
		open(g);return true
	return false

func button(v,g)->void:
	v.Hud.lamp(v,BUTTON.position + Vector2(15, 16))
	var prefix := "I  " if glance_key(g) == KEY_I else "X  "
	v.label_text(BUTTON.position + Vector2(33, 22), prefix + ("举画" if not g.float_sketchbook.carried(g).is_empty() else "环顾"), 16, v.CREAM, true)

func projected(index: int) -> Vector2:
	var delta: Vector2 = points[index].at-eye
	var scale_factor := 1.0 - LENS_SHIFT * (1.0 - smoothstep(53.,99.,delta.length()))
	return eye + delta / scale_factor

func draw(v,g)->void:
	var i := nearest()
	var tracing: bool = thread.origin >= 0
	if tracing:
		var goal: Vector2 = projected(i) if i >= 0 else eye
		var flowers:bool=thread.found and i>=0 and points[i].id==g.wayslip.prints.pear.JAR
		Ink.trail(v,projected(thread.origin),goal,thread.found,flowers)
	for j in points.size():
		var at := projected(j)
		if tracing and j == thread.origin:
			Ink.ring(v,at,Ink.GREEN)
			continue
		if j == i or (not tracing and j == inspected):
			Ink.ring(v,at,Ink.HONEY)
			continue
		if points[j].way:
			v.draw_circle(at, 6, Color("#11282bbb"), true, -1, true)
			v.draw_arc(at, 4.5, 0, TAU, 4, Color("#b5e2d6"), 1.5, true)
			continue
		if not tracing and thread.links.has(j):
			v.draw_circle(at,6.0,Ink.SHADOW,true,-1,true)
			Ink.drop(v,at,Ink.GREEN,4.4)
			continue
		v.draw_circle(at, 4.5, Color("#162d2ec9"), true, -1, true)
		v.draw_arc(at, 3.5, 0, TAU, 12, Color("#eddbad"), 1, true)
	for quadrant in 4:
		var start := quadrant * PI * .5 + .13
		v.draw_arc(eye, 92, start, start + .20, 10, Color("#f6e2b998"), 1.3, true)
	Ink.wash(v, Vector2(940,17),Vector2(210,57))
	v.center(LEAVE.get_center()+Vector2(0,5),"X  收回目光",16,v.CREAM,true)
	var pull:bool=(not tracing or thread.found) and thread.links.has(inspected) and not thread.landing(self)
	Ink.wash(v,Vector2(85 if pull else 46,16),Vector2(373 if pull else 218,57))
	v.label_text(Vector2(22,35), "方向键选景　F 换一处",15,v.MINT)
	if pull:v.label_text(Vector2(192,35),"从金圈接着拖" if thread.found else "从亮处拖线，顺着看",15,Ink.HONEY)
	var sheet:Dictionary=g.float_sketchbook.carried(g)
	if not sheet.is_empty():
		g.testimony.button(v,STOW,"Q  收好画")
		var site:=int(g.world.shore_sketch_site)
		var corner:=Vector2(19,65) if eye.x>455 else Vector2(727,65)
		var card:=Rect2(corner,Vector2(213,162))
		v.draw_rect(Rect2(card.position+Vector2(3,5),card.size),Color("#1d261b66"));v.draw_texture_rect(PAPER,card,false)
		g.float_sketchbook.illustration(v,Rect2(corner+Vector2(9,10),Vector2(195,105)),site,int(sheet.knot))
		v.label_text(corner+Vector2(12,142),g.float_sketchbook.NAMES[site],21,Color("#394736"),true)
		var box:=Rect2(19,451,922,72)
		v.draw_rect(box,Color("#23392fee"))
		var line:String=reply if reply!="" else (points[i].title if i>=0 else g.float_sketchbook.DETAILS[site])
		v.label_text(box.position+Vector2(17,28),line,19,Color("#f6ebd6"),true)
		v.label_text(box.position+Vector2(17,55),"点实景或按 E 对画　·　F 换一处　·　X 放低画继续走",15,Color("#dbcba8"))
		return
	if inspected >= 0: Ink.panel(v,self)
