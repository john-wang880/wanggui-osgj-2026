extends RefCounted

const Reach:=preload("res://paper_reach.gd")
static var FORK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/river_fork.webp")
static var CREW: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/river_skiff.webp")
static var EMPTY: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/river_skiff_empty.webp")
static var FATHER: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/skiff_passenger.webp")
const DIP:=preload("res://assets/water_dip.wav")
const ROOMS:=["street","market","marsh","mill"]
const NAMES:=["西渡红桩","南市染坊","芦湾听鸟棚","纸坊木梯"]
const FEET:=[Vector2(523,600),Vector2(413,708),Vector2(1251,465),Reach.MILL_FOOT]
const TIED:=[Vector2(569,599),Vector2(456,749),Vector2(1264,502),Reach.MILL_TIE]
const BERTHS:=[Vector2(286,376),Vector2(228,169),Vector2(759,183),Reach.LADDER]
const ANGLES:=[-.10,2.06,-2.05,-1.95]
const PAUSE:=Rect2(872,3,78,51)
const PIER_ART:=[Rect2(171,329,88,76),Rect2(133,132,92,36),Rect2(737,130,92,41),Reach.LADDER_ART]
const LAND:=Rect2(770,480,161,39)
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

var sight:=preload("res://skiff_sight.gd").new()
var luff:=preload("res://skiff_luff.gd").new()
var tack:=preload("res://skiff_tack.gd").new()
var wake:=preload("res://skiff_wake.gd").new()
var reeds:=preload("res://sail_reeds.gd").new()
var atlas:=preload("res://skiff_ink.gd").new()
var bird:=preload("res://skiff_egret.gd").new()
var course:=preload("res://skiff_course.gd").new()
var post:=preload("res://river_post.gd").new()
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
var inside_reach:=false
var fetching_shen := false
var anchored:=true
var words:=""

static func dock(w:Dictionary)->int:return clampi(int(w.get("skiff_dock",0)),0,ROOMS.size()-1)

static func waiting(room:String,w:Dictionary)->bool:
	return not w.has("skiff_afloat") and room==ROOMS[dock(w)]

func shore_point(w:Dictionary)->Vector2:
	var p:Vector2=TIED[dock(w)]
	if dock(w)==0 and w.get("skiff_line",{}).get("off_post",false):p.x-=21
	return p

func visible_hull(g,place:Vector2)->bool:
	if not waiting(g.room,g.world):return false
	if dock(g.world)==0 and Rect2(FEET[0]-Vector2(12,25),Vector2(24,30)).has_point(place):return true
	return Rect2(shore_point(g.world)-Vector2(29,47),Vector2(58,94)).has_point(place)

func can_fetch_shen(g) -> bool:
	if g.screen!="talk" or g.room!="mill" or g.source!="father" or g.speaker!="陈和":return false
	if g.lines.size()!=1 or g.after!="" or not g.world.get("met_father",false):return false
	if g.world.get("crew",false) or g.world.get("rescued",false):return false
	return waiting(g.room,g.world) and g.local_spots.has("river_skiff")

func from_bank(g)->void:
	if g.room=="street" and not g.world.get("borrowed_skiff",false):g.cast_off.open(g)
	else:open(g)

