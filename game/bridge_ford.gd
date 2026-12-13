extends RefCounted

const Ink:=preload("res://ford_ink.gd")
enum Touch { DRY, WAVE, SHORT, LONG }
const BLOCK:=preload("res://assets/ford_block.webp")
const PEBBLE:=preload("res://assets/ford_pebble.webp")
const RAFT:=preload("res://assets/ford_raft.webp")
const IDS:=["ford_west","ford_east"]
const WEST:=0
const RAFT_ID:=4
const EAST:=8
const POINTS:=[Vector2(526,643),Vector2(584,653),Vector2(628,621),Vector2(682,640),Vector2(756,679),Vector2(830,645),Vector2(879,620),Vector2(927,644),Vector2(977,647),Vector2(629,677),Vector2(876,677)]
const NAMES:=["西岸","岸脚石","低石","旧桥墩","竹排","旧桥墩","低石","岸脚石","东岸","青苔石","青苔石"]
const WIDTH:=[34,46,40,51,66,50,41,42,43,43,44]
const PAUSE:=Rect2(821,18,111,34)
const FLIGHT:=.48

var node:=WEST
var origin:=WEST
var target:=1
var direction:=1
var age:=0.0
const POINTER:=-1
var source:=0
var charge:=-1.0
var flight:=-1.0
var returning:=false
var start:=Vector2.ZERO
var landing:=Vector2.ZERO
var rise:=0.0
var note:=""
var splash:=Vector2.ZERO
var ripple:=1.0

func stone(i:int,t:float)->Vector2:
	var base:Vector2=POINTS[i]
	if i==RAFT_ID:return base+Vector2(sin(t*.72)*48,cos(t*.72)*4)
	return base

func swamped(i:int,t:float)->bool:
	return i in [2,6] and sin(t*1.05+i*1.6)>.82

func hit(p:Vector2,t:float)->int:
	var nearest:=-1
	var best:=INF
	for i in POINTS.size():
		var gap:=p-stone(i,t)
		var distance:=Vector2(gap.x,gap.y*1.75).length()
		if distance<WIDTH[i]*.57 and distance<best:
			nearest=i;best=distance
	return nearest

func entrance(g,p:Vector2)->String:
	if g.room!="street":return ""
	var id:=hit(p,g.age)
	if id<0:return ""
	var side:=0 if g.hero.x<748 else 1
	if id in [WEST,1]:side=0
	elif id in [EAST,7]:side=1
	return IDS[side]

func default_target()->int:
	if node==9:return 3 if direction>0 else 1
	if node==10:return 7 if direction>0 else 5
	return clampi(node+direction,WEST,EAST)

func begin(g,from:int)->void:
	if g.walking_with_father():
		g.say("爹","这些墩脚得跳。我脚上还缠着布呢，咱俩沿上面的石桥过。");return
	if g.chestnuts.carrying(g):
		g.say("阿澄","两头的菱角还在晃。我先把担子放到岸上，再下去。");return
	origin=WEST if from==0 else EAST
	node=origin;direction=1 if origin==WEST else -1;age=fposmod(g.age,180.0)
	setup(g);record(g)

func setup(g)->void:
	target=default_target();clear_jump();note="桥脚露出来了。正中的水道里，有张系着红结的竹排。"
	g.hero=stone(node,age);g.previous_hero=g.hero;g.drawn_hero=g.hero
	g.screen="ford";g.moving=false;g.scene_walk.stop()

func restore(g)->void:
	var saved:Dictionary=g.world.ford_crossing
	origin=EAST if int(saved.get("from",WEST))==EAST else WEST
	node=clampi(int(saved.get("stone",origin)),0,POINTS.size()-1)
	direction=1 if int(saved.get("direction",1))>=0 else -1
	age=float(saved.get("age",0))
	if not is_finite(age):age=0
	setup(g);g.cam=g.camera_target()

