extends RefCounted

static var YARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/shuttle_yard.webp")
const PLUME:=preload("res://assets/jianzi_plume.svg")
static var READY:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/shuttle_ready.webp")
static var KICK:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/shuttle_kick.webp")
const ID:="doorstep_jianzi"
const FOOT:=Vector2(228,486)
const PROP:=Rect2(210,453,35,35)
const GROUND:=416.
const EXIT:=Rect2(824,17,109,32)
const LEFT:=Rect2(619,481,144,42)
const RIGHT:=Rect2(774,481,157,42)
const LIMITS:=Vector2(65,895)
const GRAVITY:=505.
const RINGS:=[248.,708.]
const Ink:=preload("res://shuttle_ink.gd")
var step:=preload("res://shuttle_step.gd").new()
var partner:=preload("res://shuttle_partner.gd").new()
var duet:=false
var held:Dictionary={}
var destination:=INF
var pickup:=false
var unfocused:=false
var pose_time:=0.
var stride:=0.
var hint:=""
var moving:=false

func work(g)->Dictionary:return g.world.get(partner.TABLE if duet else "shuttle_play",{})

func open(g)->void:
	duet=partner.present(g)
	if duet:partner.join(g)
	elif not g.world.has("shuttle_play"):
		g.world["shuttle_play"]={"phase":"hand","player":254.,"x":275.,"h":82.,"vx":0.,"vh":0.,"face":1,"count":0,"goal":1}
	g.scene_walk.stop();g.screen="shuttlecock"
	rest();pose_time=0;hint=""

func rest()->void:
	step.clear()
	held.clear();destination=INF;pickup=false;moving=false

func close(g)->void:
	rest();g.screen="walk";g.persist()

func goal_for(w:Dictionary)->int:
	return 1 if duet or w.player<(RINGS[0]+RINGS[1])*.5 else 0

func serve(g,side:int)->void:
	var w:=work(g)
	w.phase="air";w.face=side;w.x=w.player+side*23.;w.h=89.;w.vh=129.;w.vx=side*11.;w.count=0
	w.goal=goal_for(w)
	if duet:partner.start(w)
	hint="看铜钱底下的影子。等毽子落回腿边，再抬脚。"
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func strike(g,side:int,running:=false)->void:
	var w:=work(g)
	if w.phase=="ground":
		if absf(w.player-w.x)>51:
			hint="毽子落在那块石板上了。走到它旁边就能拾。";return
		w.phase="hand";w.goal=goal_for(w);w.face=side;hint="捡起来了。再抛一回。";g.persist();return
	if w.phase=="hand":serve(g,side);return
	if pose_time>.13:return
	w.face=side;pose_time=.31
	if w.vh>0 or w.h>102:
		hint="脚尖落空了，等它从高处往下落。";return
	if not step.near(w,side):
		hint="还隔着一步。追上铜钱底下的影子。";return
	w.vx=side*(147. if moving or running else 108.);w.vh=367.;w.count+=1
	hint=""
	if duet:partner.sent(g,w,side)
	else:g.world["shuttle_best"]=maxi(int(g.world.get("shuttle_best",0)),w.count)
	g.play_foley(preload("res://assets/pin_bump.wav"));g.persist()

func flight_left(w:Dictionary)->float:
	return (w.vh+sqrt(maxf(0.,w.vh*w.vh+2.*GRAVITY*w.h)))/GRAVITY

# Preview a clean shot only. After a rebound the new arc is checked anew.
func on_target(w:Dictionary)->bool:
	if duet or w.count<=0 or w.phase=="hand":return false
	var x:float=w.x+w.vx*flight_left(w) if w.phase=="air" else w.x
	return absf(x-float(RINGS[w.goal]))<=44.

func land(g,w:Dictionary)->void:
	step.clear()
	w.phase="ground";w.h=0.;w.vh=0.;w.vx=0.
	g.play_foley(preload("res://assets/step_stone.wav"))
	if duet:hint=partner.dropped(w)
	elif on_target(w):
		g.world["shuttle_rings"]=int(g.world.get("shuttle_rings",0))+1
		g.fact("shuttle_ring");hint="铜钱落进粉圈了！从这头抛起，试着踢回去。"
	else:hint="羽毛倒在石板上。走过去把它捡起来。"
	g.persist()

func advance(g,dt:float)->void:
	if g.screen!="shuttlecock" or unfocused:return
	var w:=work(g)
	var span:=step.tempo(self,w,minf(dt,.1))
	pose_time=maxf(0,pose_time-span)
	var axis:=float(held.has(KEY_RIGHT) or held.has(KEY_D))-float(held.has(KEY_LEFT) or held.has(KEY_A))
	var old:float=w.player
	if axis!=0:w.player=clampf(old+axis*272*span,LIMITS.x,LIMITS.y)
	elif is_finite(destination):
		w.player=move_toward(old,destination,272*span)
		if is_equal_approx(w.player,destination):
			destination=INF
			if pickup and w.phase=="ground":
				pickup=false;strike(g,int(w.face))
	elif step.holding():w.player=step.chase(self,w,span)
	moving=absf(w.player-old)>.01
	if moving:
		stride+=absf(w.player-old)*.078
		if pose_time<=0:w.face=step.side if step.holding() else (1 if w.player>old else -1)
	if w.phase=="air":
		# Stop on the exact contact, even when the next frame would carry
		# the copper base beyond the chalk line.
		var remaining:=flight_left(w)
		var flight:=minf(span,remaining)
		w.x+=w.vx*flight
		w.h=0. if flight>=remaining else w.h+w.vh*flight-.5*GRAVITY*flight*flight
		w.vh-=GRAVITY*flight
		if w.x<LIMITS.x or w.x>LIMITS.y:
			w.x=clampf(w.x,LIMITS.x,LIMITS.y);w.vx*=-.4
		if duet:partner.tick(g,w,flight)
		if w.h<=0:land(g,w)
	else:
		if duet:partner.tick(g,w,span)
		if w.phase=="hand":
			w.x=w.player+w.face*23.
			w.h=89.
			w.goal=goal_for(w)
	g.renderer.queue_redraw()

