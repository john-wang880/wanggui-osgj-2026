extends ColorRect

const BUTTON:=Rect2(19,98,100,31)
const LEAVE:=Rect2(820,17,118,35)
const BOUNDS:=Rect2(4,4,952,532)
const PAPER:=preload("res://assets/piling_paper.webp")
const STOW:=Rect2(693,17,116,35)
var reply:=""
var eye:=Vector2(480,237)
var points:Array[Dictionary]=[]

func _ready()->void:
	size=Vector2(960,540);mouse_filter=Control.MOUSE_FILTER_IGNORE;hide()
	var glass:=ShaderMaterial.new()
	glass.shader=preload("res://scene_glance.gdshader");material=glass

func available(g)->bool:
	return g.screen=="walk" and g.room in ["home","street","tea"] and not g.minimap.expanded and not g.hold and not g.punt.aboard(g) and not g.handoff.dragging

func add_point(g,id:String,world:Vector2,title:String,words:String)->void:
	if not g.local_spots.has(id):return
	var at:Vector2=(world-g.cam)*g.zoom_factor
	if BOUNDS.has_point(at):points.append({"id":id,"at":at,"title":title,"words":words})

func person(g,id:String,words:String)->void:
	if not g.local_spots.has(id):return
	var body:Dictionary=g.local_spots[id]
	add_point(g,id,body.p-Vector2(0,54),body.label,words)

func gather(g)->void:
	points.clear()
	match g.room:
		"home":
			person(g,"mother","娘把布巾折了又展开，目光越过我，落到门那一头。" if not g.world.get("father_home",false) else "娘在饭桌旁，给爹留的筷子仍朝里摆着。")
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
			person(g,"teaman","茶伯在柜前。后墙水口的响声，问他最清楚。")
			add_point(g,"tea_paper",Vector2(326,335),"柜沿的拓片","纸贴着木边，墨色深的地方露出几行旧纹。")
			add_point(g,"kettle",Vector2(639,315),"炉上的铜壶","壶口冒着热汽。得绕到灶边去才能伸手。")
			add_point(g,"exit",Vector2(383,952),"茶铺门槛","过门槛就回到桥东水街。")

func aim(at:Vector2)->void:
	eye=at.clamp(BOUNDS.position,BOUNDS.end)
	material.set_shader_parameter("focus",eye/size)

func nearest()->int:
	var best:=-1;var distance:=33.
	for i in points.size():
		var d:=eye.distance_to(points[i].at)
		if d<distance:distance=d;best=i
	return best

func open(g)->void:
	if not available(g):return
	g.scene_walk.stop();g.scene_walk.hover_id="";g.kite.release();g.moving=false
	g.screen="scene_glance";g.drawn_hero=g.hero;g.cam=g.camera_target();g.scene_view.sync();g.minimap.sync()
	reply="";gather(g);aim((g.hero-g.cam)*g.zoom_factor-Vector2(0,78));show()

func close(g)->void:
	hide();points.clear();g.screen="walk";g.minimap.sync()

func walk_over(g)->void:
	var i:=nearest()
	if i<0:return
	var id:String=points[i].id
	close(g)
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
	if k in [KEY_X,KEY_ESCAPE]:
		if not echo:close(g)
		return
	if k==KEY_Q and not g.float_sketchbook.carried(g).is_empty():
		if not echo:g.float_sketchbook.put_away(g);close(g)
		return
	var shift:=Vector2.ZERO
	match k:
		KEY_LEFT,KEY_A:shift.x=-15
		KEY_RIGHT,KEY_D:shift.x=15
		KEY_UP,KEY_W:shift.y=-15
		KEY_DOWN,KEY_S:shift.y=15
		KEY_F:
			if not points.is_empty():aim(points[(nearest()+1)%points.size()].at)
		KEY_E,KEY_ENTER:
			if not echo:
				if g.float_sketchbook.carried(g).is_empty():walk_over(g)
				else:compare_here(g)
	if shift!=Vector2.ZERO:aim(eye+shift)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:aim(at);return
	if not e is InputEventMouseButton or not e.pressed:return
	if e.button_index==MOUSE_BUTTON_RIGHT:close(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if LEAVE.has_point(at):close(g);return
	if not g.float_sketchbook.carried(g).is_empty():
		if STOW.has_point(at):g.float_sketchbook.put_away(g);close(g);return
		aim(at);compare_here(g)
	else:aim(at);walk_over(g)

func control(g,e:InputEvent)->bool:
	if g.screen=="scene_glance":
		if e is InputEventKey and e.pressed:key(g,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		elif e is InputEventMouse:pointer(g,e,g.renderer.make_input_local(e).position)
		return true
	if not available(g):return false
	if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode==KEY_X or e.keycode==KEY_X):
		open(g);return true
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and BUTTON.has_point(g.renderer.make_input_local(e).position):
		open(g);return true
	return false

func button(v,g)->void:
	v.draw_rect(BUTTON,Color("#263d32ee"))
	v.draw_arc(BUTTON.position+Vector2(18,13),5,0,TAU,20,Color("#e9d5a1"),1.7,true)
	v.draw_line(BUTTON.position+Vector2(22,17),BUTTON.position+Vector2(27,22),Color("#e9d5a1"),1.7,true)
	v.label_text(BUTTON.position+Vector2(35,21),"X  举画" if not g.float_sketchbook.carried(g).is_empty() else "X  环顾",15,Color("#f8ecd0"))

func draw(v,g)->void:
	g.testimony.button(v,LEAVE,"X  收回目光")
	var i:=nearest()
	for j in 4:
		var base:=j*PI*.5+.13
		v.draw_arc(eye,92,base,base+.20,10,Color("#f6e2b998"),1.3,true)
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
	if i<0:
		v.draw_rect(Rect2(20,484,412,38),Color("#20362fed"))
		v.label_text(Vector2(33,509),"移动目光端详眼前的东西　·　F 换一处　·　X 返回",15,Color("#f1e6ca"))
		return
	var p:Dictionary=points[i]
	var box:=Rect2(18 if eye.x>480 else 525,397,416,125)
	if eye.y>365 and absf(eye.x-box.get_center().x)<255:box.position.y=37
	v.draw_rect(Rect2(box.position+Vector2(2,3),box.size),Color("#26332466"))
	v.draw_texture_rect(PAPER,box,false)
	v.label_text(box.position+Vector2(17,31),p.title,22,Color("#423a2c"),true)
	var y:=54
	for line in v.page_rows(p.words,382,16):
		v.label_text(box.position+Vector2(18,y),line,16,Color("#4d4839"));y+=21
	v.label_text(box.position+Vector2(18,110),"点眼前的物件或按 E 走近　·　F 换一处",14,Color("#6f5138"))
