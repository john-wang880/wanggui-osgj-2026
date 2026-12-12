extends RefCounted

static var SHORE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/reed_hide.webp")
const LOW:=preload("res://assets/egret_feeding.webp")
const WING:=preload("res://assets/egret_flying.webp")
const TALL:=preload("res://assets/egret_standing.webp")
const WORLD_SHELTER:=Rect2(1297,322,174,144)
const BANKS:=[Vector2(150,267),Vector2(502,263),Vector2(813,274)]
const NAMES:=["芦花下","沉木旁","青石边"]
const EXIT:=Rect2(815,19,122,37)
const BACK:=Rect2(772,484,163,41)
const FLIGHT_TIME:=2.65
enum Phase { FEEDING, FLYING, LANDED, RECORDED }

var phase:=Phase.FEEDING
var origin:=0
var landing:=2
var focus:=1
var close_up:=false
var flight:=0.0
var seconds:=0.0
var message:=""

func open(g)->void:
	g.source="blind";g.screen="reed_hide";g.moving=false
	var follows:bool=g.world.has("egret_follow")
	origin=clampi(int(g.world.get("egret_follow",g.world.get("egret_bank",2 if g.notes.has("skiff_egret") else 0))),0,2)
	landing=(origin+2)%3
	phase=Phase.LANDED if follows else Phase.FEEDING
	focus=1;flight=0;close_up=false;seconds=0;message=""
	if g.notes.has("skiff_egret") and not follows and not g.world.has("egret_bank"):
		message="刚从船边飞来的白鹭落到了青石边。我在棚里坐下来。"

func advance(dt:float)->void:
	seconds+=dt
	if phase!=Phase.FLYING:return
	flight=minf(flight+dt,FLIGHT_TIME)
	if flight>=FLIGHT_TIME:
		phase=Phase.LANDED;message=""

func inspect(g)->void:
	if phase==Phase.FLYING or phase==Phase.RECORDED:return
	if not close_up:
		close_up=true
		message="";return
	if phase==Phase.FEEDING and focus==origin:
		close_up=false;phase=Phase.FLYING;flight=0;message=""
		g.world["egret_follow"]=origin;g.play_foley(g.landing.SPLASH);g.persist()
	elif phase==Phase.LANDED and focus==landing:
		phase=Phase.RECORDED;g.world["egret_bank"]=landing
		g.world.erase("egret_follow")
		g.fact("egret");g.refresh_open_hint();g.persist()
	else:message=["是一片芦花。风一过，它就打个转。","水从树枝下绕过去，只看见碎光。","石脚的白光一晃就散了。"][focus]

func overview()->void:
	close_up=false;message=""

func leave(g)->void:
	g.screen="walk";close_up=false;message=""

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:leave(g)
	elif k==KEY_R and phase!=Phase.RECORDED:overview()
	elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D] and phase not in [Phase.FLYING,Phase.RECORDED]:
		focus=posmod(focus+(-1 if k in [KEY_LEFT,KEY_A] else 1),BANKS.size());message=""
	elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:
		if phase==Phase.RECORDED:leave(g)
		else:inspect(g)

func camera()->Transform2D:
	if not close_up:return Transform2D.IDENTITY
	var zoom:=2.65
	var delta:Vector2=Vector2(480,263)-BANKS[focus]*zoom
	delta=delta.clamp(Vector2(960,540)*(1-zoom),Vector2.ZERO)
	return Transform2D(0,Vector2(zoom,zoom),0,delta)

func aim_at(at:Vector2)->int:
	for i in BANKS.size():
		var relative:Vector2=(at-BANKS[i]+Vector2(0,20))/Vector2(106,82)
		if relative.length_squared()<=1.0:return i
	return -1

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if not close_up and phase not in [Phase.FLYING,Phase.RECORDED]:
			var n:=aim_at(at)
			if n>=0:focus=n
		return
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
	if EXIT.has_point(at):leave(g);return
	if phase==Phase.RECORDED:
		if BACK.has_point(at):leave(g)
		return
	if close_up and BACK.has_point(at):overview();return
	if at.y>=432 or phase==Phase.FLYING:return
	if close_up:
		var local:=camera().affine_inverse()*at
		if aim_at(local)==focus:inspect(g)
	else:
		var n:=aim_at(at)
		if n>=0:focus=n;inspect(g)

func ring(v,at:Vector2,t:float)->void:
	var arc:=PackedVector2Array()
	for j in 27:
		var angle:=PI*.13+TAU*.84*j/26.0
		arc.append(at+Vector2(cos(angle)*(6+26*t),sin(angle)*(1+5*t)))
	var col:=Color("#e8e2b9");col.a=.7*(1-t)
	v.draw_polyline(arc,col,1.15,true)