func clear_jump()->void:
	charge=-1;flight=-1;rise=0;returning=false;ripple=1

func record(g)->void:
	g.world["ford_crossing"]={"from":origin,"stone":node,"direction":direction,"age":age}
	g.persist()

func leave(g,bank:int)->void:
	var crossed:=origin!=bank
	g.world.erase("ford_crossing");clear_jump()
	if crossed:g.fact("old_ford")
	g.hero=POINTS[bank];g.previous_hero=g.hero;g.drawn_hero=g.hero
	g.screen="walk";g.chosen_spot="";g.facing=2 if bank==EAST else 1
	g.alert("脚下又是整片石板了。茶铺的檐角就在东岸。" if crossed and bank==EAST else ("过来了，西渡的红桩就在前面。" if crossed else "踏回岸上的石板。"),2.5)
	g.persist()

func pause(g)->void:
	charge=-1;g.screen="pause";g.focus=0;record(g)

func turn(g,sign_:int)->void:
	if flight>=0 or charge>=0:return
	direction=sign_;target=default_target()
	g.facing=2 if sign_>0 else 1;note=""

func choose(i:int)->void:
	if flight>=0 or i<0 or i==node:return
	target=i;direction=1 if POINTS[i].x>POINTS[node].x else -1;note=""

func reach()->float:
	return lerpf(19,91,clampf(charge/.67,0,1))

func footprint()->Vector2:
	var foot:=stone(node,age)
	return foot+foot.direction_to(stone(target,age+FLIGHT))*reach()

# Compare the ellipse and the tide at the instant the shoes land.
# A frame which straddles touchdown can finish with a very different tide.
func touch(mark:Vector2,when:float)->Touch:
	var gap:=mark-stone(target,when)
	if Vector2(gap.x,gap.y*1.55).length()>=WIDTH[target]*.43:
		var foot:=stone(node,when-FLIGHT)
		return Touch.SHORT if foot.distance_squared_to(mark)<foot.distance_squared_to(stone(target,when)) else Touch.LONG
	return Touch.WAVE if swamped(target,when) else Touch.DRY

func settle()->void:
	if charge<0:return
	charge=-1.;source=0
	note="我又站稳了，换个落脚处试试。"

func press(g,down:bool,via:int)->void:
	if flight>=0 or target==node:return
	if down:
		if charge>=0:return
		source=via;charge=0;note="";g.facing=2 if stone(target,age).x>stone(node,age).x else 1
	elif charge>=0 and via==source:
		start=stone(node,age);landing=footprint();charge=-1;flight=0
		g.play_foley(preload("res://assets/step_stone.wav"))

func key(g,k:Key,down:bool)->void:
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:press(g,down,k);return
	if not down:return
	match k:
		KEY_ESCAPE:
			if charge>=0:settle()
			else:pause(g)
		KEY_LEFT,KEY_A:turn(g,-1)
		KEY_RIGHT,KEY_D:turn(g,1)
		KEY_UP,KEY_W,KEY_DOWN,KEY_S:
			if node in [1,3] and ((node==1)==(direction>0)):choose(9 if k in [KEY_DOWN,KEY_S] else 2)
			elif node in [5,7] and ((node==5)==(direction>0)):choose(10 if k in [KEY_DOWN,KEY_S] else 6)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if charge>=0 and source==POINTER:
			var over:=hit(g.cam+p/g.zoom_factor,age)
			if over==node:settle()
			elif over>=0 and over!=target:
				choose(over)
				g.facing=2 if direction>0 else 1
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:settle();return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if PAUSE.has_point(p):
			if charge>=0:settle()
			else:pause(g)
			return
		if charge>=0:return
		if Ink.JUMP.has_point(p):press(g,true,POINTER);return
		var i:=hit(g.cam+p/g.zoom_factor,age)
		if i<0 or i==node:return
		choose(i)
	press(g,e.pressed,POINTER)

