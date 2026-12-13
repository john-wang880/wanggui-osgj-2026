extends RefCounted

static var WATER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/live_fish_pen.webp")
const FISH := preload("res://assets/carp_overhead.webp")
const CREEL := preload("res://assets/quay_fish_creel.webp")
const Sight:=preload("res://pen_sight.gd")
const SPLASH := preload("res://assets/water_dip.wav")
const ID := "west_fish_pen"
const FOOT := Vector2(495,787)
# The spot stays on the steps. Put the clickable net on open water,
# clear of the canopy and south of the ford.
const REEDS:=preload("res://assets/pen_reeds.svg")
const PROP := Rect2(724,731,128,70)
const BANK := Rect2(0,339,98,92)
const DISH := Rect2(0,438,69,48)
const EXIT := Rect2(851,13,93,32)
const HINGE := Vector2(834,464)
const PIN := Vector2(890,406)
const MOUTH := Vector2(865,441)
const OUTLET := Vector2(935,435)
const NAMES := ["浅金尾","青背","银脊"]
const TINT := [Color("#ebd59f"),Color("#a4c1a5"),Color("#e5e8d5")]
const SHELF := [Vector2(246,401),Vector2(160,354),Vector2(90,310),Vector2(61,270),Vector2(124,144),Vector2(320,67),Vector2(807,80),Vector2(896,169),Vector2(895,335),Vector2(854,416),Vector2(782,474),Vector2(441,465)]
const SWIMS := [Vector2(334,276),Vector2(522,185),Vector2(671,312)]

var swimmers:Array[Dictionary]=[]
var trail:=preload("res://fish_trail.gd").new()
var age:=0.
var grain:=Vector2.INF
var eater:=-1
var target:=Vector2(546,272)
var finger:=Vector2.ZERO
var hand:=""
var tapped:=false
var start:=Vector2.ZERO
var gate_open:=false
var rest:=false
var key_aim:=false
var ripple:=Vector2.ZERO
var ripple_age:=2.
var words:=""

static func profile(g,pool:int,offset:float)->Dictionary:
	var id:=int(g.world.get("west_carp_count",0))+1
	return {"id":id,"kind":posmod(id+pool-1,3),"size":86+posmod(id*23+roundi(offset),40)}

static func landed(g,pool:int,offset:float)->void:
	var fish:=profile(g,pool,offset)
	g.world["west_carp_count"]=fish.id
	g.world["west_carp_live"]=fish

static func basket(g)->Dictionary:
	return g.world.get("west_carp_creel",{"id":0,"kind":2,"size":99})

static func residents(g)->Array:return g.world.get("west_pen_fish",[])

func spawn_fish(f:Dictionary,at:Vector2)->void:
	swimmers.append({"fish":f,"at":at,"angle":0.0,"speed":0.0,"home":SWIMS[swimmers.size()%3]})

func open(g)->void:
	trail.last={};trail.time=-1.
	swimmers.clear();grain=Vector2.INF;eater=-1;age=0;ripple_age=2
	clear_hand();finger=Vector2.INF;gate_open=false;rest=false;key_aim=false;target=Vector2(546,272)
	for f in residents(g):spawn_fish(f,SWIMS[swimmers.size()%3])
	words="水从竹网眼里过。低阶旁有手竿，可以把钓来的鱼暂养在这里。"
	if g.world.get("quay_carp_basket",false):words="把鱼篓提到水上，歪一歪篓口，让它自己游出来。"
	elif not swimmers.is_empty():words="石阶上的碟里还有米。捻几粒，看看哪一尾先游过来。"
	g.scene_walk.stop();g.moving=false;g.screen="live_fish_pen"

func wet(at:Vector2)->bool:return Geometry2D.is_point_in_polygon(at,PackedVector2Array(SHELF))
func outside(at:Vector2)->bool:return at.x>909 and at.y>390 and at.y<484