func open(g,for_shen:=false)->void:
	luff.clear()
	sight.reset()
	wake.clear()
	reeds.rest()
	fetching_shen=for_shen
	atlas.clear()
	var i:=dock(g.world)
	if g.room!=ROOMS[i]:
		g.say("沈娘","小划子还系在"+str(NAMES[i])+"。桨在舱里，你到那儿去解缆。");return
	g.world.erase("skiff_line");g.world["borrowed_skiff"]=true
	bird.open(g.world);course.clear();inside_reach=i==3
	pos=BERTHS[i];bearing=ANGLES[i];velocity=Vector2.ZERO;anchored=true
	var state:Variant=g.world.get("skiff_afloat",{})
	if state is Dictionary:
		var p:Variant=state.get("foot",pos)
		var upstream:bool=state.get("paper_reach",inside_reach)==true
		if p is Vector2 and p.is_finite() and valid_water(p,upstream):
			inside_reach=upstream
			pos=p
			var a:=float(state.get("angle",bearing))
			if is_finite(a):bearing=a
	post.restore(g)
	atlas.heading.expanded=1.
	deck.reset(g.world.get("skiff_close_view",false))
	tack.restore(state if state is Dictionary else {})
	sail.reset(state if state is Dictionary else {},g.world.get("skiff_sail",false))
	aim=Vector2.INF;held.clear();oar_time=0;pulse=1;save_time=0
	words="靛布下是南市，白芦花后有个听鸟棚。咦，芦花前怎么漂来了几片纸？"
	if g.world.get("skiff_sail",false):words="帆和桨都在船里。小满想知道，靛布能不能兜着风一直到芦湾。" if not sail.raised else "帆还在桅上。转转船头，或点河面继续走。"
	if tack.homeward(g,self):
		words="" if sail.raised else "燕子斜着往南市飞。升起帆，也能借这阵风回去吗？"
	if inside_reach:words="白纸在墙头晾着，木梯垂到水面。下游的碎纸漂回三岔水。"
	g.screen="river_skiff";g.moving=false;g.scene_walk.stop()
	if fetching_shen:atlas.toggle(g,self)
	keep(g)

func keep(g)->void:
	post.record(g)
	var state:={"foot":pos,"angle":bearing,"paper_reach":inside_reach}
	if g.world.get("skiff_sail",false):
		sail.record(state)
		if tack.leg>0:state["tack"]=tack.leg
	g.world["skiff_afloat"]=state
	g.persist()

func valid_water(at:Vector2,upstream:bool)->bool:
	return Reach.water(at) if upstream else Geometry2D.is_point_in_polygon(at,channel)

func gate()->Vector2:
	return Reach.MILL_GATE if inside_reach else Reach.FORK_GATE

func at_gate()->bool:
	return pos.distance_to(gate())<36.0

func enter_channel(g)->void:
	luff.clear()
	sight.reset()
	wake.clear()
	reeds.rest()
	atlas.clear()
	bird.open(g.world);course.clear();inside_reach=not inside_reach
	pos=Reach.MILL_GATE+Vector2(49,-13) if inside_reach else Reach.FORK_GATE+Vector2(-38,35)
	bearing=1.14 if inside_reach else -2.34
	velocity=Vector2.ZERO;held.clear();aim=Vector2.INF;anchored=true
	deck.cancel();sail.dragging=false;pulse=1;oar_time=0
	words="水里有白纸丝。绕过心滩，墙下的木梯可以搭船。" if inside_reach else "出了纸渠。靛布、白芦花和西渡的红桩又都看得见了。"
	if fetching_shen and not inside_reach:atlas.toggle(g,self)
	g.play_foley(DIP);keep(g)

func visible_berths()->Array:
	return [3] if inside_reach else [0,1,2]

func nearby()->int:
	for i in visible_berths():
		if pos.distance_to(BERTHS[i])<51:return i
	return -1

func brake(g)->void:
	luff.clear()
	sight.grip=-1
	atlas.clear()
	post.reset_grip();course.clear();deck.cancel();sail.dragging=false;held.clear();aim=Vector2.INF;velocity=Vector2.ZERO;anchored=true;keep(g)
	words="双桨压住水。两岸的地标都静下来了。"

func land(g)->void:
	if at_gate():enter_channel(g);return
	var i:=nearby()
	if i<0:
		words="这里够不到梯脚。看晾纸架左边，木梯一直垂到水面。" if inside_reach else "离岸还有一段水。红桩、靛布或白芦花下，都有地方系船。";return
	course.clear();held.clear();aim=Vector2.INF
	var trial:bool=g.world.get("skiff_sail",false) and dock(g.world)==1 and i==2 and sail.clean_leg and sail.distance>240
	var returned:bool=tack.land(g,self,i)
	if trial:g.world["wind_to_reeds"]=true
	if i==3:g.fact("paper_channel")
	deck.detail=null
	g.world["skiff_dock"]=i;g.world.erase("skiff_afloat")
	g.play_foley(preload("res://assets/board_settle.wav"))
	g.enter(ROOMS[i],FEET[i],0)
	if returned:
		g.alert("风还往芦湾吹，船却回到南市了。阿澄把这趟记了下来。",4.)
	elif i==3 and g.greeting.reply.can_answer_father(g) or i==0 and g.greeting.reply.can_ask_shen(g):
		g.alert("",0.)
	else:
		g.alert("一路没有动桨，风把蓝帆送进了白芦花。下回告诉小满。" if trial else "系在"+str(NAMES[i])+"了。小划子留在这头。",3)