func tick(g,dt:float)->void:
	age+=dt;ripple=minf(1,ripple+dt*1.7)
	if charge>=0:charge+=dt
	if flight<0:
		g.hero=stone(node,age);return
	var progress:=flight+dt/FLIGHT
	flight=minf(1.,progress)
	g.hero=start.lerp(landing,flight);rise=sin(flight*PI)*(11 if returning else 29)
	if flight<1:return
	if returning:
		flight=-1;returning=false;rise=0;g.hero=stone(node,age);return
	var result:=touch(landing,age-(progress-1.)*FLIGHT)
	if result!=Touch.DRY:
		match result:
			Touch.WAVE:note="浪还盖着石面，等它退下或改踩高处。"
			Touch.SHORT:note="差一点。再蓄会儿力，等水纹合拢。"
			Touch.LONG:note="鞋尖越过了石面。下回早些松手。"
		splash=g.hero;ripple=0;returning=true
		start=g.hero;landing=stone(node,age);flight=0;g.play_foley(preload("res://assets/water_dip.wav"));return
	node=target;flight=-1;g.hero=stone(node,age);rise=0
	g.play_foley(preload("res://assets/board_settle.wav") if node==RAFT_ID else preload("res://assets/step_stone.wav"))
	if node in [WEST,EAST]:leave(g,node);return
	target=default_target();record(g)
	note="脚下的竹排会走。等它荡近另一头的墩脚，再起跳。" if node==RAFT_ID else ""

func ring(v,p:Vector2,r:float,color:Color)->void:
	v.draw_set_transform(p,0,Vector2(1,.49))
	v.draw_arc(Vector2.ZERO,r,0,TAU,32,color,1.5,true);v.draw_set_transform(Vector2.ZERO)

# The deck runs downstream of both piers. Physics, pointer picking,
# restored riders and the two short wakes all follow the same ellipse.
func wakes(v,foot:Vector2,t:float)->void:
	var drift:=cos(t*.72)
	var direction_:=signf(drift)
	var strength:=absf(drift)
	if strength<.09:return
	for bank in [-1.,1.]:
		var end:=foot+Vector2(-direction_*26.,bank*11.+3.)
		var wake:=PackedVector2Array()
		for i in 9:
			var u:=i/8.
			wake.append(end+Vector2(-direction_*strength*27.*u,bank*6.*sin(u*1.84)))
		v.draw_polyline(wake,Color("#faecc5",strength*.69),1.2,true)

func draw_world(v,g,view:Rect2)->void:
	var crossing:bool=g.world.has("ford_crossing")
	var t:=age if crossing else float(g.age)
	for i in POINTS.size():
		var foot:=stone(i,t)
		if not view.has_point(foot):continue
		var w:float=WIDTH[i]
		var h:=w*(.46 if i==RAFT_ID else .52)
		var covered:=swamped(i,t)
		var tex:=RAFT if i==RAFT_ID else (PEBBLE if i in [2,6,9,10] else BLOCK)
		var box:=Rect2(foot-Vector2(w*.5,h*.54),Vector2(w,h))
		v.draw_texture_rect(tex,Rect2(box.position+Vector2(3,3),box.size),false,Color("#304a4677"))
		v.draw_texture_rect(tex,box,false,Color("#95c6b3ba") if covered else Color("#edeee1"))
		if i==RAFT_ID:wakes(v,foot,t)
		if covered:
			for k in 2:
				var crest:=foot+Vector2(sin(t*4.+k)*3.,k*4.)
				v.draw_line(crest-Vector2(17.,0),crest+Vector2(16.,-1.),Color("#e1f0dba0"),1.2,true)
	if not crossing or g.screen!="ford":return
	if flight<0:Ink.spot(v,self)
	if flight>=0:ring(v,g.hero,7,Color("#3b575ca4"))
	if ripple<1:ring(v,splash,5+17*ripple,Color(.88,.95,.88,1-ripple))

func hud(v)->void:
	Ink.bank(v,self)
