extends RefCounted

static var PLATE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_fishing.webp")
const CARP:=preload("res://assets/quay_carp.webp")
const Tug:=preload("res://reed_tug.gd")
const PLUNGE:=preload("res://assets/float_plop.wav")
const SPLASH:=preload("res://assets/water_dip.wav")
const FOOT:=Vector2(508,761)
const PROP:=Rect2(499,735,42,40)
const POOLS:=[Vector2(388,295),Vector2(235,323),Vector2(520,261)]
const WATER:=Rect2(87,202,570,195)
const EXIT:=Rect2(819,17,113,36)
const HAND:=Rect2(770,475,160,43)
const TAKING_HOME:=Rect2(596,475,170,43)
const RELEASE:=Rect2(600,475,155,43)
const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const CREEL:=Rect2(891,225,66,83)
const LID_AREA:=Rect2(CREEL.position-Vector2(0,18),CREEL.size+Vector2(0,18))
var hover:=Vector2(-1,-1)
const GRASP:=Vector2(672,237)
enum Phase { READY, FLIGHT, WAIT, NIBBLE, BITE, PLAYING, LANDED }

var trip:=preload("res://creel_trip.gd").new()
var fork:=preload("res://rod_rest.gd").new()
var print_page:=preload("res://carp_print.gd").new()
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
const SWITCH:=19.
var on_line:=false
var edge:=0.
var hooked_fish:Dictionary={}
var beat:=0.
var words:=""

func open(g)->void:
	fork.up=false
	cast_count=0;elapsed=0;age=0;resting=false;hover=Vector2(-1,-1)
	ready("石下有细碎的鱼星。把浮漂轻轻送到那圈水纹里。")
	if g.world.get("quay_carp_landed",false):
		phase=Phase.LANDED;words="鱼还养在阶边的浅水里。要让它游回去，还是带回家？"
	g.screen="quay_fishing";g.scene_walk.stop();g.moving=false

func school()->Vector2:return POOLS[cast_count%POOLS.size()]

func ready(message:String)->void:
	trip.clear()
	print_page.reset()
	phase=Phase.READY;aim=school()+Vector2(34,12);cast_at=aim
	held=false;on_line=false;strain=0;progress=0;age=0;words=message
	hooked_fish={}

func retry(message:String)->void:
	cast_count+=1;ready(message)

func cast()->void:
	cast_at=aim;phase=Phase.FLIGHT;age=0;words=""

func hooked(g)->void:
	held=true;phase=Phase.PLAYING;age=0;progress=.04;strain=.12
	beat=0.
	hooked_fish=g.fish_pen.profile(g,cast_count%POOLS.size(),cast_at.distance_to(school()))
	words="鱼一甩尾，竿梢就沉了。它歇时收线，它跑时松手。"
	g.play_foley(SPLASH)

func running()->bool:return phase==Phase.PLAYING and fmod(age,Tug.CYCLE)>Tug.DART and fmod(age,Tug.CYCLE)<Tug.EASE

func about_to_run()->bool:
	return phase==Phase.PLAYING and fmod(age,Tug.CYCLE)>=Tug.GATHER and fmod(age,Tug.CYCLE)<=Tug.DART

func pay_out(x:float)->void:
	# Measure from the last turning point rather than the initial press.
	# A player can repeat short sweeps anywhere along the bank.
	if held:
		edge=maxf(x,edge)
		if edge-x>=SWITCH:
			held=false;edge=x
	else:
		edge=minf(x,edge)
		if x-edge>=SWITCH:
			held=true;edge=x

func turn_out()->float:
	var t:=fmod(age,Tug.CYCLE)
	return smoothstep(Tug.GATHER+.1,1.07,t)*(1.-smoothstep(1.74,2.05,t))