func stroke(g,power:float)->void:
	sail.clean_leg=false
	velocity=(velocity+Vector2.UP.rotated(bearing)*power).limit_length(116.0)
	anchored=false;pulse=0;oar_time=.40
	g.play_foley(DIP)

func pause(g)->void:
	# A pause freezes a committed course, including the next turn. Only
	# release live input. A saved game still reopens safely at anchor.
	atlas.clear()
	if course.tracing:course.clear()
	deck.cancel()
	sail.dragging=false
	post.reset_grip()
	held.clear()
	keep(g)
	g.screen="skiff_pause";g.focus=0

func press(g,k:Key,down:bool)->void:
	if sight.reading:
		if down:sight.key(g,self,k)
		return
	if down and k==KEY_X:sight.chart(g,self);return
	if k==KEY_TAB:
		if down:atlas.toggle(g,self)
		return
	if down and atlas.showing and k==KEY_ESCAPE:atlas.clear();return
	if down and atlas.navigate(g,self,k):return
	if down:atlas.clear()
	if k==KEY_Z and down and luff.take(g,self):return
	if k==KEY_G and down and tack.follow(g,self):return
	if k==KEY_H and post.on_water(g,self):post.key(g,self,down);return
	if k==KEY_V and down and not inside_reach:g.fieldbook.open(g);return
	if down:bird.attentive=true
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
	# Trimming changes speed. Steering by hand takes over the route.
	if not sail.raised or k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		course.clear()
		aim=Vector2.INF
	held[k]=true;words=""
	if sail.raised:anchored=false
	if k in [KEY_A,KEY_LEFT]:bearing-=.14
	elif k in [KEY_D,KEY_RIGHT]:bearing+=.14
	elif sail.raised:sail.sheet=clampf(sail.sheet+(-6 if k in [KEY_W,KEY_UP] else 6),sail.MIN_TRIM,sail.MAX_TRIM)
	elif oar_time<=0:stroke(g,64 if k in [KEY_W,KEY_UP] else -43)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if sight.reading:sight.pointer(g,self,e,p);return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and sight.DIAL.has_point(p) and not atlas.showing and sight.can_read(g,self):
		sight.chart(g,self)
		return
	if atlas.bend.pointer(self,e,p):return
	if e is InputEventMouseMotion:
		atlas.pointer=p
		if not atlas.shoal.is_finite() and not fetching_shen:atlas.focus=-1
	if e is InputEventMouseButton and e.pressed:
		bird.attentive=true
		if e.button_index==MOUSE_BUTTON_LEFT and atlas.map_click(g,self,p):return
		atlas.clear()
	var owned:bool=g.world.get("skiff_sail",false)
	if course.pointer(g,self,e,p):return
	if not sail.dragging and deck.grip==0 and post.pointer(g,self,e,p):return
	if not sail.dragging and deck.pointer(g,self,e,p):return
	if owned and sail.pointer(g,self,e,p):return
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not inside_reach and g.fieldbook.READY.has_point(p):g.fieldbook.open(g);return
	if PAUSE.has_point(p):pause(g);return
	if LAND.has_point(p):land(g);return
	if atlas.HOLD.has_point(p):brake(g);return
	if p.y>451 or p.y<55:return
	var wet_point:=deck.camera(self).affine_inverse()*p
	if sight.solved(g) and sight.can_read(g,self) and wet_point.distance_to(sight.crosspoint())<=24.:
		sight.chart(g,self)
		return
	if not deck.close and tack.hit(g,self,wet_point):return
	if not inside_reach and bird.bird_hit(wet_point):bird.look(g,self);return
	if luff.take(g,self,wet_point):return
	var site:=atlas.site_at(self,p)
	if site==atlas.PASS and at_gate():enter_channel(g);return
	head_for(atlas.target(self,site) if site>=0 else wet_point)

