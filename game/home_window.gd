extends RefCounted

static var VIEW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/home_ferry_view.webp")
const Casement:=preload("res://river_casement.gd")
static var LAMP:Texture2D:
	get:
		const Cache=preload("res://painting_cache.gd")
		return Cache.fetch(Cache.FLOATING_LAMP)
static var KERCHIEF: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/window_wave.webp")
const WAVE:=Rect2(613,479,151,39)
static var TIMBER: Texture2D:
	get: return preload("res://room_paintings.gd").fetch("home")
const WOOD_GRAIN:=Rect2(205,18,142,15)
const WINDOW:=Rect2(218,77,246,159)
const CORD:=Rect2(328,227,26,166)
const EXIT:=Rect2(820,16,118,37)
const LEFT:=Rect2(26,479,109,39)
const RIGHT:=Rect2(150,479,109,39)
const LOOK:=Rect2(788,479,149,39)
enum Site { WOMAN, FLOAT, GLINT }

var river:Node2D
var hover:=Vector2(-1,-1)
var lean:=0.0
var age:=0.0
var grip:=false
var sliding:=false
var start:=Vector2.ZERO
var start_lean:=0.0
var moved:=false
var words:=""
var signalling:=false
var pointing:=false
var cast_time:=-10.0

func open(g)->void:
	g.screen="home_window";g.source="home_window";g.moving=false
	g.kite.memory.active=false
	hover=Vector2(-1,-1)
	lean=0;grip=false;sliding=false;pointing=false;age=0;words="";signalling=false;cast_time=-10

# Keep the carved bars and the text in the foreground. Only the water,
# passing light and ferrier behind the bars need to move every frame.
func tick(g,dt:float)->void:
	age+=dt
	if river==null:
		river=preload("res://art_base.gd").new()
		river.show_behind_parent=true
		river.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		river.draw.connect(paint_river.bind(g))
		g.renderer.add_child(river)
		g.renderer.queue_redraw()
	river.queue_redraw()
	if signalling or g.kite.memory.active:g.renderer.queue_redraw()

func paint_river(g)->void:
	if river!=null and g.screen=="home_window":
		scenery(river,g,"water",g.kite.memory.active)

func release_river()->void:
	river.hide()
	river.queue_free()
	river=null

func near_shift()->float:return -lean*143
func far_shift()->float:return -lean*21

func place(g,site:int)->Vector2:
	var p:=Vector2(211,294)
	if site==Site.WOMAN and rigged(g):p+=Vector2(53,8)*smoothstep(0,1.35,age-cast_time)
	if site==Site.FLOAT:
		p=Vector2(692+sin(age*.81)*4.3,348+sin(age*1.2)*1.5)
		if g.world.get("landing_in_net",false):return place(g,Site.WOMAN)+Vector2(93,52)
	elif site==Site.GLINT:p=Vector2(783,219)
	return p+Vector2(far_shift(),0)

func mullions()->Array[Rect2]:
	var n:=near_shift()
	return [Rect2(188+n,-2,45,438),Rect2(669+n,-2,47,438)]

func behind_wood(p:Vector2)->bool:
	if p.x<18 or p.x>938 or p.y<69 or p.y>420:return true
	for r:Rect2 in mullions():
		if r.has_point(p):return true
	return false

func ferrier_home(g)->bool:
	return not g.world.get("crew",false) or g.world.get("rescued",false)

func rigged(g)->bool:
	return ferrier_home(g) and not g.world.lamp and g.world.get("landing_partner",false)

func can_call(g)->bool:
	return ferrier_home(g) and not g.world.lamp and not rigged(g) and g.notes.has("sill_woman") and not behind_wood(place(g,Site.WOMAN))

func guiding()->bool:
	return grip and pointing and signalling

func site_at(g,p:Vector2)->int:
	for site in [Site.WOMAN,Site.FLOAT,Site.GLINT]:
		if ((p-place(g,site))/Vector2(42,37)).length_squared()<=1:return site
	return -1

func wave(g)->void:
	if signalling:
		signalling=false;words="把帕子放下来。沈娘转回身去。";return
	if not can_call(g):return
	signalling=true;words="她转过身了。趁她望着这里，把水上那件东西指给她看。"

func point_out(g,site:int)->void:
	if site==Site.GLINT:
		words="沈娘也望了一眼对岸的窗子，又回头看我。她还等着。";return
	if site==Site.WOMAN:
		words="沈娘还望着我。她在等我指个去处。";return
	if g.world.lamp or not ferrier_home(g):signalling=false;return
	signalling=false;cast_time=age;g.world["landing_partner"]=true
	g.fact("sill_float");g.fact("sill_signal");g.play_foley(g.landing.SPLASH);g.persist()
	words="她跟着我的手望见了木托，把竹圈放下水。我还可以用帕子替她引网。"

