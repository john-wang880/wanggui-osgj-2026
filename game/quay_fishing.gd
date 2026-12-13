extends RefCounted

static var PLATE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_fishing.webp")
const CARP:=preload("res://assets/quay_carp.webp")
const PLUNGE:=preload("res://assets/float_plop.wav")
const SPLASH:=preload("res://assets/water_dip.wav")
const FOOT:=Vector2(508,761)
const PROP:=Rect2(499,735,42,40)
const POOLS:=[Vector2(388,295),Vector2(235,323),Vector2(520,261)]
const WATER:=Rect2(87,202,570,195)
const EXIT:=Rect2(819,17,113,36)
const HAND:=Rect2(770,475,160,43)
const RELEASE:=Rect2(600,475,155,43)
const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const CREEL:=Rect2(891,225,66,83)
var hover:=Vector2(-1,-1)
const GRASP:=Vector2(672,237)
enum Phase { READY, FLIGHT, WAIT, NIBBLE, BITE, PLAYING, LANDED }

var phase:=Phase.READY
var cast_count:=0
var aim:=Vector2.ZERO
var cast_at:=Vector2.ZERO
var age:=0.0
var elapsed:=0.0
var progress:=0.0
var strain:=0.0
var held:=false
var resting:=false
var words:=""

func open(g)->void:
	cast_count=0;elapsed=0;age=0;resting=false;hover=Vector2(-1,-1)
	ready("石下有细碎的鱼星。把浮漂轻轻送到那圈水纹里。")
	if g.world.get("quay_carp_landed",false):
		phase=Phase.LANDED;words="鱼还养在阶边的浅水里。要让它游回去，还是带回家？"
	g.screen="quay_fishing";g.scene_walk.stop();g.moving=false

func school()->Vector2:return POOLS[cast_count%POOLS.size()]

func ready(message:String)->void:
	phase=Phase.READY;aim=school()+Vector2(34,12);cast_at=aim
	held=false;strain=0;progress=0;age=0;words=message

func retry(message:String)->void:
	cast_count+=1;ready(message)

func cast()->void:
	cast_at=aim;phase=Phase.FLIGHT;age=0;words=""

func hooked(g)->void:
	held=true;phase=Phase.PLAYING;age=0;progress=.04;strain=.12
	words="鱼一甩尾，竿梢就沉了。它歇时收线，它跑时松手。"
	g.play_foley(SPLASH)

func running()->bool:return phase==Phase.PLAYING and fmod(age,2.55)>.92 and fmod(age,2.55)<1.96

func float_at()->Vector2:
	if phase==Phase.PLAYING:
		return cast_at.lerp(GRASP+Vector2(-42,57),progress)+Vector2(sin(age*4.3)*(14 if running() else 4),sin(age*3)*2.8)
	var p:=cast_at+Vector2(sin(elapsed*1.8)*2,cos(elapsed*2.2)*2)
	if phase==Phase.NIBBLE:p.y+=3+3*sin(age*17)
	if phase==Phase.BITE:p.y+=8.+5.*smoothstep(0.,.18,age)
	return p

func land(g)->void:
	phase=Phase.LANDED;held=false;age=0;g.world["quay_carp_landed"]=true
	g.fish_pen.landed(g,cast_count%POOLS.size(),cast_at.distance_to(school()))
	g.fact("quay_carp");g.play_foley(SPLASH);g.persist()
	words="鱼尾拍着石阶边的浅水。让它游，还是装进鱼篓？"

func put_away(g,keep:bool)->void:
	if phase!=Phase.LANDED:return
	if keep and g.world.get("quay_carp_basket",false):
		words="篓里已经养着一尾。把这条放回水里吧。";return
	g.world.erase("quay_carp_landed")
	if keep:
		g.world["quay_carp_basket"]=true
		if g.world.has("west_carp_live"):g.world["west_carp_creel"]=g.world["west_carp_live"]
		else:g.world.erase("west_carp_creel")
	g.world.erase("west_carp_live")
	g.persist()
	retry("一尾银鲫养进了鱼篓。旁边的活水鱼围也能暂养。" if keep else "一松手，鱼尾一拍就回了深水。")