func head_for(target:Vector2)->void:
	luff.clear()
	if not valid_water(target,inside_reach):
		words="桨尖碰不到那块地。沿岸边的绿水划，可以靠近栈桥。";return
	course.clear();aim=target;held.clear();anchored=false;words=""

func update(g,dt:float)->void:
	if sight.reading:return
	sight.reveal=maxf(0.,sight.reveal-dt)
	deck.tick(dt)
	atlas.heading.tick(self,dt)
	reeds.advance(dt)
	var time:=minf(dt,.5)
	while time>.00001:
		var step:=minf(.025,time);time-=step
		wake.step(pos,step)
		oar_time=maxf(0,oar_time-step);pulse=minf(1,pulse+step*1.5)
		var angle:=float(held.has(KEY_D) or held.has(KEY_RIGHT))-float(held.has(KEY_A) or held.has(KEY_LEFT))
		bearing=wrapf(bearing+angle*step*1.85,-PI,PI)
		if course.pinned:
			atlas.bend.row(g,self,step)
			continue
		var power:=0.0
		if aim.is_finite():
			var distance:=pos.distance_to(aim)
			if distance<10:
				aim=course.advance()
				if not aim.is_finite():velocity=Vector2.ZERO;anchored=true
			else:
				var target_angle:=pos.direction_to(aim).angle()+PI/2
				bearing=rotate_toward(bearing,target_angle,step*2.8)
				if absf(angle_difference(bearing,target_angle))<.5:power=clampf(distance*1.55,18,64)
		elif not sail.raised:
			if held.has(KEY_W) or held.has(KEY_UP):power=64
			elif held.has(KEY_S) or held.has(KEY_DOWN):power=-43
		if sail.raised:
			var ease:=float(held.has(KEY_S) or held.has(KEY_DOWN))-float(held.has(KEY_W) or held.has(KEY_UP))
			sail.sheet=clampf(sail.sheet+ease*step*32,sail.MIN_TRIM,sail.MAX_TRIM)
		if sail.raised and not anchored:sail.drive(self,step)
		elif not sail.raised and oar_time<=0 and power!=0:stroke(g,power)
		if not anchored:
			var flow:=Reach.flow(pos) if inside_reach else (Vector2(3.6,1.8) if pos.y<275 else Vector2(1.7,.65))
			var next:=pos+(velocity+flow)*step
			if post.on_water(g,self) and post.approaching_hull(pos,next):
				course.clear();velocity=Vector2.ZERO;aim=Vector2.INF;anchored=true
				post.tell("两只船头快挨上了。绕到黄布包垂下的一边。")
			elif valid_water(next,inside_reach):
				if sail.raised:sail.distance+=pos.distance_to(next)
				var previous:=pos
				pos=next
				reeds.lift(g,self,previous)
				if sail.raised:tack.guide(g,self)
			else:
				course.clear();velocity=Vector2.ZERO;aim=Vector2.INF;anchored=true
				words="船底轻轻擦了浅滩。朝开阔的水面换个方向，再送一桨。"
			if not sail.raised:velocity*=exp(-1.32*step)
	luff.update(g,self,minf(dt,.5))
	post.tick(g,self,minf(dt,.5))
	if not inside_reach:bird.tick(g,self,minf(dt,.5))
	if (post.on_water(g,self) or not held.is_empty() or not anchored or g.world.get("skiff_afloat",{}).get("foot",pos)!=pos):
		save_time+=dt
		if save_time>=(3.0 if anchored else .8):save_time=0;keep(g)

func shore(v,g)->void:
	if g.room=="mill":Reach.ladder_on_bank(v)
	if not waiting(g.room,g.world):return
	var i:=dock(g.world)
	var p:=shore_point(g.world)
	v.draw_texture_rect(EMPTY,Rect2(p-Vector2(18,40),Vector2(36,80)),false)
	if not g.world.get("skiff_line",{}).get("off_post",false):
		v.draw_line(p-Vector2(4,32),FEET[i]+Vector2(0,3),Color("#8b7753"),2,true)
	if i==0:
		v.draw_texture_rect(preload("res://assets/red_post.webp"),Rect2(FEET[i]-Vector2(12,25),Vector2(24,30)),false)