func tip(g,at:Vector2)->void:
	if not g.world.get("quay_carp_basket",false):words="鱼篓还空着。阶边的手竿正好可以借来试试。";return
	if swimmers.size()>=3:words="三尾都在围里。要腾地方，可以开竹门，引一尾回河。";return
	if not wet(at):words="这边是石岸。让篓口挨到围里的水再斜过来。";return
	var one:=basket(g).duplicate()
	if int(one.id)==0:
		one.id=int(g.world.get("west_carp_count",0))+1
		g.world["west_carp_count"]=one.id
	var stock:=residents(g).duplicate()
	stock.append(one);g.world["west_pen_fish"]=stock
	g.world.erase("quay_carp_basket");g.world.erase("west_carp_creel")
	if g.active=="carp":g.active="hands"
	spawn_fish(one,at);ripple=at;ripple_age=0.;g.play_foley(SPLASH)
	words="%s从篓口滑进了水里。石阶的小碟里有米，可以捻几粒给它。"%NAMES[int(one.kind)]
	g.fact("west_pen_stock");g.persist()

# A pinch picks exactly one resident, even when two backs overlap.
func nearest(at:Vector2)->Dictionary:
	var best:=INF
	var chosen:Dictionary={}
	for s in swimmers:
		var d:float=at.distance_squared_to(s.at)
		if d<best:
			best=d
			chosen=s
	return chosen

func preview_at()->Vector2:
	if rest or swimmers.is_empty():return Vector2.INF
	var at:=Vector2.INF
	if hand=="rice":at=finger
	elif key_aim and hand=="":at=target
	if at.is_finite() and (wet(at) or outside(at)):return at
	return Vector2.INF

func scatter(g,at:Vector2)->void:
	if not wet(at) and not outside(at):words="米还在手心。朝水里撒。";return
	grain=at
	key_aim=false
	var fish:=nearest(at)
	eater=-1 if fish.is_empty() else int(fish.fish.id)
	ripple=at;ripple_age=0.
	words="米落在水上，水纹散开了。"
	if swimmers.is_empty():words="米粒静静漂在水上。围里还没有鱼。"
	elif outside(at) and not gate_open:words="米落在网外。竹门还拦着里面的鱼。"
	g.play_foley(SPLASH)

func toggle_gate()->void:
	gate_open=not gate_open
	words="竹门掀起来了。想送哪一尾回河，就先用米把它引到门边，再向网外撒。" if gate_open else "把红绳挂回桩头。竹门合上了。"

func clear_hand()->void:
	hand="";tapped=false

func rest_hand()->void:
	clear_hand();rest=true

func at_gate(p:Vector2)->bool:
	return p.distance_to(PIN)<34 or p.distance_to(MOUTH)<28

func drop(g,p:Vector2)->void:
	var held:=hand
	clear_hand()
	if held=="creel":tip(g,p)
	elif held=="rice":scatter(g,p)

func leave(g)->void:
	clear_hand();g.chosen_spot="";g.screen="walk"

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		finger=p;return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=p
	if e.pressed:
		key_aim=false
		if EXIT.has_point(p):leave(g);return
		if rest:
			rest=false
			if not DISH.has_point(p) and not BANK.has_point(p):return
		if tapped:
			if (hand=="rice" and DISH.has_point(p)) or (hand=="creel" and BANK.has_point(p)):
				clear_hand()
			else:drop(g,p)
			return
		if trail.offered(g) and (trail.TRACK.has_point(p) or outside(p)):
			trail.begin(g,self)
			return
		if Sight.LATCH.has_point(p):toggle_gate();return
		if Sight.SERVE.has_point(p):
			if g.world.get("quay_carp_basket",false):tip(g,target)
			else:scatter(g,target)
			return
		start=p
		if BANK.has_point(p) and g.world.get("quay_carp_basket",false):hand="creel"
		elif DISH.has_point(p):hand="rice"
		elif at_gate(p):toggle_gate()
		elif wet(p) or outside(p):
			var closest:=48.
			for s in swimmers:
				var d:float=p.distance_to(s.at)
				if d<closest:
					closest=d;words="是%s。它侧过身，又在石级下打了个转。"%NAMES[int(s.fish.kind)]
	elif not hand.is_empty():
		if p.distance_to(start)<=6.:tapped=true
		else:drop(g,p)

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	rest=false;clear_hand();finger=Vector2.INF
	match k:
		KEY_T:trail.begin(g,self)
		KEY_1:tip(g,target)
		KEY_F,KEY_SPACE:scatter(g,target)
		KEY_R:toggle_gate()
		KEY_A,KEY_LEFT:target.x-=31.;key_aim=true
		KEY_D,KEY_RIGHT:target.x+=31.;key_aim=true
		KEY_W,KEY_UP:target.y-=25.;key_aim=true
		KEY_S,KEY_DOWN:target.y+=25.;key_aim=true
	target=target.clamp(Vector2(28,76),Vector2(938,466))

