extends RefCounted

static var HEARTH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mothers_brazier.webp")
static var HANDS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/warm_palms.webp")
static var OUTSIDE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/hearth_back.webp")
static var INSIDE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/hearth_palm.webp")
const REST := Vector2(280,348)
const COALS := Vector2(595,331)
const MA := Vector2(336,165)
const LEAVE := Rect2(829,17,109,35)
const TURN := Rect2(777,475,157,40)
const FIRE_SOUND := preload("res://assets/charcoal_pop.wav")

var wrist := REST
var dry := Vector2.ZERO
var palm := false
var held := false
var joined := false
var settle := 0.
var frozen := false
var keys := {}
var offset := Vector2.ZERO
var near_time := 0.
var clock := 0.
var save_age := 0.
var aside := ""
var said_left := 0.
var drying := false

func open(g)->void:
	if g.room!="home":return
	var saved:Dictionary=g.world.get("hearth_cuff",{})
	dry=Vector2.ONE if g.notes.has("warm_cuff") else Vector2(saved.get("dry",Vector2.ZERO)).clamp(Vector2.ZERO,Vector2.ONE)
	palm=saved.get("palm",false);wrist=REST;joined=false;settle=0
	release();frozen=false;near_time=0;clock=0;save_age=0;said_left=0;drying=false
	g.scene_walk.stop();g.moving=false;g.screen="hearth_cuff"
	g.renderer.queue_redraw()

func release()->void:
	held=false;keys.clear()

func keep(g)->void:
	g.world["hearth_cuff"]={"dry":dry,"palm":palm}
	save_age=0;g.persist()

func close(g)->void:
	release();g.screen="walk";keep(g)

func flip(g)->void:
	palm=not palm;near_time=0
	aside="夹缝里还有一线深色。" if palm and dry.y<.98 else "把手腕轻轻翻了过来。"
	said_left=1.4;keep(g)

func cloth()->Texture2D:
	return INSIDE if palm else OUTSIDE

func arm_box()->Rect2:
	var tex:=cloth()
	var height:=maxf(325.,(459.-wrist.y)/.43)
	var size:=Vector2(height*tex.get_width()/tex.get_height(),height)
	return Rect2(wrist-size*Vector2(.35,.57),size)

func fingertips()->Vector2:
	var box:=arm_box()
	return box.position+box.size*Vector2(.80,.095)

func heat()->float:
	return ((wrist-COALS)/Vector2(168,99)).length()

func done()->bool:
	return dry.x>=1. and dry.y>=1.

func place(g,where:Vector2)->void:
	wrist=where.clamp(Vector2(72,215),Vector2(805,435))
	if done() and not joined and fingertips().distance_to(MA)<37:
		joined=true;release()
		g.fact("warm_palms");g.play_foley(preload("res://assets/hemp_smooth.wav"))
		aside="娘把我的手包在掌心里：“你这只小火炉。”";said_left=4.7;keep(g)

