extends RefCounted

const FORK:=preload("res://assets/river_fork.webp")
const CREW:=preload("res://assets/river_skiff.webp")
const EMPTY:=preload("res://assets/river_skiff_empty.webp")
const FATHER:=preload("res://assets/skiff_passenger.webp")
const DIP:=preload("res://assets/water_dip.wav")
const ROOMS:=["street","market","marsh"]
const NAMES:=["西渡红桩","南市染坊","芦湾听鸟棚"]
const FEET:=[Vector2(523,600),Vector2(413,708),Vector2(1251,465)]
const TIED:=[Vector2(569,599),Vector2(456,749),Vector2(1264,502)]
const BERTHS:=[Vector2(286,376),Vector2(228,169),Vector2(759,183)]
const ANGLES:=[-.10,2.06,-2.05]
const PAUSE:=Rect2(811,16,121,36)
const PIER_ART:=[Rect2(171,329,88,76),Rect2(133,132,92,36),Rect2(737,130,92,41)]
const LAND:=Rect2(770,480,161,39)
const BRAKE:=Rect2(612,480,143,39)
# Shoreline sampled at boat-centre clearance, including both paths around the headland.
static var channel:=PackedVector2Array([
	Vector2(28,245),Vector2(111,203),Vector2(222,172),Vector2(245,143),
	Vector2(209,97),Vector2(219,66),Vector2(337,106),Vector2(416,134),
	Vector2(465,163),Vector2(509,128),Vector2(631,91),Vector2(678,75),
	Vector2(640,112),Vector2(657,152),Vector2(741,175),Vector2(775,183),
	Vector2(837,204),Vector2(921,225),Vector2(934,432),Vector2(221,432),
	Vector2(279,390),Vector2(281,347),Vector2(238,328),Vector2(147,307),
	Vector2(34,281)
])

var deck:=preload("res://skiff_deck.gd").new()
var sail:=preload("res://skiff_sail.gd").new()
var pos:=Vector2.ZERO
var velocity:=Vector2.ZERO
var bearing:=0.0
var aim:=Vector2.INF
var oar_time:=0.0
var pulse:=1.0
var save_time:=0.0
var held:Dictionary={}
var anchored:=true
var words:=""

static func dock(w:Dictionary)->int:return clampi(int(w.get("skiff_dock",0)),0,2)

static func waiting(room:String,w:Dictionary)->bool:
	return w.get("borrowed_skiff",false) and not w.has("skiff_afloat") and room==ROOMS[dock(w)]

func visible_hull(g,place:Vector2)->bool:
	return waiting(g.room,g.world) and Rect2(TIED[dock(g.world)]-Vector2(29,47),Vector2(58,94)).has_point(place)

func open(g)->void:
	var i:=dock(g.world)
	if g.room!=ROOMS[i]:
		g.say("沈娘","小划子还系在"+str(NAMES[i])+"。桨在舱里，你到那儿去解缆。");return
	g.world["borrowed_skiff"]=true
	pos=BERTHS[i];bearing=ANGLES[i];velocity=Vector2.ZERO;anchored=true
	var state:Variant=g.world.get("skiff_afloat",{})
	if state is Dictionary:
		var p:Variant=state.get("foot",pos)
		if p is Vector2 and p.is_finite() and Geometry2D.is_point_in_polygon(p,channel):
			pos=p
			var a:=float(state.get("angle",bearing))
			if is_finite(a):bearing=a
	deck.reset(g.world.get("skiff_close_view",false))
	sail.reset(state if state is Dictionary else {},g.world.get("skiff_sail",false))
	aim=Vector2.INF;held.clear();oar_time=0;pulse=1;save_time=0
	words="沈娘指给我看：靛布下是南市，白芦花后有座听鸟棚。"
	if g.world.get("skiff_sail",false):words="帆和桨都在船里。小满想知道，靛布能不能兜着风一直到芦湾。" if not sail.raised else "帆还在桅上。转转船头，或点河面继续走。"
	g.screen="river_skiff";g.moving=false;g.scene_walk.stop();keep(g)

func keep(g)->void:
	var state:={"foot":pos,"angle":bearing}
	if g.world.get("skiff_sail",false):sail.record(state)
	g.world["skiff_afloat"]=state
	g.persist()

func nearby()->int:
	for i in BERTHS.size():
		if pos.distance_to(BERTHS[i])<51:return i
	return -1

func brake(g)->void:
	deck.cancel();sail.dragging=false;held.clear();aim=Vector2.INF;velocity=Vector2.ZERO;anchored=true;keep(g)
	words="双桨压住水。两岸的地标都静下来了。"