func key(g,k:Key,down:bool)->void:
	if k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		if down:held[k]=true;destination=INF;pickup=false
		else:held.erase(k)
		return
	if not down:
		step.release(self,g,k)
		return
	match k:
		KEY_ESCAPE:close(g)
		KEY_J:step.press(self,g,k,-1)
		KEY_L:step.press(self,g,k,1)
		KEY_SPACE,KEY_E,KEY_ENTER:
			var w:=work(g)
			if w.phase=="ground" and absf(w.player-w.x)>51:
				destination=w.x
				pickup=true
			else:step.press(self,g,k,int(w.face))

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		step.release(self,g,step.MOUSE)
		return
	var w:=work(g)
	if EXIT.has_point(at):close(g);return
	if w.phase=="ground" and RIGHT.has_point(at) and absf(w.player-w.x)>51:
		destination=w.x;pickup=true;return
	if LEFT.has_point(at) and w.phase!="ground":step.press(self,g,step.MOUSE,-1);return
	if RIGHT.has_point(at):step.press(self,g,step.MOUSE,1);return
	if w.phase=="ground" and at.distance_to(Vector2(w.x,GROUND-9))<48:
		if absf(w.player-w.x)<=51:strike(g,int(w.face));return
		destination=w.x;pickup=true;return
	if w.phase!="ground" and at.distance_to(Vector2(w.x,GROUND-w.h-12))<41:
		step.press(self,g,step.MOUSE,1 if duet or w.goal==1 else -1)
		return
	destination=clampf(at.x,LIMITS.x,LIMITS.y);pickup=false

func flight_trace(v,w:Dictionary)->void:
	if w.phase!="air" or w.count==0:return
	var base:=Vector2(w.x,GROUND-w.h-4)
	var velocity:=Vector2(w.vx,-w.vh)
	for i in 4:
		var a:=i*.018;var b:=(i+1)*.018
		var start:=base-velocity*a+Vector2.DOWN*.5*GRAVITY*a*a
		var end:=base-velocity*b+Vector2.DOWN*.5*GRAVITY*b*b
		v.draw_line(start,end,Color(.97,.82,.56,(4-i)*.085),1.5,true)

func shadow(v,at:Vector2,r:float,a:float)->void:
	v.draw_set_transform(at,0,Vector2(1,.22))
	for i in 3:v.draw_circle(Vector2.ZERO,r*(1.-i*.22),Color(.12,.14,.11,a),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func plume(v,base:Vector2,angle:float,scale_:float)->void:
	v.draw_set_transform(base,angle,Vector2.ONE*scale_)
	v.draw_texture_rect(PLUME,Rect2(-16,-36,32,40),false)
	v.draw_set_transform(Vector2.ZERO)

func world_prop(v)->void:
	v.shade(PROP.get_center()+Vector2(0,12),Vector2(14,4))
	plume(v,PROP.get_center()+Vector2(-2,10),.37,.94)

func chalk(v,x:float,active:bool)->void:
	var tint:=Color("#f9edc9db") if active else Color("#e8ddba6e")
	for i in 48:
		if i%12==9:continue
		var a:=TAU*i/48;var b:=TAU*(i+1)/48
		var r:=45.+sin(i*.8)*.8
		v.draw_line(Vector2(x+cos(a)*r,GROUND+sin(a)*11),Vector2(x+cos(b)*r,GROUND+sin(b)*11),tint,2 if active else 1.3,true)
	if active:
		v.draw_line(Vector2(x-10,GROUND+15),Vector2(x+7,GROUND+15),tint,1.8,true)
		v.draw_line(Vector2(x-6,GROUND+19),Vector2(x+6,GROUND+19),tint,1.2,true)

func actor(v,w:Dictionary)->void:
	var kicking:=pose_time>0
	var sprite:=KICK if kicking else READY
	var bounce:=sin(stride)*2.5 if moving else 0.
	var height:=202.+(absf(bounce)*.65 if moving else 0.)
	var size_:=Vector2(sprite.get_width(),sprite.get_height())*height/sprite.get_height()
	var pose_anchor:=.54 if kicking else .5
	shadow(v,Vector2(w.player,GROUND+1),31,.08)
	v.draw_set_transform(Vector2(w.player,GROUND-absf(bounce)),0,Vector2(-w.face,1))
	v.draw_texture_rect(sprite,Rect2(-size_*Vector2(pose_anchor,1),size_),false)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	var w:=work(g)
	v.draw_texture_rect(YARD,Rect2(0,0,960,540),false)
	if duet:partner.draw(v,self,w)
	else:
		for i in 2:chalk(v,RINGS[i],i==w.goal)
	shadow(v,Vector2(w.x,GROUND+1),lerpf(9.,16.,minf(w.h/225.,1.)),lerpf(.16,.05,minf(w.h/225.,1.)))
	actor(v,w);flight_trace(v,w)
	var tilt:=clampf(w.vx*.0024+w.vh*.0006,-.57,.57) if w.phase=="air" else (.98 if w.phase=="ground" else -.08)
	plume(v,Vector2(w.x,GROUND-w.h-3),tilt,1.2)
	Ink.draw(v,g,self,w)