func fish_below(v,p:Vector2)->void:
	# The line follows the mouth as the fish swings around. Keep the
	# same markings and length that will be visible in the holding pen.
	var turn:=turn_out()
	var bearing:float=-turn*PI+.14*sin(age*4.)
	var size_:float=float(hooked_fish.size)*.69
	var middle:=p-Vector2(cos(bearing),.63*sin(bearing))*size_*.44+Vector2(0,6)
	var fish:=hooked_fish.duplicate()
	fish.size=size_
	v.g.fish_pen.fish_art(v,{"at":middle,"angle":bearing,"speed":73.,"fish":fish},beat,.73-.24*turn)
	if running():
		for i in 3:
			rings(v,middle+Vector2((i+1)*12,i*3.),6+i*2,.62-i*.14)

func float_at()->Vector2:
	if phase==Phase.PLAYING:
		var turn:=turn_out()
		return cast_at.lerp(GRASP+Vector2(-42,57),progress)+Vector2(sin(age*4.3)*(4.+turn*9.)-turn*43.,sin(age*3)*2.8-turn*8.)
	var p:=cast_at+Vector2(sin(elapsed*1.8)*2,cos(elapsed*2.2)*2)
	if phase==Phase.NIBBLE:p.y+=3+3*sin(age*17)
	if phase==Phase.BITE:p.y+=8.+5.*smoothstep(0.,.18,age)
	return p

func land(g)->void:
	phase=Phase.LANDED;held=false;on_line=false;age=0;g.world["quay_carp_landed"]=true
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
	if resting or print_page.active:return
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
				if Tug.crossed(age,step):g.play_foley(Tug.TUG)
				var dart:=running()
				var pulling:=held and not fork.yields_to_fish(self)
				beat+=step*(3.6 if dart else (2.3 if about_to_run() else 1.))
				strain=clampf(strain+step*((.98 if dart else .14) if pulling else -.91),0,1)
				progress=clampf(progress+step*((.055 if dart else .30) if pulling else (-.060 if dart else 0.0)),0,1)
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

# Only offer the route with a free pair of hands and an empty steamer.
func can_cook(g)->bool:
	if phase!=Phase.READY or resting or print_page.active:return false
	if g.room!="street" or not g.local_spots.has("home") or not g.world.get("quay_carp_basket",false):return false
	if g.world.has("carp_steaming") or not g.steamer.available(g.world):return false
	if g.mother_walk.location!="" or not g.world.get("mother_walk",{}).is_empty():return false
	return not (g.punt.aboard(g) or g.walking_with_father() or g.chestnuts.carrying(g))

func bring_home(g)->void:
	if not can_cook(g):return
	g.screen="walk"
	g.greeting.clear()
	g.scene_walk.carry_to(g,"home",g.Story.ITEMS.carp)

func carried_creel(view,g)->void:
	var side:float=-1. if g.facing==1 else 1.
	var hand:Vector2=(g.hero-g.cam+Vector2(side*16.,-39.))*g.zoom_factor
	var sway:=sin((g.hero.x+g.hero.y)*.098)
	var basket:Vector2=hand+Vector2(side*3.+sway*2.,18.+sway*sway)*g.zoom_factor
	for offset in [-10.,10.]:
		var knot:Vector2=basket+Vector2(offset,-5.)*g.zoom_factor
		view.draw_line(hand,knot,Color("#4a2919"),2.4*g.zoom_factor,true)
		view.draw_line(hand,knot,Color("#d1a15c"),1.*g.zoom_factor,true)
	g.pocket.symbol(view,g.Story.ITEMS.carp,basket,Vector2(31,30)*g.zoom_factor)

func key(g,k:Key,down:bool)->void:
	if down:trip.clear()
	if print_page.active:
		if down:print_page.key(g,k)
		return
	if down and k==KEY_B and not resting and phase==Phase.READY:
		print_page.browse(g);return
	if down and k==KEY_B and not resting and phase==Phase.LANDED:
		print_page.open(g);return
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:
		on_line=false
		if down:press(g)
		else:held=false
		return
	if not down:return
	if k in [KEY_ESCAPE,KEY_Q]:held=false;on_line=false;resting=false;g.screen="walk";return
	if resting:resting=false;return
	if phase==Phase.READY and k==KEY_F:fork.toggle(g,self);return
	if k==KEY_T:bring_home(g);return
	if k==KEY_V:trip.visit(g,self);return
	if phase==Phase.LANDED and k==KEY_R:put_away(g,false);return
	if phase==Phase.READY:
		var d:=Vector2(int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A]),int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W]))
		aim=(aim+d*21).clamp(WATER.position,WATER.end)