func return_fish(g,s:Dictionary)->void:
	var stock:=residents(g).duplicate()
	var id:=int(s.fish.id)
	for i in stock.size():
		if int(stock[i].id)==id:stock.remove_at(i);break
	g.world["west_pen_fish"]=stock
	trail.last=s.fish.duplicate()
	words="%s从掀起的网门钻了出去，尾巴闪了最后一下。"%NAMES[int(s.fish.kind)]
	g.fact("west_pen_river");g.play_foley(SPLASH);g.persist()

func tick(g,dt:float)->void:
	if rest:return
	var t:=minf(dt,.2)
	age+=t;ripple_age+=t
	for i in range(swimmers.size()-1,-1,-1):
		var s:Dictionary=swimmers[i];var id:=int(s.fish.id)
		var seeking:bool=grain.is_finite() and eater==id
		var returning:=seeking and outside(grain)
		var at:Vector2=s.at;var home:Vector2=s.home
		var goal:=home+Vector2(cos(age*.46+id)*91,sin(age*.68+id)*38)
		if seeking:
			goal=grain
			if returning and (not gate_open or at.distance_to(MOUTH)>28 and at.x<MOUTH.x):goal=MOUTH-Vector2(9,7) if not gate_open else MOUTH
		var distance:=at.distance_to(goal)
		var speed:=minf(119. if seeking else 48.,distance*2.9)
		if distance>1.:
			s.angle=lerp_angle(float(s.angle),at.direction_to(goal).angle(),1.-exp(-4.6*t))
			s.at=at.move_toward(goal,t*speed)
		s.speed=speed
		if not seeking or Vector2(s.at).distance_to(grain)>10.:continue
		ripple=grain;ripple_age=0.;grain=Vector2.INF;eater=-1;key_aim=false
		if returning and gate_open:
			return_fish(g,s);swimmers.remove_at(i)
		else:
			words="%s贴上来，啄走了最后一粒米。"%NAMES[int(s.fish.kind)]
			if not g.notes.has("west_pen_feed"):g.fact("west_pen_feed");g.persist()

static func prop(v)->void:
	v.draw_texture_rect(REEDS,PROP,false)