func tick(g,dt:float)->void:
	if resting:return
	var remaining:=minf(dt,.3)
	while remaining>.00001:
		var step:=minf(.025,remaining);remaining-=step
		elapsed+=step;age+=step
		match phase:
			Phase.FLIGHT:
				if age>=.46:
					phase=Phase.WAIT;age=0;g.play_foley(SPLASH)
			Phase.WAIT:
				if cast_at.distance_to(school())>64:
					if age>3.8:retry("这边只荡起了水波。哪处有成串的小泡，就试试哪处。")
				elif age>=1.25+cast_at.distance_to(school())*.014:
					phase=Phase.NIBBLE;age=0
			Phase.NIBBLE:
				if age>=.85:
					phase=Phase.BITE;age=0
					g.play_foley(PLUNGE)
			Phase.BITE:
				if age>=1.8:retry("浮漂又慢慢立直了。鱼已松口，再抛一次吧。")
			Phase.PLAYING:
				var dart:=running()
				strain=clampf(strain+step*((.98 if dart else .14) if held else -.91),0,1)
				progress=clampf(progress+step*((.055 if dart else .30) if held else (-.060 if dart else 0.0)),0,1)
				if strain>=.995:retry("竿梢一轻，鱼脱了。鱼挣时松一下手，再慢慢把它领回来。")
				elif progress>=.999:land(g)

func press(g)->void:
	if resting:resting=false;return
	match phase:
		Phase.READY:cast()
		Phase.FLIGHT:pass
		Phase.WAIT,Phase.NIBBLE:retry("浮漂只点了点头。等红尖整个没进水里，再提竿。")
		Phase.BITE:hooked(g)
		Phase.PLAYING:held=true
		Phase.LANDED:put_away(g,true)

func key(g,k:Key,down:bool)->void:
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:
		if down:press(g)
		else:held=false
		return
	if not down:return
	if k in [KEY_ESCAPE,KEY_Q]:held=false;resting=false;g.screen="walk";return
	if resting:resting=false;return
	if phase==Phase.LANDED and k==KEY_R:put_away(g,false);return
	if phase==Phase.READY:
		var d:=Vector2(int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A]),int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W]))
		aim=(aim+d*21).clamp(WATER.position,WATER.end)

func shallows()->Rect2:
	return Rect2(Vector2(507,363+sin(elapsed*4)),Vector2(85,44))

func free_at(p:Vector2)->bool:
	return RELEASE.has_point(p) or shallows().expand(shallows().get_center()-Vector2(0,29)).grow(15).has_point(p)

func keep_at(p:Vector2)->bool:
	return HAND.has_point(p) or CREEL.grow_individual(0.,18.,0.,0.).has_point(p)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:held=false;return
	if EXIT.has_point(p):key(g,KEY_ESCAPE,true);return
	if resting:resting=false;return
	if phase==Phase.LANDED:
		if free_at(p):put_away(g,false)
		elif keep_at(p):put_away(g,true)
		return
	if HAND.has_point(p):press(g)
	elif WATER.has_point(p):
		if phase==Phase.READY:aim=p
		press(g)

func rest()->void:
	held=false;resting=true

static func prop(v)->void:
	var grip:=FOOT+Vector2(1,5)
	var tip:=grip+Vector2(22,-30)
	v.draw_line(grip,tip,Color("#50452c"),3.4,true)
	v.draw_line(grip,tip,Color("#d3b475"),1.6,true)
	for i in 4:
		var joint:=grip.lerp(tip,.14+i*.22)
		v.draw_line(joint,joint+Vector2(1.2,-1.7),Color("#62472c"),2.3,true)
	var bob:=grip+Vector2(28,-3)
	v.draw_line(tip,bob,Color("#eee4c4bb"),1.2,true)
	v.draw_circle(bob,2.5,Color("#a9371c"),true,-1.,true)
	v.draw_circle(bob-Vector2(.5,1.4),1.6,Color("#ffdd91"),true,-1.,true)