func perched(v,site:int,standing:bool)->void:
	var foot:Vector2=BANKS[site]
	var tex:=TALL if standing else LOW
	var cycle:=fposmod(seconds*.52,1.0)
	var height:float=55 if standing else 34-2.8*sin(cycle*TAU)
	var size:=Vector2(height*tex.get_width()/tex.get_height(),height)
	var box:=Rect2(foot-Vector2(size.x*.5,height),size)
	# The inverted silhouette breaks just below the surface.
	v.draw_texture_rect(tex,Rect2(foot-Vector2(size.x*.5,0),Vector2(size.x,-height*.34)),false,Color("#8f9e894a"))
	v.draw_texture_rect(tex,box,false,Color("#f4f1e5"))
	var ripple_at:=foot+Vector2(-size.x*.4 if not standing else 1,0)
	ring(v,ripple_at,cycle);ring(v,ripple_at,fposmod(cycle+.49,1.0))

func fly(v)->void:
	var t:=clampf(flight/FLIGHT_TIME,0,1)
	var start:Vector2=BANKS[origin];var finish:Vector2=BANKS[landing]
	var pos:=start.lerp(finish,smoothstep(0,1,t))-Vector2(0,17+109*sin(PI*t))
	var height:=37+21*absf(cos(t*PI*4))
	var size:=Vector2(height*1.23,height)
	var body:=Rect2(pos-Vector2(size.x*.5,height*.70),size)
	if finish.x>start.x:body.size.x=-size.x
	v.draw_texture_rect(WING,body,false,Color("#f5f3e7"))

func look_marks(v)->void:
	var box:=Rect2(BANKS[focus]-Vector2(44,68),Vector2(88,81))
	for d:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		var corner:=box.get_center()+d*box.size*.5
		var path:=PackedVector2Array([corner-Vector2(d.x*10,0),corner,corner-Vector2(0,d.y*9)])
		v.draw_polyline(path,Color("#37493a80"),3,true);v.draw_polyline(path,Color("#ede6c8d9"),1.4,true)

func draw(v,g)->void:
	v.draw_set_transform_matrix(camera())
	v.draw_texture_rect(SHORE,Rect2(0,0,960,540),false)
	if phase==Phase.FLYING:fly(v)
	else:perched(v,origin if phase==Phase.FEEDING else landing,phase!=Phase.FEEDING)
	if not close_up and phase in [Phase.FEEDING,Phase.LANDED]:look_marks(v)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,405,72),false)
	v.label_text(Vector2(30,46),"芦湾听鸟棚",27,v.CREAM,true)
	v.draw_rect(EXIT,Color("#283c32e8"));v.center(EXIT.get_center()+Vector2(0,6),"起身　Esc",15,v.CREAM)
	v.rect(0,432,960,108,Color("#293d34f7"))
	var line:=message
	if line=="":
		match phase:
			Phase.FEEDING:line="一圈水纹又散开了。是哪边的水动了？" if not close_up else ("尖嘴探进水里，羽毛贴着颈子。" if focus==origin else "我靠着棚柱，只看这一小片水面。")
			Phase.FLYING:line="它飞起来了！我抬起眼，看它往哪儿去。"
			Phase.LANDED:line="飞过的水面已经静了。它落在哪儿了？" if not close_up else ("黑腿藏进水里，它把长长的脖子慢慢伸直了。" if focus==landing else "刚才那双白翅膀，落在这边了吗？")
			Phase.RECORDED:line="原来是白鹭。它从"+NAMES[origin]+"起飞，在"+NAMES[landing]+"收起了翅膀。"
	v.label_text(Vector2(32,471),line,21,v.CREAM,true)
	if phase==Phase.RECORDED:
		v.label_text(Vector2(32,511),"这一眼记进了手记",16,v.MINT)
		v.draw_rect(BACK,Color("#40584a"));v.center(BACK.get_center()+Vector2(0,6),"E　起身",16,v.CREAM)
	elif phase!=Phase.FLYING:
		v.label_text(Vector2(32,512),("点水边辨认　／　E 细看" if close_up else "点水边望过去　／　← → 选地方　E 细看")+"　　 "+str(NAMES[focus]),16,v.MINT)
		if close_up:
			v.draw_rect(BACK,Color("#40584a"));v.center(BACK.get_center()+Vector2(0,6),"R　看全湾",16,v.CREAM)