func step(g,dt:float)->void:
	if frozen:return
	if joined:
		settle=move_toward(settle,1.,minf(dt,.12)*2.2);return
	var span:=minf(dt,.12)
	clock+=span;said_left=maxf(0,said_left-span)
	var direction:=Vector2(int(keys.has(KEY_RIGHT) or keys.has(KEY_D))-int(keys.has(KEY_LEFT) or keys.has(KEY_A)),int(keys.has(KEY_DOWN) or keys.has(KEY_S))-int(keys.has(KEY_UP) or keys.has(KEY_W)))
	if not direction.is_zero_approx():place(g,wrist+direction.normalized()*span*180.)
	var distance:=heat()
	var amount:=dry.y if palm else dry.x
	drying=false
	if distance<.55:
		near_time+=span
		if near_time>=.42:
			var away:=COALS.direction_to(wrist)
			if away.is_zero_approx():away=Vector2.LEFT
			place(g,COALS+away*151.);release();near_time=0
			aside="热气扑到指头，我缩了缩手。娘指着盆沿：“离炭远一点。”"
			said_left=2.7;g.play_foley(FIRE_SOUND)
		return
	near_time=0
	if amount>=1 or distance>1.30:return
	var strength:=1.-smoothstep(.90,1.30,distance)
	var next:=move_toward(amount,1.,span*.32*strength)
	if next==amount:return
	drying=true
	if palm:dry.y=next
	else:dry.x=next
	save_age+=span
	if next>=1:
		if done():
			g.fact("warm_cuff");aside="针脚也干透了。娘的手还搁在膝头，把暖意分给她吧。"
		else:aside="这一面干透了。翻过手腕，看看另一面。"
		said_left=3.
	if next>=1 or save_age>.65:keep(g)

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if frozen:return
	if joined:
		if down and k in [KEY_E,KEY_ENTER,KEY_SPACE]:close(g)
		return
	if down and k==KEY_R:flip(g);return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:
		if down:keys[k]=true
		else:keys.erase(k)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if frozen:return
	if e is InputEventMouseMotion:
		if held:place(g,p+offset)
		return
	if not e is InputEventMouseButton:return
	var on_arm:=Rect2(wrist-Vector2(63,65),Vector2(125,129)).has_point(p) or fingertips().distance_to(p)<62.
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and on_arm:flip(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:held=false;return
	if LEAVE.has_point(p):close(g);return
	if joined:
		if TURN.has_point(p):close(g)
		return
	if TURN.has_point(p):flip(g);return
	if on_arm:held=true;offset=wrist-p;keys.clear()

func wet_fold(v,box:Rect2,amount:float)->void:
	if amount<=.003:return
	var center:=Vector2(.31,.65)
	var edge:=PackedVector2Array([Vector2(.04,.69),Vector2(.19,.54),Vector2(.34,.48),Vector2(.46,.54),Vector2(.47,.60),Vector2(.40,.72),Vector2(.25,.85),Vector2(.14,.81)])
	var ink:=Color(.34,.45,.45,amount*.91)
	var blend:=PackedColorArray([ink,Color(1,1,1,0),Color(1,1,1,0)])
	for i in edge.size():
		var uv:=PackedVector2Array([center,edge[i],edge[(i+1)%edge.size()]])
		var points:=PackedVector2Array()
		for coord in uv:points.append(box.position+box.size*coord)
		v.draw_polygon(points,blend,uv,cloth())

func draw(v,g)->void:
	v.draw_texture_rect(HEARTH,Rect2(0,0,960,458),false)
	var box:=arm_box()
	var water:=1.-(dry.y if palm else dry.x)
	v.draw_texture_rect(cloth(),box,false)
	wet_fold(v,box,water)
	if drying and water>.03:
		for i in 4:
			var phase:=fposmod(clock*.77+i*.26,1.)
			var plume:=PackedVector2Array()
			for j in 13:
				var f:=j/12.
				var x:=sin(f*4.+phase*4.+i)*6.*f
				plume.append(wrist+Vector2(-11+i*6+x,-phase*43.-f*23.))
			v.draw_polyline(plume,Color(.97,.95,.88,.49*water*sin(phase*PI)),2.1,true)
	if joined:v.draw_texture_rect(HANDS,Rect2(0,0,960,458),false,Color(1,1,1,smoothstep(0,1,settle)))
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,319,66),false)
	v.label_text(Vector2(24,42),"陪娘烘袖口",26,v.CREAM,true)
	g.testimony.button(v,LEAVE,"Esc　起身")
	v.draw_rect(Rect2(0,458,960,82),Color("#40372ef5"))
	if joined:
		v.label_text(Vector2(25,493),"娘把我的手拢在掌心里：“你这只小火炉。”",19,v.CREAM)
		g.testimony.button(v,TURN,"E　起身");return
	var line:="娘把火盆让了些：“把湿袖口挪到盆沿，手心手背都要烘。”"
	if done():line="袖口干透了。把指尖轻轻挨到娘的手上。"
	elif (palm and dry.y>=1.) or (not palm and dry.x>=1.):line="这面的布色已经浅了。翻一翻，看看另一面。"
	elif drying:line="一缕白气从湿布里升起来。"
	if said_left>0:line=aside
	v.label_text(Vector2(25,489),line,18,v.CREAM)
	v.label_text(Vector2(26,520),"拖动手腕，或用方向键挪近　·　右键或 R 翻手",15,Color("#d7c8af"))
	g.testimony.button(v,TURN,"R　翻到手背" if palm else "R　翻到手心")