func rod_tip()->Vector2:
	var bend:=0.0
	if phase==Phase.PLAYING:bend=strain*66+(8*sin(age*11) if running() else 0.0)
	elif phase==Phase.FLIGHT:bend=-sin(minf(1,age/.46)*PI)*26
	return GRASP+Vector2(-200,-71+bend)

func rod(v)->void:
	var tip:=rod_tip()
	var control:=GRASP+Vector2(-126,-95)
	var last:=GRASP+Vector2(12,8)
	for i in range(1,19):
		var t:=i/18.0
		var here:=GRASP.bezier_interpolate(GRASP+Vector2(-53,-28),control,tip,t)
		v.draw_line(last,here,Color("#4d4635"),lerpf(5,1.7,t),true)
		v.draw_line(last-Vector2(0,.8),here-Vector2(0,.8),Color("#cfad6f"),lerpf(3,1,t),true)
		last=here

func rings(v,p:Vector2,r:float,alpha:float)->void:
	v.draw_set_transform(p,0,Vector2(1,.34))
	v.draw_arc(Vector2.ZERO,r,0,TAU,42,Color(.92,.90,.67,alpha),1.6,true)
	v.draw_set_transform(Vector2.ZERO)

func red_tip(v,p:Vector2)->void:
	var tilt:float=.2*sin(age*17) if phase==Phase.NIBBLE else .045*sin(elapsed*5.)
	v.draw_set_transform(p,tilt)
	v.draw_line(Vector2(0,3),Vector2(0,10),Color("#9c482979"),3.3,true)
	v.draw_line(Vector2(0,2),Vector2(0,-19),Color("#183639c9"),5.4,true)
	v.draw_line(Vector2(0,1),Vector2(0,-18),Color("#ffe3a2"),3.5,true)
	v.draw_line(Vector2(0,-10),Vector2(0,-19),Color("#c43417"),4.1,true)
	v.draw_line(Vector2(-.9,-11),Vector2(-.9,-17),Color("#ff9860"),1.1,true)
	v.draw_circle(Vector2(0,-6),3.4,Color("#683e20"),true,-1.,true)
	v.draw_circle(Vector2(-.4,-6.8),2.7,Color("#ffdf94"),true,-1.,true)
	v.draw_set_transform(Vector2.ZERO)

func plunge(v,p:Vector2)->void:
	for i in 3:
		var t:float=(age-i*.16)/1.4
		if t<0. or t>=1.:continue
		var radius:=10.+74.*sqrt(t)
		var shine:=(1.-t)*(1.-t)
		rings(v,p,radius,shine*.93)
		v.draw_set_transform(p,0,Vector2(1,.34))
		v.draw_arc(Vector2.ZERO,radius+3,.28,2.46,32,Color("#fffdec")*Color(1.,1.,1.,shine),2.6,true)
		v.draw_set_transform(Vector2.ZERO)
	if age>.53:return
	for i in 9:
		var t:=age/(.32+.07*(i%4))
		if t>=1.:continue
		var offset:=Vector2(cos(i*2.4)*(8.+23.*t),sin(i*2.4)*8.-(21.+i%3*8.)*4.*t*(1.-t))
		var at:=p+offset
		v.draw_line(at,at+Vector2(-offset.x*.067,3.-5.*t),Color("#fffae4"),1.85,true)

