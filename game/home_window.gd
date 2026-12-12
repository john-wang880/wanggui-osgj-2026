extends RefCounted

static var VIEW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/home_ferry_view.webp")
const LAMP:=preload("res://assets/lamp_float.png")
const KERCHIEF:=preload("res://assets/window_wave.webp")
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

var lean:=0.0
var age:=0.0
var grip:=false
var start:=Vector2.ZERO
var start_lean:=0.0
var moved:=false
var words:=""
var signalling:=false
var cast_time:=-10.0

func open(g)->void:
	g.screen="home_window";g.source="home_window";g.moving=false
	lean=0;grip=false;age=0;words="";signalling=false;cast_time=-10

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

func mullions()->Array:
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
	if behind_wood(place(g,site)):words="正让木棂挡住了。扶着窗台，横挪半步。";return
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
	if k==KEY_G:g.sill_net.open(g);return
	if k==KEY_N:g.window_study.begin(g);return
	if k==KEY_L:g.ticket_light.open(g);return
	if k==KEY_ESCAPE:g.screen="walk";grip=false
	elif k==KEY_R:wave(g)
	elif k in [KEY_A,KEY_LEFT]:move_to(lean-.36)
	elif k in [KEY_D,KEY_RIGHT]:move_to(lean+.36)
	elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:look(g,aimed_site())

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion and grip:
		if absf(p.x-start.x)>5:
			moved=true;move_to(start_lean+(p.x-start.x)/170)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if g.window_study.ENTRY.has_point(p):g.window_study.begin(g);return
		if g.ticket_light.ENTRY.has_point(p) and g.ticket_light.source_at(g)!="":g.ticket_light.open(g);return
		if EXIT.has_point(p):g.screen="walk";grip=false;return
		if rigged(g) and (WAVE.has_point(p) or p.distance_to(place(g,Site.WOMAN)+Vector2(93,52))<26):g.sill_net.open(g);return
		if WAVE.has_point(p) and (signalling or can_call(g)):wave(g);return
		if LEFT.has_point(p):move_to(lean-.36);return
		if RIGHT.has_point(p):move_to(lean+.36);return
		if LOOK.has_point(p):key(g,KEY_E);return
		if p.y>430:return
		start=p;start_lean=lean;grip=true;moved=false;return
	if not grip:return
	grip=false
	if moved or absf(p.x-start.x)>5:
		move_to(start_lean+(p.x-start.x)/170);return
	for site in [Site.WOMAN,Site.FLOAT,Site.GLINT]:
		if ((p-place(g,site))/Vector2(42,37)).length_squared()<=1:look(g,site);return
	words="近处的木棂遮着远处的水。挪到一边，再细看。" if behind_wood(p) else "水面有倒影，也有真东西。看它是不是随着水一起走。"

func rail(v,a:Vector2,b:Vector2,width:float)->void:
	var length:=a.distance_to(b)
	v.draw_set_transform(a,a.angle_to_point(b),Vector2.ONE)
	v.draw_rect(Rect2(2,-width/2+4,length,width),Color("#201b1ba8"))
	v.draw_texture_rect_region(TIMBER,Rect2(0,-width/2,length,width),WOOD_GRAIN,Color("#b29f8c"))
	v.draw_line(Vector2(0,-width/2+1),Vector2(length,-width/2+1),Color("#bb9271a6"),1.3,true)
	v.draw_set_transform(Vector2.ZERO)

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

func scenery(v,g,layer:="all")->void:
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
		v.draw_texture_rect(LAMP,box,false,Color("#d3d5bc"))
		var ripple:=PackedVector2Array()
		for j in 15:
			var angle:=PI*.14+j*.15
			ripple.append(at+Vector2(cos(angle)*25,9+sin(angle)*3))
		v.draw_polyline(ripple,Color("#d2e3c79e"),1,true)
	for r:Rect2 in mullions():
		rail(v,Vector2(r.get_center().x,-15),Vector2(r.get_center().x,449),r.size.x)
	rail(v,Vector2(6,0),Vector2(6,441),20)
	rail(v,Vector2(954,0),Vector2(954,441),20)
	for j in range(-2,11):
		var x:=j*119+near_shift()
		rail(v,Vector2(x,4),Vector2(x,86),7)
		rail(v,Vector2(x,62),Vector2(x+31,62),5)
		rail(v,Vector2(x+31,62),Vector2(x+31,40),5)
	rail(v,Vector2(-2,41),Vector2(964,41),11)
	rail(v,Vector2(-2,87),Vector2(964,87),9)
	rail(v,Vector2(-2,427),Vector2(964,427),26)
	if signalling:
		var palm:=Vector2(127,443)+Vector2(3*sin(age*4.4),2*cos(age*4.4))
		v.draw_set_transform(palm,.08*sin(age*4.4),Vector2.ONE)
		v.draw_texture_rect(KERCHIEF,Rect2(-93,-133,148,135),false)
		v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	scenery(v,g)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,294,63),false)
	v.label_text(Vector2(27,42),"家里 · 临河后窗",24,v.CREAM,true)
	g.ticket_light.button(v,g)
	v.draw_rect(EXIT,Color("#283930ee"));v.center(EXIT.get_center()+Vector2(0,6),"离窗  Esc",15,v.CREAM)
	v.rect(0,440,960,100,Color("#27392f"))
	var line:=words if words!="" else "岸边有人，水上也有一点亮。挪开木棂，看一眼。"
	if words=="" and (g.world.lamp or not ferrier_home(g)):line="隔着窗，再看一眼今天的西渡。"
	if rigged(g) and words=="":line="竹圈已经下了水。还可以用红帕指给沈娘看。" if not g.world.get("landing_in_net",false) else "网口沉了半截。走到西渡，帮沈娘把它提上来。"
	if signalling and words=="":line="沈娘正朝这儿望。把漂动的东西指给她看。"
	v.label_text(Vector2(28,469),line,18,v.CREAM)
	for i in 2:
		var box:Rect2=[LEFT,RIGHT][i]
		v.draw_rect(box,Color("#3a4e40"))
		v.center(box.get_center()+Vector2(0,6),["← 向左探","向右探 →"][i],15,v.CREAM)
	g.window_study.button(v,g.window_study.ENTRY,"N　画一角窗景")
	v.label_text(Vector2(404,505),"拖动探身，点景物细看",14,v.DIM)
	if rigged(g):
		v.draw_rect(WAVE,Color("#824d3d"));v.center(WAVE.get_center()+Vector2(0,6),"G　看网里的灯" if g.world.get("landing_in_net",false) else "G　给沈娘引网",15,v.CREAM)
	elif signalling or can_call(g):
		v.draw_rect(WAVE,Color("#824d3d"))
		v.center(WAVE.get_center()+Vector2(0,6),"放下帕子  R" if signalling else "扬起红帕  R",15,v.CREAM)
	var action:String=["看岸上  E","看桩边  E","看远光  E"][aimed_site()]
	if signalling:action=["指向埠头  E","指向桩边  E","指向远光  E"][aimed_site()]
	v.draw_rect(LOOK,Color("#d3b68a"));v.center(LOOK.get_center()+Vector2(0,6),action,16,Color("#29362c"))

static func cord(v)->void:
	var a:=Vector2(341,227)
	v.draw_line(a+Vector2(2,1),a+Vector2(1,148),Color("#55483688"),3,true)
	v.draw_line(a,a+Vector2(-1,146),Color("#ac8b56"),2,true)
	v.draw_arc(a+Vector2(-1,150),5,-PI*.5,PI*1.5,14,Color("#ae8d54"),2.1,true)
