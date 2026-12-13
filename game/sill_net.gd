extends RefCounted

static var WATER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/sill_net_water.webp")
const Ink:=preload("res://sill_net_ink.gd")
const DOCK:=Rect2(701,473,235,52)
static var TRAY:Texture2D:
	get:
		const Cache=preload("res://painting_cache.gd")
		return Cache.fetch(Cache.FLOATING_LAMP)
static var CLOTH: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/window_wave.webp")
const FIELD:=Rect2(75,134,809,266)
const BACK:=Rect2(801,17,136,35)
const FORK:=Vector2(501,249)
const BANK:=Vector2(327,78)
const HOME:=Vector2(365,220)
var net:=HOME
var aim:=HOME
var age:=0.
var held:=false
var hover:=Vector2(-1,-1)
var key_grip:=false
var paused:=false
var splash:=0.
var splash_at:=HOME
var words:=""

func available(g)->bool:return g.home_window.rigged(g)

func open(g)->void:
	if g.screen!="home_window" or not available(g):return
	var record:Dictionary=g.world.get("window_net_pose",{})
	age=float(record.get("t",0.));net=record.get("net",HOME);aim=net
	hover=Vector2(-1,-1)
	held=false;key_grip=false;paused=false;splash=0.;words=""
	g.home_window.grip=false;g.screen="sill_net"

func record(g)->void:
	g.world["window_net_pose"]={"t":fmod(age,TAU/.68),"net":net}

func cancel()->void:
	held=false;key_grip=false;aim=net

func close(g)->void:
	cancel();record(g);g.screen="home_window";g.persist()
	if g.world.get("landing_in_net",false):g.home_window.words="灯托压住了网底。去西渡低阶，帮沈娘收她手里那根缆。"

func tray(g)->Vector2:
	if g.world.get("landing_in_net",false):return net+Vector2(0,-2)
	if not g.world.get("landing_branch_free",false):return FORK+Vector2(49+sin(age*.68)*4,12)
	return Vector2(575+sin(age*.68)*153,278+sin(age*1.36)*18)

func target(p:Vector2)->void:
	aim=p.clamp(FIELD.position,FIELD.end)

func tick(g,dt:float)->void:
	if paused:return
	age+=dt;splash=maxf(0.,splash-dt)
	if held and not g.world.get("landing_in_net",false):net=net.move_toward(aim,dt*165.)

func dip(g)->void:
	if g.world.get("landing_in_net",false) or paused:return
	held=true;words=""

# The turn of the hoop and the actual catch use the same projection.
func aligned(g)->bool:
	if g.world.get("landing_in_net",false):return false
	if not g.world.get("landing_branch_free",false):
		return ((net-FORK)/Vector2(39,22)).length_squared()<=1.
	return ((net-tray(g))/Vector2(39,21)).length_squared()<=1.

func to_bank(g)->void:
	if paused or not g.world.get("landing_in_net",false) or not g.notes.has("sill_net_catch"):return
	close(g)
	g.chosen_spot=""
	g.guide_from_note("sill_net_catch","去接缆")
	if g.scene_walk.can_follow(g):g.scene_walk.toggle_pin(g)

func raise_net(g)->void:
	if not held:return
	cancel();splash=1.;splash_at=net
	g.play_foley(g.landing.SPLASH)
	if not g.world.get("landing_branch_free",false):
		if aligned(g):
			age=asin(clampf((FORK.x+49.-575.)/153.,-1.,1.))/.68+TAU/.68
			record(g);g.landing.free_twig(g)
			words="她把横枝挑到石脚边。木托顺着洄水走了！"
		else:
			words="网碰着木托，枝叉还压在板边。" if net.distance_to(tray(g))<58 else "水从网眼里漏了。那根横枝的叉口露在水面上。"
		return
	if not aligned(g):
		words="只兜了一网水。木托还在走，把竹圈沉在它前面等。";return
	g.world["landing_in_net"]=true
	g.fact("sill_net_catch");record(g);g.persist()
	words="木托落进了竹圈。沈娘攥住绳头，空着的那一头等你到岸边接。"