func look(g,site:int)->void:
	if behind_wood(place(g,site)):
		words="木棂挡住了。往左探探身子。" if site==Site.WOMAN else "木棂挡住了。往右探探身子。"
		return
	if signalling:point_out(g,site);return
	match site:
		Site.WOMAN:
			if ferrier_home(g):
				words="沈娘在石埠头等着，网缆就攥在手里。" if rigged(g) else "是沈娘。她站在西渡的石埠头，正往低阶那边看。";g.fact("sill_woman")
			else:words="埠头上空着，沈娘已经往纸坊去了。"
		Site.FLOAT:
			if g.world.lamp:words="两根桩子间只有水纹。木托已经捞上岸了。"
			elif g.world.get("landing_in_net",false):words="木托在沈娘的网里了，已经不跟水走了。"
			else:
				words="桩边那点亮跟着木板一起晃。去西渡低阶，应该够得到。";g.fact("sill_float")
		Site.GLINT:words="这一道金光一直连着对岸的窗。只是倒影。"
	g.persist()

func move_to(amount:float)->void:
	lean=clampf(amount,-1,1);words=""

func aimed_site()->int:
	if lean>=.9:return Site.GLINT
	return Site.WOMAN if lean<0 else Site.FLOAT

func key(g,k:Key)->void:
	if river!=null:river.queue_redraw()
	if guiding():
		if k==KEY_ESCAPE:grip=false
		return
	var memory=g.kite.memory
	if k in [KEY_A,KEY_LEFT]:move_to(lean-.36);return
	if k in [KEY_D,KEY_RIGHT]:move_to(lean+.36);return
	if k==KEY_F:memory.toggle(g,self);return
	if memory.active:
		if k==KEY_ESCAPE:memory.toggle(g,self)
		elif k==KEY_R:memory.replay(g,self)
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:memory.look(g,self)
		return
	if k==KEY_G:g.sill_net.open(g);return
	if k==KEY_N:g.window_study.begin(g);return
	if k==KEY_L:g.ticket_light.open(g);return
	if k==KEY_ESCAPE:g.screen="walk";grip=false
	elif k==KEY_R:wave(g)
	elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:look(g,aimed_site())

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if river!=null and (grip or e is InputEventMouseButton):river.queue_redraw()
	if e is InputEventMouseMotion:hover=p
	if e is InputEventMouseMotion and grip:
		if guiding():return
		if sliding:
			move_to(Casement.at_mark(p))
			return
		if absf(p.x-start.x)>5:
			moved=true;move_to(start_lean+(p.x-start.x)/170)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	var memory=g.kite.memory
	if e.pressed:
		pointing=false
		if EXIT.has_point(p):key(g,KEY_ESCAPE);return
		if LEFT.has_point(p):key(g,KEY_LEFT);return
		if RIGHT.has_point(p):key(g,KEY_RIGHT);return
		if LOOK.has_point(p):key(g,KEY_E);return
		if memory.ENTRY.has_point(p) and memory.available(g,self):memory.toggle(g,self);return
		sliding=Casement.SCALE.has_point(p)
		if sliding:
			grip=true
			move_to(Casement.at_mark(p))
			return
		if memory.active:
			if WAVE.has_point(p):memory.replay(g,self);return
		else:
			if g.window_study.ENTRY.has_point(p):g.window_study.begin(g);return
			if g.ticket_light.ENTRY.has_point(p) and g.ticket_light.source_at(g)!="":g.ticket_light.open(g);return
			if rigged(g) and (WAVE.has_point(p) or p.distance_to(place(g,Site.WOMAN)+Vector2(93,52))<26):g.sill_net.open(g);return
			if WAVE.has_point(p) and (signalling or can_call(g)):wave(g);return
		if signalling and Casement.on_scarf(self,p):
			grip=true;pointing=true;hover=p
			return
		if p.y>430:return
		start=p;start_lean=lean;grip=true;moved=false;return
	if not grip:return
	if guiding():
		grip=false;pointing=false
		var site:=site_at(g,p)
		if site>=0:look(g,site)
		else:words="风吹歪了帕子。沈娘还在等我指给她看。"
		return
	grip=false
	if sliding:
		sliding=false
		move_to(Casement.at_mark(p))
		return
	if moved or absf(p.x-start.x)>5:
		move_to(start_lean+(p.x-start.x)/170);return
	if memory.active:
		if ((p-memory.center(self))/Vector2(54,34)).length_squared()<=1:memory.look(g,self)
		return
	var hit:=site_at(g,p)
	if hit>=0:look(g,hit);return
	words="近处的木棂遮着远处的水。挪到一边，再细看。" if behind_wood(p) else "水面有倒影，也有真东西。看它是不是随着水一起走。"