func shallows()->Rect2:
	return Rect2(Vector2(507,363+sin(elapsed*4)),Vector2(85,44))

func free_at(p:Vector2)->bool:
	return RELEASE.has_point(p) or shallows().expand(shallows().get_center()-Vector2(0,29)).grow(15).has_point(p)

func keep_at(p:Vector2)->bool:
	return HAND.has_point(p) or LID_AREA.has_point(p)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if print_page.active:print_page.pointer(g,e,p);return
	if e is InputEventMouseMotion and trip.start.is_finite():trip.follow(p);return
	if e is InputEventMouseMotion and on_line:
		pay_out(p.x)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		held=false;on_line=false
		trip.release(g,self,p);return
	if EXIT.has_point(p):key(g,KEY_ESCAPE,true);return
	if resting:resting=false;return
	if phase==Phase.READY and fork.hot(p):fork.toggle(g,self);return
	if trip.available(g,self):
		if trip.VISIT.has_point(p):trip.visit(g,self);return
		if LID_AREA.has_point(p):trip.start=p;return
	if can_cook(g) and TAKING_HOME.has_point(p):
		bring_home(g);return
	if phase==Phase.READY and print_page.PRESS.has_point(p):print_page.browse(g);return
	if phase==Phase.LANDED:
		if print_page.PRESS.has_point(p):print_page.open(g);return
		if free_at(p):put_away(g,false)
		elif keep_at(p):put_away(g,true)
		return
	if HAND.has_point(p) or WATER.has_point(p):
		if phase==Phase.READY and WATER.has_point(p):aim=p
		press(g)
		if phase==Phase.PLAYING:
			on_line=true;edge=p.x

func rest()->void:
	trip.clear()
	if print_page.active:print_page.tracking=false;return
	held=false;on_line=false;resting=true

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

static func cover(v,frame:Rect2)->void:
	v.draw_set_transform(frame.position,0,frame.size/Vector2(960,540))
	var tip:=GRASP+Vector2(-200,-31)
	var bob:=Vector2(382,303)
	rod(v,tip)
	v.draw_line(tip,bob,Color("#f4e7c6db"),1.45,true)
	v.draw_line(bob,bob-Vector2(0,19),Color("#fff4c9"),4.,true)
	v.draw_line(bob-Vector2(0,11),bob-Vector2(0,20),Color("#ba381a"),4.,true)
	v.draw_set_transform(frame.position+bob*frame.size/Vector2(960,540),0,Vector2(1.,.27))
	for i in 3:
		v.draw_arc(Vector2.ZERO,i*19.+14.,.13,TAU-.15,42,Color(1.,.97,.81,.86-.2*i),2.,true)
	v.draw_set_transform(Vector2.ZERO)

static func rod(v,tip:Vector2)->void:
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
	if print_page.active:print_page.draw(v,self);return
	var water:=PLATE
	v.draw_texture_rect_region(water,Rect2(0,-40,960,450),Rect2(0,0,1440,675))
	v.draw_texture_rect_region(water,Rect2(0,410,960,130),Rect2(0,675,1440,135))
	if phase!=Phase.LANDED:
		fork.draw(v,self)
		rod(v,rod_tip())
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
		if phase==Phase.PLAYING:fish_below(v,p)
		if phase==Phase.FLIGHT:p=rod_tip().lerp(cast_at,age/.46)-Vector2(0,56*sin(PI*age/.46))
		var tip:=rod_tip()
		Tug.strand(v,self,tip,p)
		if phase==Phase.BITE:plunge(v,p)
		else:
			red_tip(v,p)
			rings(v,p,6+fmod(elapsed*19,17),.65 if phase in [Phase.NIBBLE,Phase.PLAYING] else .28)
	Quay.mist(v)
	Quay.heading(v,"西渡 · 石阶垂钓",EXIT,"收竿",hover)
	guide(v)