func key(g,k:Key,down:bool)->void:
	if k==KEY_SPACE:
		if down and not held:
			dip(g);key_grip=held
		elif not down and key_grip:raise_net(g)
		return
	if not down:return
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if k==KEY_O:to_bank(g);return
	if g.world.get("landing_in_net",false):return
	var d:Vector2={KEY_LEFT:Vector2.LEFT,KEY_A:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_D:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_W:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_S:Vector2.DOWN}.get(k,Vector2.ZERO)
	if d!=Vector2.ZERO:target(aim+d*20)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		hover=p
		if held and not key_grip:target(p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if held and not key_grip:raise_net(g)
		return
	if BACK.has_point(p):close(g);return
	if DOCK.has_point(p):to_bank(g);return
	if FIELD.has_point(p) and not held and not g.world.get("landing_in_net",false):
		target(p);dip(g)

func curve(v,at:Vector2,size:Vector2,from:float,to:float,c:Color,w:float)->void:
	var line:=PackedVector2Array()
	for i in 35:
		var a:=lerpf(from,to,float(i)/34.)
		line.append(at+Vector2(cos(a),sin(a))*size)
	v.draw_polyline(line,c,w,true)

func branch(v,at:Vector2)->void:
	var wood:=PackedVector2Array([at+Vector2(-54,11),at+Vector2(-26,8),at,at+Vector2(29,-14),at+Vector2(51,-18)])
	v.draw_polyline(wood,Color("#423829"),6.2,true);v.draw_polyline(wood,Color("#a38760"),2.4,true)
	v.draw_polyline(PackedVector2Array([at,at+Vector2(12,10),at+Vector2(29,13)]),Color("#af9975"),3.2,true)

func draw(v,g)->void:
	var caught:bool=g.world.get("landing_in_net",false)
	var lifting:bool=held and aligned(g)
	v.draw_texture_rect(WATER,Rect2(0,0,960,442),false)
	var foot:=BANK+Vector2(clampf((net.x-365.)*.18,-20,70),0)
	var step:=floori(age*5.)%4 if held and net.distance_to(aim)>8. else 0
	v.draw_person("boatwoman",foot,0,step,1.30)
	var from:=foot+Vector2(7,-29)
	var line:=PackedVector2Array([from,from.lerp(net,.48)+Vector2(-3,26),net+Vector2(-41,-4)])
	v.draw_polyline(line,Color("#483c2ce8"),2.7,true);v.draw_polyline(line,Color("#c6a778"),1.15,true)
	var rim:=net+Vector2(-39,-4)
	var joint:=(rim-from).normalized().orthogonal()
	var shaft:=PackedVector2Array([from-joint*2.6,rim-joint*.8,rim+joint,from+joint*2.8])
	v.draw_colored_polygon(shaft,Color("#9b885d"))
	v.draw_line(shaft[3],shaft[2],Color("#dec492"),1.1,true)
	for j in range(1,6):
		var knot:=from.lerp(rim,j/6.)
		v.draw_line(knot-joint*1.8,knot+joint*1.8,Color("#695738"),1.6,true)
	var level:=net+Vector2(0,4 if held else -2)
	Ink.wake(v,self,level,lifting)
	var tint:=Color("#9eaa823d") if held else Color("#c1af82a0")
	# Intersect diagonal twine with the projected oval of the dipped basket.
	for side in [-1.,1.]:
		var direction:=Vector2(.67,side*.742).normalized()
		var crossline:=direction.orthogonal()
		for j in range(-4,5):
			var offset:=j*.207
			var half_span:=sqrt(1.-offset*offset)
			var a:=crossline*offset-direction*half_span
			var b:=crossline*offset+direction*half_span
			v.draw_line(level+a*Vector2(44,16),level+b*Vector2(44,16),tint,1.1,true)
	curve(v,level,Vector2(46,18),PI,TAU,Color("#ba9c65"),3.)
	var obj:=tray(g)
	curve(v,obj+Vector2(2,4),Vector2(48+sin(age*2)*3,7),.16,PI-.16,Color("#c1d8c480"),1.3)
	Ink.reflection(v,self,obj)
	v.draw_texture_rect(TRAY,Rect2(obj-Vector2(46,38),Vector2(96,46)),false)
	curve(v,level,Vector2(46,18),0,PI,Ink.GOLD if lifting else Color("#dcc58c" if not held else "#a8ad87"),3.)
	branch(v,Vector2(168,89) if g.world.get("landing_branch_free",false) else FORK)
	if splash>0.:
		curve(v,splash_at,Vector2(48,20)*(1.+(1.-splash)*.7),.2,PI*1.8,Color(1,.93,.74,splash*.63),1.4)
	if not caught:
		if held or key_grip or aim.distance_to(net)>2:
			curve(v,aim,Vector2(13,5),.2,TAU-.2,Color("#f0dba7ac"),1.4)
		Ink.scarf(v,self)
	Ink.draw(v,g,self,caught,lifting)
