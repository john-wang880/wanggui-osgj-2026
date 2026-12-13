extends RefCounted

static var PLATE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_fishing.webp")
const CARP:=preload("res://assets/quay_carp.webp")
const SPLASH:=preload("res://assets/water_dip.wav")
const FOOT:=Vector2(508,761)
const PROP:=Rect2(499,735,42,40)
const POOLS:=[Vector2(388,295),Vector2(235,323),Vector2(520,261)]
const WATER:=Rect2(87,202,570,195)
const EXIT:=Rect2(819,17,113,36)
const HAND:=Rect2(770,475,160,43)
const RELEASE:=Rect2(600,475,155,43)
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
	cast_count=0;elapsed=0;age=0;resting=false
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
	if phase==Phase.BITE:p.y+=14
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
				if age>=.85:phase=Phase.BITE;age=0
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

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:held=false;return
	if EXIT.has_point(p):key(g,KEY_ESCAPE,true);return
	if resting:resting=false;return
	if phase==Phase.LANDED:
		if RELEASE.has_point(p):put_away(g,false)
		elif HAND.has_point(p):put_away(g,true)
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

func draw(v)->void:
	v.draw_texture_rect(PLATE,Rect2(0,-40,960,960.0*PLATE.get_height()/PLATE.get_width()),false)
	if phase!=Phase.LANDED:rod(v)
	if phase in [Phase.READY,Phase.FLIGHT,Phase.WAIT,Phase.NIBBLE,Phase.BITE]:
		var eddy:=school()
		for i in 2:
			var t:=fmod(elapsed*.52+i*.5,1)
			rings(v,eddy,7+t*28,.77*(1-t))
		for i in 3:
			v.draw_circle(eddy+Vector2(i*6-7,sin(elapsed*3+i)*2),1.8,Color("#ddd8a5"),true,-1,true)
	if phase==Phase.READY:
		rings(v,aim,9,.93)
	elif phase==Phase.LANDED:
		var box:=Rect2(Vector2(507,363+sin(elapsed*4)),Vector2(85,44))
		v.draw_texture_rect(CARP,box,false,Color("#cbd5bfee"));rings(v,box.get_center()+Vector2(0,8),51,.56)
	else:
		var p:=float_at()
		if phase==Phase.FLIGHT:p=rod_tip().lerp(cast_at,age/.46)-Vector2(0,56*sin(PI*age/.46))
		var tip:=rod_tip()
		var slack:=0.0 if held else 14.0
		var middle:=(tip+p)*.5+Vector2(0,slack)
		v.draw_polyline(PackedVector2Array([tip,tip.lerp(middle,.57),middle,middle.lerp(p,.58),p]),Color("#efe5c6c9"),1.15,true)
		if phase!=Phase.BITE:
			v.draw_line(p+Vector2(0,2),p-Vector2(0,10),Color("#f4e6b6"),3.5,true)
			v.draw_line(p-Vector2(0,8),p-Vector2(0,15),Color("#a14932"),3.7,true)
		rings(v,p,6+fmod(elapsed*19,17),.65 if phase in [Phase.BITE,Phase.NIBBLE,Phase.PLAYING] else .28)
		if running():
			for i in 3:rings(v,p+Vector2(-8-i*13,3+i*2),6+i*2,.61-i*.14)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,318,62),false);v.label_text(Vector2(28,42),"西渡 · 石阶垂钓",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293f38ed"));v.center(EXIT.get_center()+Vector2(0,6),"收竿  Esc",15,v.CREAM)
	v.rect(0,450,960,90,Color("#2b4038"))
	var line:=words;var hand:="抛竿  E";var help:="点水面选落点　·　方向键移漂"
	match phase:
		Phase.FLIGHT,Phase.WAIT:line="红尖稳稳立在水上。";hand="提竿  E"
		Phase.NIBBLE:line="浮漂轻点了两下。";hand="提竿  E"
		Phase.BITE:line="红尖沉下去了！";hand="提竿  E"
		Phase.PLAYING:
			hand="按住收线  E";help="按住鼠标或 E 收线，松开就放线。"
			if strain>.70:line="竹竿弯得快贴水了，松一松！"
			elif running():line="水纹突然散开，鱼在发力。"
		Phase.LANDED:
			hand="放进鱼篓  E";help="一只篓能养一尾。"
			v.draw_rect(RELEASE,Color("#4d6051"));v.center(RELEASE.get_center()+Vector2(0,5),"放回河中  R",15,v.CREAM)
	if resting:line="竿架在石边了。点一下，接着看漂。"
	v.label_text(Vector2(28,481),line,17,v.CREAM);v.label_text(Vector2(28,516),help,14,v.DIM)
	v.draw_rect(HAND,Color("#e4ca9a"));v.center(HAND.get_center()+Vector2(0,6),hand,16,Color("#2c3b31"))
