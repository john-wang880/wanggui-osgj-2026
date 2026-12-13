extends RefCounted

static var LOW:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_pounce_low.webp")
static var AIR:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_pounce_air.webp")
const Shed:=preload("res://net_shed_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Mist:=preload("res://town_chart_art.gd")
const HOPPER := preload("res://assets/reed_hopper.webp")
static var MAT: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/cat_reed_mat.webp")
const SHADE := preload("res://assets/foot_shadow.tres")
const REED := preload("res://assets/paper_rustle.wav")
const BUTTON := Rect2(602,17,168,34)
const EXIT := Rect2(818,17,118,37)
const AREA := Rect2(111,124,742,279)
const FLOOR := 392.
enum Mood { WATCH, CROUCH, LEAP, PIN, REST }
var mood := Mood.WATCH
var origin := "walk"
var paw := Vector2.ZERO
var body_x := 0.
var side := 1.
var aim := Vector2.ZERO
var toy := Vector2.ZERO
var speed := Vector2.ZERO
var launch := Vector2.ZERO
var jump_at := Vector2.ZERO
var land := Vector2.ZERO
var clock := 0.
var life := 0.
var seen_motion := 0.
var grip := false
var pinned := false
var returning := false
const GIVE:=.59
var slack := 0.
var lowering := 0.
var frozen := false
var held := {}
var words := ""

func present(g)->bool:
	return g.room=="street" and (g.bell_cat.room=="" or (g.bell_cat.room=="street" and g.bell_cat.foot.distance_to(g.Wharf.MAT)<48))

func menu(g,id:String)->void:
	if present(g) and (id=="perch" or (id=="basket" and g.world.get("cat_home",false))):
		g.options.append(["用草蚱蜢逗一逗橘子","pounce:open"])

func open(g,back:="walk")->void:
	if not present(g):return
	origin=back;g.scene_walk.stop();g.screen="cat_pounce"
	paw=Vector2(392,FLOOR);body_x=293.;side=1.;aim=Vector2(700,181);toy=aim;speed=Vector2.ZERO
	clock=0.;life=0.;seen_motion=0.;slack=0.;pinned=false;returning=false;frozen=false;mood=Mood.WATCH
	rest_input()
	words="草叶编的蚱蜢还挂在细线上。橘子朝它转过脸来。"

func rest_input()->void:
	grip=false;held.clear();lowering=0.

func leave(g)->void:
	rest_input();g.screen=origin

func move_rod(at:Vector2)->void:
	var next:=at.clamp(AREA.position,AREA.end)
	if returning or aim.distance_to(next)>1.:
		returning=false
		seen_motion=2.5
		held.erase(KEY_E);held.erase(KEY_SPACE)
	aim=next

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if frozen:return
	if e is InputEventMouseMotion:
		if grip:move_rod(at)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:grip=false;return
	if EXIT.has_point(at):leave(g);return
	if at.y<459.:
		grip=true;move_rod(at)

func key(g,k:Key,down:bool)->void:
	if frozen:return
	if k==KEY_ESCAPE and down:leave(g);return
	if k in [KEY_E,KEY_SPACE]:
		if down and mood==Mood.PIN:held[k]=true
		else:held.erase(k)
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		if down:held[k]=true
		else:held.erase(k)

func axis(a:Key,b:Key,c:Key,d:Key)->float:
	return float(held.has(a) or held.has(b))-float(held.has(c) or held.has(d))

func reach()->Vector2:
	return aim.lerp(paw,lowering)

# Let the cat drive the toy while the line is loose. Moving the rod
# anywhere during the return takes up the line at the current velocity.
func bounce(dt:float)->void:
	speed.y+=1020.*dt
	toy+=speed*dt
	if toy.x<AREA.position.x or toy.x>AREA.end.x:
		toy.x=clampf(toy.x,AREA.position.x,AREA.end.x)
		speed.x*=-.56
	if toy.y>=FLOOR:
		toy.y=FLOOR
		speed*=Vector2(.72,-.41)
		if absf(speed.y)<21.:
			speed=Vector2.ZERO
			returning=false
	aim=toy

func step(g,dt:float)->void:
	clock+=dt;life+=dt;seen_motion=maxf(0.,seen_motion-dt)
	var dir:=Vector2(axis(KEY_D,KEY_RIGHT,KEY_A,KEY_LEFT),axis(KEY_S,KEY_DOWN,KEY_W,KEY_UP))
	if dir!=Vector2.ZERO:move_rod(aim+dir.normalized()*370.*dt)
	if returning:bounce(dt)
	elif pinned:toy=paw
	else:
		var before:=toy
		speed+=(aim-toy)*91.*dt
		speed*=exp(-10.*dt)
		toy+=speed*dt
		if toy.y>FLOOR:toy.y=FLOOR;speed.y=-absf(speed.y)*.28
		if before.distance_to(toy)>dt*48:seen_motion=2.5
	match mood:
		Mood.WATCH:
			if seen_motion<=0.:return
			if absf(toy.x-body_x)>55:side=signf(toy.x-body_x)
			paw=Vector2(body_x+side*99.,FLOOR)
			if toy.y<207.:return
			if absf(toy.x-paw.x)>230.:
				body_x=move_toward(body_x,clampf(toy.x-side*175.,145.,815.),dt*103.)
				paw=Vector2(body_x+side*99.,FLOOR)
			else:
				mood=Mood.CROUCH;life=0.;words="它压低了前爪，尾尖轻轻一动。"
		Mood.CROUCH:
			if toy.y<186. or absf(toy.x-paw.x)>287.:
				mood=Mood.WATCH;life=0.;words="草蚱蜢荡得远，它抬头看了一眼。";return
			if life>=.42:
				launch=paw;jump_at=toy+speed.limit_length(170.)*.12
				jump_at=jump_at.clamp(Vector2(95,211),Vector2(868,FLOOR))
				land=Vector2(clampf(jump_at.x+side*12.,100.,866.),FLOOR)
				mood=Mood.LEAP;life=0.;words="它盯准草蚱蜢，伸出两只白爪扑了过去。";g.play_foley(REED)
		Mood.LEAP:
			var t:=minf(life/.70,1.)
			if t<.64:
				var u:=t/.64
				paw=launch.lerp(jump_at,u)-Vector2(0,23.*sin(u*PI))
			else:
				var u:=(t-.64)/.36
				paw=jump_at.lerp(land,u)-Vector2(0,9.*sin(u*PI))
			body_x=paw.x-side*99.
			if not pinned and t>.31 and paw.distance_to(toy)<24.:
				pinned=true;toy=paw;speed=Vector2.ZERO;g.play_foley(g.cat_greeting.PURR)
			if pinned:toy=paw
			if t>=1.:
				life=0.
				if pinned:
					mood=Mood.PIN;slack=0.;words="白爪把蚱蜢按住了。把草梢放低，给它松一截线。"
				else:
					mood=Mood.REST;words="扑空了。它舔了舔爪子，还等着再来。"
		Mood.PIN:
			var give:=held.has(KEY_E) or held.has(KEY_SPACE)
			lowering=move_toward(lowering,1. if give else 0.,dt*3.5)
			var tip:=reach()
			var loose:bool=tip.y>FLOOR-36. and absf(tip.x-paw.x)<95.
			slack=slack+dt if loose else 0.
			if slack>GIVE:
				aim=tip;lowering=0.;held.erase(KEY_E);held.erase(KEY_SPACE)
				pinned=false;mood=Mood.REST;life=0.;seen_motion=0.;toy=paw
				returning=true;aim=paw;speed=Vector2(251.*side,-224.)
				if g.world.get("cat_home",false):
					g.fact("cat_hopper_mat");words="橘子松开白爪，把草蚱蜢拨回我的脚边。"
				else:
					g.fact("cat_hopper_shelf");words="它把蚱蜢拨到架沿，伸爪探那只矮凳。凳脚还压在绳篓下。" if not g.world.get("basket_aside",false) else "它把蚱蜢拨到架沿，伸爪试了试矮凳。"
				g.persist()
		Mood.REST:
			if life>1.05:mood=Mood.WATCH;life=0.;seen_motion=0.

func advance(g,dt:float)->void:
	if g.screen!="cat_pounce" or frozen:return
	var left:=minf(dt,.25)
	while left>.00001:
		var slice:=minf(left,1./90.);step(g,slice);left-=slice
	g.renderer.queue_redraw()

func cat(v)->void:
	var flying:=mood==Mood.LEAP
	var tex:Texture2D=AIR if flying else LOW
	var width:=284. if flying else 253.
	if mood==Mood.CROUCH:width+=sin(life*13.)*2.6
	var size:=tex.get_size()*width/tex.get_width()
	var anchor:=Vector2(.979,.41) if flying else Vector2(.948,.904)
	if not flying and mood!=Mood.CROUCH:size.y+=sin(clock*3.)*1.7
	var shadow:=Rect2(body_x-98.,FLOOR-8.,193.,18.)
	v.draw_texture_rect(SHADE,shadow,false,Color(1,1,1,.65 if flying else .96))
	v.draw_set_transform(paw,0.,Vector2(side,1))
	v.draw_texture_rect(tex,Rect2(-size*anchor,size),false)
	v.draw_set_transform(Vector2.ZERO)

func grass(v)->void:
	if not pinned:
		var height:=clampf((FLOOR-toy.y)/150.,0.,1.)
		v.draw_texture_rect(SHADE,Rect2(toy.x-25.,FLOOR+3.,50.,11.),false,Color(1,1,1,.91-height*.78))
	Light.wash(v,toy,Vector2(40,32),0.,Color("#ffec7b69"))
	var angle:=clampf(speed.x*.0015,-.38,.38)
	if returning:angle+=clampf(speed.y*.002,-.36,.36)*side
	v.draw_set_transform(toy,angle,Vector2.ONE)
	v.draw_texture_rect(HOPPER,Rect2(-38,-24,76,46),false)
	v.draw_set_transform(Vector2.ZERO)

func line_and_rod(v)->void:
	var give:=clampf(slack/GIVE,0.,1.) if mood==Mood.PIN else 0.
	var tip:=reach()+Vector2(10.+34.*side*give,-86.+57.*give)
	if returning:
		var start:=paw+Vector2(10.+34.*side,-29.)
		tip=start.lerp(Vector2(aim.x+10.,FLOOR-86.),clampf(life*1.65,0.,1.))
	var knots:=PackedVector2Array()
	var droop:=clampf(104.-tip.distance_to(toy),4.,51.)
	for i in 25:
		var t:=i/24.
		knots.append(tip.lerp(toy+Vector2(7,-2),t)+Vector2(6.+11.*give*side,droop)*sin(t*PI))
	v.draw_polyline(knots,Color("#514a39bc"),2.1,true)
	v.draw_polyline(knots,Color("#eee0b6ed"),.95,true)
	var rod:=PackedVector2Array()
	for i in 19:
		var t:=i/18.
		rod.append(tip.lerp(Vector2(986,136),t)-Vector2(0,sin(t*PI)*46.))
	for i in range(1,rod.size()):
		var w:=1.7+i*.27
		v.draw_line(rod[i-1],rod[i],Color("#685332"),w+1.4,true)
		v.draw_line(rod[i-1]-Vector2(0,.6),rod[i]-Vector2(0,.6),Color("#baaa70"),w-1.,true)
		if i%4==0:v.draw_circle(rod[i],w*.58,Color("#78714e"))

func draw(v,g)->void:
	v.draw_texture_rect(MAT if g.world.get("cat_home",false) else g.cat_greeting.SHED,Rect2(0,0,960,540),false)
	line_and_rod(v)
	if pinned:grass(v)
	cat(v)
	if not pinned:grass(v)
	if mood==Mood.PIN:
		var fraction:=clampf(slack/GIVE,0.,1.)
		var arc_pivot:=paw+Vector2(0,5)
		v.draw_arc(arc_pivot,34.,.44,PI-.44,30,Color("#2b2d21cb"),4.,true)
		v.draw_arc(arc_pivot,34.,.44,PI-.44,30,Shed.GOLD,1.5,true)
		var end:=lerpf(PI-.44,.44,fraction)
		if fraction>0.:v.draw_arc(arc_pivot,34.,end,PI-.44,30,Shed.JADE,3.3,true)
		var seed:=arc_pivot+Vector2.from_angle(end)*34.
		Light.wash(v,seed,Vector2(18,18),0.,Color("#ffebb580"))
		Ink.drop(v,seed,Shed.JADE if fraction>0. else Shed.GOLD,6.)
	Ink.wash(v,Vector2(913,25),Vector2(143,64),.93)
	Ink.action(v,EXIT,"Esc","收竿",false,Shed.CREAM)
	Mist.mist(v,Rect2(0,412,960,77),Color(Shed.NIGHT,0),Color(Shed.NIGHT,.95))
	Mist.mist(v,Rect2(0,489,960,51),Color(Shed.NIGHT,.95),Color("#08181b"))
	Ink.drop(v,Vector2(27,475),Shed.GOLD,5.)
	v.label_text(Vector2(42,482),words,19,Shed.CREAM,true)
	var how:="拖一拖草梢，或按方向键让它荡起来"
	if returning:how="伸竿接回来，或等它落稳"
	if mood==Mood.PIN:how="点白爪，或按住 E 松线" if slack==0. else "再等一会儿，它要松爪了"
	v.label_text(Vector2(42,518),how,16,Shed.GOLD,true)