func land(g)->void:
	var i:=nearby()
	if i<0:
		words="离岸还有一段水。红桩、靛布或白芦花下，都有地方系船。";return
	held.clear();aim=Vector2.INF
	var trial:bool=g.world.get("skiff_sail",false) and dock(g.world)==1 and i==2 and sail.clean_leg and sail.distance>240
	if trial:g.world["wind_to_reeds"]=true
	g.world["skiff_dock"]=i;g.world.erase("skiff_afloat")
	g.play_foley(preload("res://assets/board_settle.wav"))
	g.enter(ROOMS[i],FEET[i],0)
	g.alert("一路没有动桨，风把蓝帆送进了白芦花。下回告诉小满。" if trial else "系在"+str(NAMES[i])+"了。小划子留在这头。",3)

func stroke(g,power:float)->void:
	sail.clean_leg=false
	velocity=(velocity+Vector2.UP.rotated(bearing)*power).limit_length(116.0)
	anchored=false;pulse=0;oar_time=.40
	g.play_foley(DIP)

func pause(g)->void:
	brake(g);g.screen="skiff_pause";g.focus=0

func press(g,k:Key,down:bool)->void:
	if down and k==KEY_C:
		deck.switch(g);sail.dragging=false;return
	if k==KEY_F and down and g.world.get("skiff_sail",false):
		deck.cancel();sail.toggle(g,self);return
	if k in [KEY_E,KEY_ENTER] and down:land(g);return
	if k in [KEY_SPACE,KEY_R,KEY_ESCAPE] and down:
		if k==KEY_ESCAPE:pause(g)
		else:brake(g)
		return
	if k not in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:return
	if not down:held.erase(k);return
	aim=Vector2.INF;held[k]=true;words=""
	if sail.raised:anchored=false
	if k in [KEY_A,KEY_LEFT]:bearing-=.14
	elif k in [KEY_D,KEY_RIGHT]:bearing+=.14
	elif sail.raised:sail.sheet=clampf(sail.sheet+(-6 if k in [KEY_W,KEY_UP] else 6),sail.MIN_TRIM,sail.MAX_TRIM)
	elif oar_time<=0:stroke(g,64 if k in [KEY_W,KEY_UP] else -43)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	var owned:bool=g.world.get("skiff_sail",false)
	if not sail.dragging and deck.pointer(g,self,e,p):return
	if owned and sail.pointer(g,self,e,p):return
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
	if PAUSE.has_point(p):pause(g);return
	if LAND.has_point(p):land(g);return
	if (Rect2(683,16,116,36) if owned else BRAKE).has_point(p):brake(g);return
	if p.y>451:return
	var wet_point:=deck.camera(self).affine_inverse()*p
	var target:=wet_point
	for i in BERTHS.size():
		if PIER_ART[i].has_point(wet_point) or wet_point.distance_to(BERTHS[i])<52:target=BERTHS[i];break
	if not Geometry2D.is_point_in_polygon(target,channel):
		words="桨尖碰不到那块地。沿岸边的绿水划，可以靠近栈桥。";return
	aim=target;held.clear();anchored=false;words=""

func update(g,dt:float)->void:
	deck.tick(dt)
	var time:=minf(dt,.5)
	while time>.00001:
		var step:=minf(.025,time);time-=step
		oar_time=maxf(0,oar_time-step);pulse=minf(1,pulse+step*1.5)
		var angle:=float(held.has(KEY_D) or held.has(KEY_RIGHT))-float(held.has(KEY_A) or held.has(KEY_LEFT))
		bearing=wrapf(bearing+angle*step*1.85,-PI,PI)
		var power:=0.0
		if aim.is_finite():
			var distance:=pos.distance_to(aim)
			if distance<10:
				aim=Vector2.INF;velocity=Vector2.ZERO;anchored=true
			else:
				var target_angle:=pos.direction_to(aim).angle()+PI/2
				bearing=rotate_toward(bearing,target_angle,step*2.8)
				if absf(angle_difference(bearing,target_angle))<.5:power=clampf(distance*1.55,18,64)
		elif sail.raised:
			var ease:=float(held.has(KEY_S) or held.has(KEY_DOWN))-float(held.has(KEY_W) or held.has(KEY_UP))
			sail.sheet=clampf(sail.sheet+ease*step*32,sail.MIN_TRIM,sail.MAX_TRIM)
		elif held.has(KEY_W) or held.has(KEY_UP):power=64
		elif held.has(KEY_S) or held.has(KEY_DOWN):power=-43
		if sail.raised and not anchored:sail.drive(self,step)
		elif not sail.raised and oar_time<=0 and power!=0:stroke(g,power)
		if not anchored:
			var flow:=Vector2(3.6,1.8) if pos.y<275 else Vector2(1.7,.65)
			var next:=pos+(velocity+flow)*step
			if Geometry2D.is_point_in_polygon(next,channel):
				if sail.raised:sail.distance+=pos.distance_to(next)
				pos=next
			else:
				velocity=Vector2.ZERO;aim=Vector2.INF;anchored=true
				words="船底轻轻擦了浅滩。朝开阔的水面换个方向，再送一桨。"
			if not sail.raised:velocity*=exp(-1.32*step)
	if (not held.is_empty() or not anchored or g.world.get("skiff_afloat",{}).get("foot",pos)!=pos):
		save_time+=dt
		if save_time>=.8:save_time=0;keep(g)

