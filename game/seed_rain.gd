extends RefCounted

# Coordinates on the leaf before its vertical foreshortening. The rim
# turns a sliding bead sideways, except at the lip above the stone.
const CENTER:=Vector2(416,265)
const FOLD:=Vector2(1.,.738)
const LIMIT:=223.
const LIP:=Vector2(205,85)
const STONE:=Vector2(760,384)
const BACK:=Rect2(814,16,131,36)
const BEADS:=[
	[Vector2(-133,-67),Vector2(30,-150),Vector2(78,92)],
	[Vector2(55,146),Vector2(-151,62),Vector2(104,-116)]]
const GOAL:=7
const PAGES:=["rain_by_home","rain_by_tea"]
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const RICE:=Color("#fff2cd")
const BLUE:=Color("#b2fff4")
var site:=0
var pos:=Vector2.ZERO
var speed:=Vector2.ZERO
var tilt:=Vector2.ZERO
var target:=Vector2.INF
var held:Dictionary={}
var bits:=0
var falling:=-1.
var pause:=false
var gleam:=0.
var landing:=Vector2.ZERO

func offered(g,id:String)->bool:
	var index:int=g.seeds.PLACES.find(id)
	return index>=0 and g.room=="street" and g.world.get("balsam_sown",[]).has(index) and not g.notes.has(PAGES[index])

func enter(g,id:String)->void:
	if not offered(g,id):return
	site=g.seeds.PLACES.find(id)
	pos=Vector2.ZERO;speed=Vector2.ZERO;tilt=Vector2.ZERO
	target=Vector2.INF;held.clear();pause=false
	falling=-1.;gleam=0.
	bits=int(g.world.get(PAGES[site],0))&GOAL
	g.scene_walk.stop();g.greeting.clear();g.notice_time=0.
	g.screen="seed_rain";g.renderer.queue_redraw()

func at(local:Vector2)->Vector2:
	return CENTER+local*FOLD

func release()->void:
	held.clear();target=Vector2.INF;speed=Vector2.ZERO;tilt=Vector2.ZERO

func leave(g)->void:
	release();g.screen="walk";g.chosen_spot=g.seeds.PLACES[site]
	g.renderer.queue_redraw()

func input(g,e:InputEvent)->void:
	if pause:return
	if e is InputEventKey and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if e.pressed and (k==KEY_ESCAPE or (falling>=1. and k in [KEY_ENTER,KEY_SPACE,KEY_E])):
			leave(g);return
		if e.pressed and bits==GOAL and falling<0. and k in [KEY_E,KEY_ENTER,KEY_SPACE]:
			aim(STONE);return
		if k not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_A,KEY_D]:return
		if e.pressed:held[k]=true;target=Vector2.INF
		else:held.erase(k)
	elif e is InputEventMouseButton and e.pressed:
		var point:Vector2=g.renderer.make_input_local(e).position
		if e.button_index==MOUSE_BUTTON_RIGHT or BACK.has_point(point) or falling>=1.:
			leave(g);return
		if e.button_index==MOUSE_BUTTON_LEFT:aim(point)
	elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		aim(g.renderer.make_input_local(e).position)

func aim(point:Vector2)->void:
	held.clear()
	if bits==GOAL and (point.distance_to(STONE)<85 or point.distance_to(at(LIP))<44):
		target=LIP.normalized()*(LIMIT+24.)
	else:target=((point-CENTER)/FOLD).limit_length(LIMIT-5.)

func pressed(k1:Key,k2:Key)->float:
	return 1. if held.has(k1) or held.has(k2) else 0.

func step(g,h:float,direction:Vector2)->void:
	var pull:=direction
	if target.is_finite():
		var diff:=target-pos
		# Brake into a touch point, with the same acceleration cap as a key.
		pull=(diff/44.-speed/445.).limit_length(1.)
		if diff.length()<1. and speed.length()<9.:
			speed=Vector2.ZERO;target=Vector2.INF;pull=Vector2.ZERO
	tilt=tilt.lerp(pull,1.-exp(-9.*h))
	speed+=pull*1110.*h
	speed*=exp((-4.1 if pull.length_squared()>.001 else -9.)*h)
	pos+=speed*h
	for i in 3:
		if bits&(1<<i):continue
		if pos.distance_squared_to(BEADS[site][i])<28.*28.:
			bits|=1<<i;gleam=.47
			g.world[PAGES[site]]=bits
			g.play_foley(g.garden.DROP);g.persist()
	if pos.length()<LIMIT:return
	var outward:=pos.normalized()
	pos=outward*LIMIT
	if bits==GOAL and outward.dot(LIP.normalized())>.974:
		landing=at(pos);falling=0.;release();return
	speed-=outward*maxf(0.,speed.dot(outward))*1.21