func fish_art(v,s:Dictionary,clock:=age,immersion:=0.)->void:
	var f:Dictionary=s.fish;var length:=float(f.size);var h:=length*FISH.get_height()/FISH.get_width()
	var at:Vector2=s.at;var angle:=float(s.angle)+PI
	var wobble:float=clock*(3.8+s.speed*.022)+int(f.id)
	var tint:Color=TINT[int(f.kind)]
	if immersion>0.:
		tint=tint.lerp(Color("#52786152"),immersion)
		h*=1.-immersion*.24
	v.draw_set_transform(at+Vector2(4,7),angle)
	v.draw_texture_rect(FISH,Rect2(-length*.49,-h*.47,length*.98,h*.95),false,Color("#183c393a"))
	v.draw_set_transform(at,angle)
	var top:=Vector2(-length*.5,-h*.5)
	var bottom:=Vector2(-length*.5,h*.5)
	for n in 10:
		var u:float=(n+1)/10.;var bend:=sin(wobble-u*3.4)*u*u*length*.067
		var a:=Vector2(length*(u-.5),-h*.5+bend);var b:=a+Vector2(0,h)
		v.draw_polygon(PackedVector2Array([top,a,b,bottom]),PackedColorArray([tint]),PackedVector2Array([Vector2(u-.1,0),Vector2(u,0),Vector2(u,1),Vector2(u-.1,1)]),FISH)
		top=a;bottom=b
	match int(f.kind):
		1:
			for mark in [-.17,-.07,.02]:
				var x:float=length*mark
				v.draw_polyline(PackedVector2Array([Vector2(x-2,-h*.21),Vector2(x+1,-h*.04),Vector2(x,h*.14)]),Color("#273c35a3")*Color(1.,1.,1.,1.-immersion),2.,true)
		2:
			v.draw_polyline(PackedVector2Array([Vector2(-length*.26,.3),Vector2(-length*.09,-1.4),Vector2(length*.09,-.6)]),Color("#e5e6c7bd")*Color(1.,1.,1.,1.-immersion),2.4,true)
	v.draw_set_transform(Vector2.ZERO)

func rice(v,p:Vector2)->void:
	for d in [Vector2(0,1),Vector2(6,-4),Vector2(-5,3),Vector2(3,4),Vector2(-2,-5)]:
		v.draw_line(p+d,p+d+Vector2(2,-.5),Color("#f5d58e"),2.2,true)

func opened_water(v)->void:
	# Lift the visible mesh panel away from its two permanent posts.
	var offsets:=[Vector2(-12,-8),Vector2(-3,-2),Vector2(17,27),Vector2(27,45)]
	var widths:=[0.,.11,.87,1.]
	for row in 3:
		for col in 3:
			var quad:=PackedVector2Array()
			var tex:=PackedVector2Array()
			var colors:=PackedColorArray()
			for corner in [Vector2i(col,row),Vector2i(col+1,row),Vector2i(col+1,row+1),Vector2i(col,row+1)]:
				var p:Vector2=HINGE.lerp(PIN,widths[corner.x])+offsets[corner.y]
				quad.append(p);tex.append((p+Vector2(-103,-31))/Vector2(960,540))
				colors.append(Color(1,1,1,1 if corner.x in [1,2] and corner.y in [1,2] else 0))
			v.draw_polygon(quad,colors,tex,WATER)

func draw(v,g)->void:
	v.draw_texture_rect(WATER,Rect2(0,0,960,540),false)
	if gate_open:opened_water(v)
	for s in swimmers:
		fish_art(v,s)
		if int(s.fish.id)==eater and s.speed>32.:Sight.wake(v,s,age)
	if ripple_age<1.5:g.fishing.rings(v,ripple,4.+ripple_age*27.,.7*(1.-ripple_age/1.5))
	if grain.is_finite():rice(v,grain+Vector2(0,sin(age*2)))
	var free:=HINGE+Vector2(-42,-50) if gate_open else PIN
	if gate_open:
		for j in 12:
			var a:=HINGE.lerp(free,j/12.)
			v.draw_line(a,a+Vector2(5,8),Color("#716b42b5"),1.4,true)
	v.draw_line(HINGE,free,Color("#514526"),5,true);v.draw_line(HINGE-Vector2(1,1),free-Vector2(1,1),Color("#c8b47f"),2.3,true)
	v.draw_polyline(PackedVector2Array([free,free+Vector2(-3,6),PIN+Vector2(1,-5)]),Color("#973b2e"),2.6,true)
	v.draw_circle(PIN,4.2,Color("#ae503e"),true,-1,true)
	if g.world.get("quay_carp_basket",false):
		var box:=Rect2(finger-Vector2(40,34),BANK.size) if hand=="creel" else BANK
		v.draw_texture_rect(CREEL,box,false)
	if hand=="rice":rice(v,finger)
	if key_aim:g.fishing.rings(v,target,13,.93)
	Sight.show(v,g,self)