func rig(v,g,foot:Vector2)->void:
	var t:=smoothstep(.42,1.7,age-cast_time)
	var hoop:Vector2=foot+Vector2(30+63*t,-18+46*t-sin(t*PI)*18)
	v.draw_polyline(PackedVector2Array([foot+Vector2(7,-20),foot.lerp(hoop,.55)+Vector2(0,4),hoop]),Color("#cab080"),1.5,true)
	v.draw_set_transform(hoop,0,Vector2(1,.33))
	for i in range(-12,15,5):
		v.draw_line(Vector2(i,-8),Vector2(i+4,11),Color("#8b9074"),1.25,true)
	v.draw_arc(Vector2.ZERO,17,0,TAU,32,Color("#5b4e3b"),3.8,true)
	v.draw_arc(Vector2(0,-1),17,0,TAU,32,Color("#d5b47c"),2,true)
	v.draw_set_transform(Vector2.ZERO)

# Sketch pages supply only their frozen world and clock. Keep the live
# flight behind the window frame and out of the saved drawing.
func scenery(v,g,layer:="all",flight:=false)->void:
	if layer!="near":v.draw_texture_rect(VIEW,Rect2(-29+far_shift(),-48,1018,573),false)
	if layer=="far":return
	var reflection:=place(g,Site.GLINT)
	for i in 7:
		var glimmer:=reflection+Vector2(sin(age*.7+i*1.8)*2,(i-3)*3.6)
		v.draw_line(glimmer-Vector2(1+i*.48,0),glimmer+Vector2(2+i*.65,0),Color("#edc2858c"),1.4,true)
	var foot:=place(g,Site.WOMAN)+Vector2(0,24)
	if ferrier_home(g):
		if rigged(g):rig(v,g,foot)
		var step:=floori((age-cast_time)*5)%4 if rigged(g) and age-cast_time<1.35 else 0
		v.draw_person("boatwoman",foot,0 if signalling else 2,step,1.07)
	var at:=place(g,Site.FLOAT)
	if not g.world.lamp:
		var box:=Rect2(at-Vector2(28,18),Vector2(56,26))
		v.draw_texture_rect(LAMP,Rect2(box.position+Vector2(1,28),Vector2(56,-7)),false,Color("#74958a73"))
		v.draw_texture_rect(LAMP,box,false,Color("#e4e0cc"))
		var glint:=maxf(0,sin(age*2.3))
		if glint>.35:
			var pin:=at+Vector2(24,2)
			v.draw_line(pin-Vector2(5,0)*glint,pin+Vector2(5,0)*glint,Color("#fff3bc",glint),1.1,true)
			v.draw_line(pin-Vector2(0,4)*glint,pin+Vector2(0,4)*glint,Color("#fff3bc",glint),1.1,true)
		var ripple:=PackedVector2Array()
		for j in 15:
			var angle:=PI*.14+j*.15
			ripple.append(at+Vector2(cos(angle)*25,9+sin(angle)*3))
		v.draw_polyline(ripple,Color("#d2e3c79e"),1,true)
	if flight:g.kite.memory.draw(v,g,self)
	if layer=="water":return
	Casement.frame(v,self)
	if signalling:Casement.scarf(v,g,self)

func draw(v,g)->void:
	if river==null:
		scenery(v,g,"all",g.kite.memory.active)
	else:
		Casement.frame(v,self)
		if signalling:Casement.scarf(v,g,self)
	if g.kite.memory.active:
		Casement.draw(v,g,self,g.kite.memory.line(self))
		return
	var line:=words if words!="" else "岸边有人，水上也有一点亮。挪开木棂，看一眼。"
	if words=="" and absf(lean)>.1:
		line=["有人站在埠头。看清是谁了吗？","一点亮光在桩边晃。","那束光，怎么不跟着水走？"][aimed_site()]
		if aimed_site()==Site.WOMAN and g.notes.has("sill_woman"):line="沈娘在埠头。挥挥手里的红帕，她看得见吗？"
		if aimed_site()==Site.FLOAT and g.notes.has("sill_float"):line="木托还在。沈娘好像没看见。"
	if words=="" and (g.world.lamp or not ferrier_home(g)):line="隔着窗，再看一眼今天的西渡。"
	if rigged(g) and words=="":line="竹圈已经下了水。还可以用红帕指给沈娘看。" if not g.world.get("landing_in_net",false) else "网口沉了半截。走到西渡，帮沈娘把它提上来。"
	if signalling and words=="":line="沈娘正朝这儿望。把漂动的东西指给她看。"
	if guiding():line="她还望着我。是这里吗？"
	Casement.draw(v,g,self,line)

static func cord(v)->void:
	var a:=Vector2(341,227)
	v.draw_line(a+Vector2(2,1),a+Vector2(1,148),Color("#55483688"),3,true)
	v.draw_line(a,a+Vector2(-1,146),Color("#ac8b56"),2,true)
	v.draw_arc(a+Vector2(-1,150),5,-PI*.5,PI*1.5,14,Color("#ae8d54"),2.1,true)