func draw(v)->void:
	var water:=PLATE
	v.draw_texture_rect_region(water,Rect2(0,-40,960,450),Rect2(0,0,1440,675))
	v.draw_texture_rect_region(water,Rect2(0,410,960,130),Rect2(0,675,1440,135))
	if phase!=Phase.LANDED:rod(v)
	if phase in [Phase.READY,Phase.FLIGHT,Phase.WAIT]:
		var eddy:=school()
		for i in 2:
			var t:=fmod(elapsed*.52+i*.5,1)
			rings(v,eddy,7+t*28,.77*(1-t))
		for i in 3:
			v.draw_circle(eddy+Vector2(i*6-7,sin(elapsed*3+i)*2),1.8,Color("#ddd8a5"),true,-1,true)
	if phase==Phase.READY:
		rings(v,aim,9,.93)
	elif phase==Phase.LANDED:
		var box:=shallows()
		v.draw_texture_rect(CARP,box,false,Color("#e3eddeef"))
		rings(v,box.get_center()+Vector2(0,8),51,.56)
	else:
		var p:=float_at()
		if phase==Phase.FLIGHT:p=rod_tip().lerp(cast_at,age/.46)-Vector2(0,56*sin(PI*age/.46))
		var tip:=rod_tip()
		var slack:=0.0 if held else 14.0
		var middle:=(tip+p)*.5+Vector2(0,slack)
		v.draw_polyline(PackedVector2Array([tip,tip.lerp(middle,.57),middle,middle.lerp(p,.58),p]),Color("#efe5c6c9"),1.15,true)
		if phase==Phase.BITE:plunge(v,p)
		else:
			red_tip(v,p)
			rings(v,p,6+fmod(elapsed*19,17),.65 if phase in [Phase.NIBBLE,Phase.PLAYING] else .28)
		if running():
			for i in 3:rings(v,p+Vector2(-8-i*13,3+i*2),6+i*2,.61-i*.14)
	Quay.mist(v)
	Quay.heading(v,"西渡 · 石阶垂钓",EXIT,"收竿",hover)
	guide(v)

func guide(v)->void:
	var line:=words
	var hand:="抛竿"
	var help:="点水面抛竿　　方向键移漂"
	var tint:=Quay.PAPER
	var full:bool=phase==Phase.LANDED and v.g.world.get("quay_carp_basket",false)
	match phase:
		Phase.FLIGHT,Phase.WAIT:
			line="红尖稳稳立在水上。";hand="提竿";help="等红尖整个沉下去再提。"
		Phase.NIBBLE:
			line="浮漂轻点了两下。";hand="提竿";help="先别急，红尖还在水面上。"
		Phase.BITE:
			line="红尖沉下去了！";hand="提竿";help="点水面或按 E 提竿";tint=Quay.GOLD
		Phase.PLAYING:
			hand="按住收线";help="握住鼠标左键或 E 收线，松开就放线。"
			if strain>.70:line="竹竿弯得快贴水了，松一松！";tint=Quay.GOLD
			elif running():line="水纹突然散开，鱼在发力。"
		Phase.LANDED:
			hand="放进鱼篓";help="点鱼放回河里，点竹篓把它带走。"
			if full:
				line="篓里已经养着一尾。把这条放回水里吧。"
				hand="鱼篓已满";help="点鱼放回河里　　Esc 暂养在浅水边"
			if not resting:
				var release:=free_at(hover)
				var basket:=keep_at(hover)
				var fish:=shallows().get_center()-Vector2(0,29)
				var lid:=CREEL.get_center()-Vector2(0,44)
				for point in ([fish] if full else [fish,lid]):
					var glow:bool=release if point==fish else basket
					if glow:Ink.ring(v,point,Quay.CREAM)
					Ink.drop(v,point,Quay.NIGHT,7.)
					Ink.drop(v,point,Quay.GOLD if glow else Quay.PAPER,5.)
				Ink.wash(v,Vector2(769,499),Vector2(230,66),.84)
				Ink.action(v,RELEASE,"R","放回河中",release,Quay.BLUE)
	if resting:
		Quay.caption(v,"竿架在石边了。","点一下或按 E，接着看漂。",Quay.PAPER,Quay.BLUE)
		return
	Quay.caption(v,line,help,tint,Color("#c3e4d9"),535. if phase==Phase.LANDED else 690.)
	if phase!=Phase.LANDED:Ink.wash(v,HAND.get_center(),Vector2(154,65),.84)
	if full:
		v.center(HAND.get_center()+Vector2(0,5),hand,16,Color("#b4c5bc"),true)
	else:
		Ink.action(v,HAND,"E",hand,keep_at(hover) if phase==Phase.LANDED else HAND.has_point(hover),Quay.GOLD)