func guide(v)->void:
	var line:=words
	var hand:="抛竿"
	var help:="点水面抛竿　　方向键移漂"
	var tint:=Quay.PAPER
	var full:bool=phase==Phase.LANDED and v.g.world.get("quay_carp_basket",false)
	var pressing:=phase==Phase.LANDED and print_page.can_take(v.g)
	if not resting and (pressing or phase==Phase.READY and v.g.world.has("fish_prints")):
		var box:=print_page.PRESS
		Ink.wash(v,box.get_center(),Vector2(122,64),.92)
		Ink.action(v,box,"B","拓下鱼纹" if pressing else "翻看鱼拓",box.has_point(hover),Quay.GOLD)
	match phase:
		Phase.READY:
			if fork.up:help="等红尖沉下去，按住就能收。"
			elif fork.hot(hover):line="把竿搭上竹叉，鱼挣时它能替你松线。"
		Phase.FLIGHT,Phase.WAIT:
			line="红尖稳稳立在水上。";hand="提竿";help="等红尖整个沉下去再提。"
		Phase.NIBBLE:
			line="浮漂轻点了两下。";hand="提竿";help="先别急，红尖还在水面上。"
		Phase.BITE:
			line="红尖沉下去了！";hand="提竿";help="点水面或按 E 提竿";tint=Quay.GOLD
		Phase.PLAYING:
			hand="按住收线"
			help="按住收线，松开放线　　也能按住左右拖"
			if on_line:
				hand="正在收线" if held else "正在放线"
				help="按住不松手　　← 往水里送线　　→ 往石阶收线"
			if fork.up:
				help="按住收线，鱼挣的时候竹叉会帮你松线。"
				hand="竹叉卸力" if running() else ("正在收线" if held else "按住收线")
				if running():
					line="竹叉一弯，线就松了。";tint=Quay.BLUE
				elif about_to_run():
					line="鱼要冲了。竿搭在竹叉上，手不用松。";tint=Quay.GOLD
				else:
					line="鱼歇下来了。按住慢慢收。" if not held else "稳稳托着，往石阶这边领。"
			elif strain>.70 and held:
				line="竹竿快贴水了，松一松！";tint=Quay.GOLD
			elif about_to_run():
				line="线一亮，松手。" if held else "线绷起来了，先别收。";tint=Quay.GOLD
			elif running():
				line="鱼往深水里冲了，快放线！" if held else "让它游一会儿，等水纹散了再收。"
				tint=Quay.GOLD if held else Quay.BLUE
			elif not held:
				line="鱼歇下来了。往石阶这边收。";tint=Quay.BLUE
			elif age>1.96:
				line="再靠近一点，轻轻把它领到浅水里。"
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
	if trip.moved:
		trip.draw(v,v.g,self)
		return
	var taking:=can_cook(v.g)
	if trip.available(v.g,self):
		help="拖篓到水面"
		if LID_AREA.has_point(hover):
			line="点竹篓回家，拖向水面就去鱼围。" if taking else "把竹篓拖到水面，就去鱼围。"
	if taking:
		var point:=CREEL.get_center()-Vector2(0,44)
		var glow:=TAKING_HOME.has_point(hover) or LID_AREA.has_point(hover)
		if glow:Ink.ring(v,point,Quay.CREAM)
		Ink.drop(v,point,Quay.NIGHT,7.)
		Ink.drop(v,point,Quay.GOLD,5.)
		Ink.wash(v,TAKING_HOME.get_center(),Vector2(147,66),.84)
		Ink.action(v,TAKING_HOME,"T","回家蒸鱼",glow,Quay.GOLD)
	Quay.caption(v,line,help,tint,Color("#c3e4d9"),535. if taking or phase==Phase.LANDED else 690.)
	if phase==Phase.READY:
		fork.guide(v,self)
		trip.draw(v,v.g,self)
	if phase!=Phase.LANDED:Ink.wash(v,HAND.get_center(),Vector2(154,65),.84)
	if full:
		v.center(HAND.get_center()+Vector2(0,5),hand,16,Color("#b4c5bc"),true)
	else:
		Ink.action(v,HAND,"E",hand,keep_at(hover) if phase==Phase.LANDED else HAND.has_point(hover),Quay.GOLD)
