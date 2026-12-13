extends RefCounted

const Trim:=preload("res://hands_ink.gd")

static var HEARTH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mothers_brazier.webp")
static var HANDS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/warm_palms.webp")
static var OUTSIDE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/hearth_back.webp")
static var INSIDE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/hearth_palm.webp")
const Light:=preload("res://room_light.gd")
const HEM_Y:=459.
const BELOW_WRIST:=.43
const ARM_HEIGHT:=325.
const REST := Vector2(280,348)
const COALS := Vector2(595,331)
const MA := Vector2(336,165)
const LEAVE := Rect2(829,17,109,35)
const WALK := Rect2(581,475,183,40)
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
var grip := Vector2.ZERO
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
	held=false
	palm=not palm;near_time=0
	aside="夹缝里还有一线深色。" if palm and dry.y<.98 else "把手腕轻轻翻了过来。"
	said_left=1.4;keep(g)

func cloth()->Texture2D:
	return INSIDE if palm else OUTSIDE

func arm_box()->Rect2:
	var tex:=cloth()
	var height:=maxf(ARM_HEIGHT,(HEM_Y-wrist.y)/BELOW_WRIST)
	var size:=Vector2(height*tex.get_width()/tex.get_height(),height)
	return Rect2(wrist-size*Vector2(.35,1.-BELOW_WRIST),size)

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

func can_leave_together(g)->bool:
	var hand=g.mother_walk.hand
	return joined and settle>=1. and not hand.joined(g) and hand.within_reach(g)

func stand_together(g)->void:
	if not can_leave_together(g):return
	close(g)
	g.mother_walk.hand.take(g)

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if frozen:return
	if joined:
		if down and k in [KEY_E,KEY_ENTER,KEY_SPACE]:close(g)
		elif down and k==KEY_U:stand_together(g)
		return
	if down and k==KEY_R:flip(g);return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:
		if down:keys[k]=true
		else:keys.erase(k)

func on_hand(p:Vector2)->bool:
	var tip:=fingertips()
	var along:=Geometry2D.get_closest_point_to_segment(p,wrist,tip)
	return p.distance_to(along)<53. or p.distance_to(tip)<62. or Rect2(wrist-Vector2(63,65),Vector2(125,129)).has_point(p)

# The cloth stretches as the wrist rises. Keep the spot under the cursor
# fixed while the hem at y=459 stays below the picture.
func follow(p:Vector2)->Vector2:
	var height:=maxf(ARM_HEIGHT,(HEM_Y-p.y)/(BELOW_WRIST-grip.y))
	return p-grip*height

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if frozen:return
	if e is InputEventMouseMotion:
		if held:place(g,follow(p))
		return
	if not e is InputEventMouseButton:return
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and not joined and on_hand(p):
		flip(g)
		return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:held=false;return
	if LEAVE.has_point(p):close(g);return
	if joined:
		if TURN.has_point(p):close(g)
		elif WALK.has_point(p) or ((p-Vector2(494,213))/Vector2(208,107)).length()<=1.:stand_together(g)
		return
	if TURN.has_point(p):flip(g);return
	if on_hand(p):
		held=true
		grip=(p-wrist)/arm_box().size.y
		keys.clear()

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

func firelight(v)->void:
	var warmth:=1.-smoothstep(.55,1.30,heat())
	if warmth>0.:
		var side:=wrist.direction_to(COALS)
		var warning:=clampf(near_time/.42,0.,1.)
		var glint:=.24+.028*sin(clock*11.)+.022*sin(clock*17.)
		var glow:=Color("#ffac51").lerp(Color("#ff481b"),warning)
		glow.a=warmth*(glint+warning*.32)
		Light.wash(v,wrist+side*24.,Vector2(69,47),-1.,glow)
		if warning>0.:
			for i in 3:
				var point:=wrist+Vector2(-18+17*i+sin(warning*5.+i)*7,-68*warning-9*i)
				Light.wash(v,point,Vector2(4,12),.34,Color("#ff9933",sin(warning*PI)*.83))
				v.draw_circle(point,1.4,Color("#fff8c7",sin(warning*PI)))
	if done():
		var reach:=1.-smoothstep(40.,310.,fingertips().distance_to(MA))
		Light.wash(v,MA,Vector2(70,38),.18,Color("#ffbc66",.19+.055*sin(clock*4.)+reach*.22))

func draw(v,g)->void:
	v.draw_texture_rect(HEARTH,Rect2(0,0,960,458),false)
	var box:=arm_box()
	var water:=1.-(dry.y if palm else dry.x)
	v.draw_texture_rect(cloth(),box,false)
	wet_fold(v,box,water)
	if not joined:firelight(v)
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
	Trim.frame(v,"陪娘烘袖口",LEAVE,456,true)
	if joined:
		Trim.line(v,500,"娘把我的手拢在掌心里：“你这只小火炉。”")
		if can_leave_together(g):Trim.action(v,WALK,"U","牵着娘一起走")
		Trim.action(v,TURN,"E","起身")
		return
	var line:="娘把火盆让了些：“把湿袖口挪到盆沿，手心手背都要烘。”"
	if done():line="袖口干透了。把指尖轻轻挨到娘的手上。"
	elif (palm and dry.y>=1.) or (not palm and dry.x>=1.):line="这面的布色已经浅了。翻一翻，看看另一面。"
	elif drying:line="一缕白气从湿布里升起来。"
	if said_left>0:line=aside
	if near_time>0:line="烫！往盆沿退一点。"
	Trim.line(v,485,line)
	v.label_text(Vector2(40,519),"拖动手掌，或用方向键挪近　·　右键也能翻手",16,Trim.Quay.GOLD,true)
	Trim.Ink.action(v,TURN,"R","翻到手背" if palm else "翻到手心",water<=0. and not done(),Trim.Quay.GOLD)