func tick(g,dt:float)->void:
	if pause or falling>=1.:return
	if falling>=0.:
		falling=minf(1.,falling+minf(dt,.12)*1.22)
		if falling>=1.:
			g.fact(PAGES[site]);g.play_foley(g.garden.DROP);g.persist()
		g.renderer.queue_redraw();return
	var direction:=Vector2(pressed(KEY_D,KEY_RIGHT)-pressed(KEY_A,KEY_LEFT),pressed(KEY_S,KEY_DOWN)-pressed(KEY_W,KEY_UP)).normalized()
	if not target.is_finite() and direction==Vector2.ZERO and gleam<=0. and speed.length_squared()<.04 and tilt.length_squared()<.00001:return
	gleam=maxf(0.,gleam-dt)
	var left:=minf(dt,.14)
	while left>.00001 and falling<0.:
		var h:=minf(left,1./120.)
		step(g,h,direction)
		left-=h
	g.renderer.queue_redraw()

func stone(v,g)->void:
	Light.wash(v,STONE+Vector2(6,12),Vector2(145,38),-.04,Color("#10170eeb"))
	v.draw_texture_rect(g.skipping.STONES[0],Rect2(STONE+Vector2(-88,-17),Vector2(179,43)),false,Color("#604831"))
	v.draw_texture_rect(g.skipping.STONES[2],Rect2(STONE+Vector2(-96,-23),Vector2(59,35)),false,Color("#888b6c"))
	v.draw_texture_rect(g.skipping.STONES[1],Rect2(STONE+Vector2(43,-19),Vector2(77,31)),false,Color("#79786d"))
	v.draw_set_transform(STONE+Vector2(16,-21),-.26)
	var face:=PackedVector2Array([Vector2(-23,13),Vector2(-20,-19),Vector2(-12,-19),Vector2(-8,-26),Vector2(12,-36),Vector2(20,-28),Vector2(25,19)])
	var uv:=PackedVector2Array()
	for spot in face:uv.append(Vector2(.42,.52)+spot*.009)
	v.draw_colored_polygon(face,Color("#51281c"))
	v.draw_set_transform(STONE+Vector2(12,-22),-.26)
	v.draw_polygon(face,PackedColorArray([Color(.84,.78,.67)]),uv,g.skipping.STONES[2])
	v.draw_polyline(face,Color("#ffcd8b8d"),1.7,true)
	v.draw_line(Vector2(7,-30),Vector2(16,10),Color("#743721bb"),3.,true)
	v.draw_line(Vector2(5,-30),Vector2(14,10),Color("#e4a262aa"),2.,true)
	v.draw_set_transform(Vector2.ZERO)
	for i in 17:
		var point:=STONE+Vector2(-58.+i*7.,2.+sin(i*7.53)*5.)
		v.draw_texture_rect(g.skipping.STONES[i%3],Rect2(point,Vector2(13.+i%7,8.+i%5)),false,Color("#80563a"))
	v.draw_texture_rect(g.skipping.STONES[0],Rect2(STONE+Vector2(-50,14),Vector2(68,16)),false,Color("#a7a18d"))