func draw(v,g)->void:
	var frame:=deck.camera(self)
	v.draw_set_transform_matrix(frame)
	v.draw_texture_rect(Reach.PLATE if inside_reach else FORK,Rect2(0,0,960,460),false)
	if sight.reading:
		v.draw_set_transform(Vector2.ZERO)
		sight.overlay(v)
		return
	sight.glint(v,g,self,frame)
	if not inside_reach:
		bird.draw(v,frame);v.draw_set_transform_matrix(frame)
	wake.draw(v)
	reeds.draw(v,g,self,frame)
	Reach.scraps(v,frame,inside_reach,g.age)
	tack.draw(v,g,self,frame)
	post.paint(v,g,self,frame);v.draw_set_transform_matrix(frame)
	course.draw(v,pos)
	luff.draw(v,g,self)
	if aim.is_finite():
		v.draw_set_transform_matrix(frame*Transform2D(0,Vector2(1,.5),0,aim))
		v.draw_arc(Vector2.ZERO,8,0,TAU,25,Color("#c3dfc4a0"),1.6,true);v.draw_set_transform_matrix(frame)
	var dir:=Vector2.UP.rotated(bearing)
	var side:=dir.orthogonal()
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
	sprite=deck.hull_at_scale(sprite)
	v.draw_texture_rect(sprite,box,false,Color("#394f4666"))
	v.draw_set_transform_matrix(frame*Transform2D(bearing,pos))
	v.draw_texture_rect(sprite,box,false)
	if post.stage(g)=="carrying":v.draw_texture_rect(post.PACKET,Rect2(-5,-24,10,9),false)
	if g.walking_with_father():v.draw_texture_rect(FATHER,Rect2(-6,-24 if sail.raised else 14,12,17),false)
	v.draw_set_transform_matrix(frame)
	if sail.raised:sail.rig(v,g,self)
	elif deck.close:deck.draw_oars(v,self,frame)
	deck.handles(v,self,frame)
	v.draw_set_transform(Vector2.ZERO)
	var i:=nearby()
	var line:=bird.words if not inside_reach and bird.caption_time>0 else words
	var post_line:=post.hint(g,self)
	if not post_line.is_empty():line=post_line
	if at_gate():line="下游的水面重新开阔了，可以顺流回三岔水。" if inside_reach else "细纸丝从这条汊口漂出来。顺着它来的方向，还有一段水路。"
	if sight.solved(g) and sight.can_read(g,self) and sight.close_by(self) and anchored:
		line="船底下有半轮月亮。点罗盘或按 X，探手捞起来。"
	if line=="" and luff.visible(g,self):line="帆瘪了。点金色水纹或按 Z，斜着借风。"
	if line=="":line=tack.hint(g,self)
	if line=="":line=reeds.caption(g,self)
	if line=="" and sail.raised and not anchored:line=sail.advice(self)
	if line=="":line="船沿碰得到"+str(NAMES[i])+"的埠头了。" if i>=0 else ("心滩两侧都过得去。浮纸正顺着水往回走。" if inside_reach else "芦花前的汊口漂出了碎纸，水从那边来。")
	var help:="点水掌舵　右键画线　↑ ↓ 收放帆" if sail.raised else "点水划船　右键画线　← → 转头　↑ ↓ 进退"
	if tack.available(g,self):help="G 跟燕影　点水掌舵　↑ ↓ 收放帆"
	if deck.close:help="拖帆角绳结，往船尾收、往船头放　·　点水面掌舵" if sail.raised else "抓住桨叶往船尾拖，左右交替走直　·　反推可退船"
	if g.screen!="skiff_pause":
		atlas.draw(v,g,self,line,help)
		sight.badge(v,g,self)
		if sight.reveal>0.:
			var cup:Vector2=(frame*pos-Vector2(0,74)).clamp(Vector2(86,114),Vector2(874,385))
			sight.porcelain(v,cup,smoothstep(0.,.4,sight.reveal)*smoothstep(0.,.28,2.5-sight.reveal))