func shore(v,g)->void:
	if not waiting(g.room,g.world):return
	var i:=dock(g.world)
	var p:Vector2=TIED[i]
	v.draw_texture_rect(EMPTY,Rect2(p-Vector2(18,40),Vector2(36,80)),false)
	v.draw_line(p-Vector2(4,32),FEET[i]+Vector2(0,3),Color("#8b7753"),2,true)

func draw(v,g)->void:
	var frame:=deck.camera(self)
	v.draw_set_transform_matrix(frame)
	v.draw_texture_rect(FORK,Rect2(0,0,960,460),false)
	if aim.is_finite():
		v.draw_set_transform_matrix(frame*Transform2D(0,Vector2(1,.5),0,aim))
		v.draw_arc(Vector2.ZERO,8,0,TAU,25,Color("#c3dfc4a0"),1.6,true);v.draw_set_transform_matrix(frame)
	var dir:=Vector2.UP.rotated(bearing)
	var side:=dir.orthogonal()
	var stern:=pos-dir*17
	if velocity.length()>4:
		for sign_ in [-1,1]:
			var edge:Vector2=side*sign_
			v.draw_polyline(PackedVector2Array([stern+edge*4,stern-dir*9+edge*10,stern-dir*(15+velocity.length()*.15)+edge*12]),Color("#d0e6cfab"),1.4,true)
	if pulse<1:
		for sign_ in [-1,1]:
			var drop:Vector2=pos+side*sign_*18-dir*6
			v.draw_set_transform_matrix(frame*Transform2D(0,Vector2(1,.43),0,drop))
			v.draw_arc(Vector2.ZERO,3+pulse*13,0,TAU,22,Color(.85,.92,.82,.72*(1-pulse)),1.5,true)
		v.draw_set_transform_matrix(frame)
	v.draw_set_transform_matrix(frame*Transform2D(bearing,pos+Vector2(1,3)))
	var box:=Rect2(-12,-39,24,78) if sail.raised else Rect2(-21,-39,42,78)
	var sprite:=sail.HELM if sail.raised else CREW
	if deck.close and not sail.raised:
		sprite=deck.HULL;box=Rect2(-12.24,-39,23.87,78)
	v.draw_texture_rect(sprite,box,false,Color("#394f4666"))
	v.draw_set_transform_matrix(frame*Transform2D(bearing,pos))
	v.draw_texture_rect(sprite,box,false)
	if g.walking_with_father():v.draw_texture_rect(FATHER,Rect2(-6,-24 if sail.raised else 14,12,17),false)
	v.draw_set_transform_matrix(frame)
	if sail.raised:sail.rig(v,g,self)
	elif deck.close:deck.draw_oars(v,self,frame)
	deck.handles(v,self,frame)
	v.draw_set_transform(Vector2.ZERO)
	deck.button(v)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,296,63),false);v.label_text(Vector2(27,42),"西渡 · 三岔水",24,v.CREAM,true)
	v.draw_rect(PAUSE,Color("#2b4038e8"));v.center(PAUSE.get_center()+Vector2(0,5),"歇桨  Esc",15,v.CREAM)
	v.rect(0,451,960,89,Color("#2b4038"))
	var i:=nearby()
	var line:=words
	if line=="" and sail.raised and not anchored:line=sail.advice(self)
	if line=="":line="船沿碰得到"+str(NAMES[i])+"的埠头了。" if i>=0 else "一边晾着蓝布，一边翻着白芦花。"
	v.label_text(Vector2(28,480),line,17,v.CREAM)
	var help:="点水面掌舵　·　↑ ↓ 收放帆脚" if sail.raised else "点水面划船　·　← → 转头　 ↑ ↓ 进退"
	if deck.close:help="拖帆角绳结，往船尾收、往船头放　·　点水面掌舵" if sail.raised else "抓住桨叶往船尾拖，左右交替走直　·　反推可退船"
	v.label_text(Vector2(28,514),help,14,v.DIM)
	var owned:bool=g.world.get("skiff_sail",false)
	var stop:=Rect2(683,16,116,36) if owned else BRAKE
	v.draw_rect(stop,Color("#496151"));v.center(stop.get_center()+Vector2(0,5),"稳住船身  R",15,v.CREAM)
	if owned:sail.controls(v,not deck.close)
	v.draw_rect(LAND,Color("#e4ca9a") if i>=0 else Color("#bac0a5"));v.center(LAND.get_center()+Vector2(0,5),"在这里靠岸  E",16,Color("#2c3b31"))