static func bead(v,p:Vector2,r:float,leaf:Texture2D=null)->void:
	Light.wash(v,p+Vector2(r*.38,r*.5),Vector2(1.6,1.16)*r,0,Color("#0e2319e5"))
	v.draw_circle(p,r,Color("#081e2bd9"),true,-1.,true)
	if leaf:
		# Magnify a small patch of the actual leaf inside each droplet.
		var circle:=PackedVector2Array()
		var coords:=PackedVector2Array()
		for j in 28:
			var off:=Vector2.from_angle(j*TAU/28.)*r
			circle.append(p+off*.94)
			coords.append((p-CENTER+Vector2(276.,200.)+off*.48)/Vector2(550.,397.))
		v.draw_polygon(circle,PackedColorArray([Color("#a1ededbe")]),coords,leaf)
	v.draw_circle(p-Vector2(.05,.09)*r,r*.91,Color("#95d6cc42"),true,-1.,true)
	Light.wash(v,p+Vector2(.35,.52)*r,Vector2(.86,.41)*r,-.45,Color("#d0fff6a6"))
	v.draw_arc(p,r*.89,.17,1.65,22,Color("#d2fff5cd"),r*.09,true)
	v.draw_arc(p,r*.97,2.68,5.82,24,Color("#f4ffc3b6"),1.,true)
	v.draw_arc(p,r*.65,3.47,4.56,16,Color("#ffffffc3"),r*.09,true)
	v.draw_circle(p+Vector2(-.37,-.48)*r,r*.18,Color("#ffffff"),true,-1.,true)
	v.draw_circle(p+Vector2(.11,-.58)*r,r*.1,Color("#edffff"),true,-1.,true)

func draw(v,g)->void:
	v.draw_texture_rect(g.lost_scoop.STONE,Rect2(0,0,960,540),false,Color("#adaa90"))
	v.draw_rect(Rect2(0,0,960,540),Color("#12262952"))
	var angle:=tilt.x*.041
	var scale_:=Vector2(1.-.035*absf(tilt.x),1.-tilt.y*.04)
	v.draw_set_transform(CENTER,angle,scale_)
	for shadow in [true,false]:
		var offset:=Vector2(12,25) if shadow else Vector2.ZERO
		v.draw_texture_rect(g.rice.LEAF,Rect2(Vector2(-276,-200)+offset,Vector2(550,397)),false,Color("#0a1e16a9") if shadow else Color.WHITE)
	v.draw_set_transform(Vector2.ZERO)
	stone(v,g)
	var count:=0
	for i in 3:
		if bits&(1<<i):count+=1
		else:bead(v,at(BEADS[site][i]),10.5,g.rice.LEAF)
	if falling<0.:
		if bits==GOAL:
			Ink.trail(v,at(LIP),STONE,true)
			Ink.ring(v,at(LIP),Ink.HONEY)
		var p:=at(pos)
		Light.wash(v,p,Vector2(48,39),0,Color("#84edff79"))
		if gleam>0.:
			v.draw_arc(p,20.+(.47-gleam)*55.,0.,TAU,42,Color(BLUE,gleam*1.6),1.6,true)
		if target.is_finite() and p.distance_to(at(target))>28.:
			var dir:=p.direction_to(at(target))
			v.draw_line(p+dir*18.,p+dir*31.,Color("#faffd7b5"),1.65,true)
		bead(v,p,14.+count*2.,g.rice.LEAF)
	elif falling<.69:
		var t:=falling/.69
		bead(v,landing.lerp(STONE,t)+Vector2(0,-95.*t*(1.-t)),20.-8.*t)
	else:
		Light.wash(v,STONE,Vector2(89,23),-.03,Color("#171914e4"))
		for i in 4:bead(v,STONE+Vector2(-49.+i*24.,4.+4.*sin(i*4.3)),3.+i%2)
	Ink.wash(v,Vector2(473,19),Vector2(236,66),.91)
	Ink.heading(v,"荷叶上的雨",Vector2(480,40),RICE)
	Ink.wash(v,Vector2(909,30),Vector2(144,57),.92)
	Ink.action(v,BACK,"Esc","收手",false,RICE)
	Ink.wash(v,Vector2(265,537),Vector2(680,86),.95)
	var title:String=g.seeds.NAMES[site]
	var hint:="点叶面，或用方向键倾斜荷叶。让大水珠碰到另外三滴雨。"
	if falling>=1.:hint="碎瓦下头的土变深了。   E   起身"
	elif falling>=0.:hint="水顺着叶尖流进石缝。"
	elif bits==GOAL:hint="沿金线送到石缝。点碎瓦，或按 E 压低叶尖。"
	v.label_text(Vector2(29,491),title,17,Ink.HONEY,true)
	v.label_text(Vector2(29,522),hint,16,RICE,true)
