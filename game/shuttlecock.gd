extends RefCounted

static var YARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/shuttle_yard.webp")
const READY:=preload("res://assets/shuttle_ready.webp")
const KICK:=preload("res://assets/shuttle_kick.webp")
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
	held.clear();destination=INF;pickup=false;moving=false

func close(g)->void:
	rest();g.screen="walk";g.persist()

func serve(g,side:int)->void:
	var w:=work(g)
	w.phase="air";w.face=side;w.x=w.player+side*23.;w.h=89.;w.vh=129.;w.vx=side*11.;w.count=0
	w.goal=1 if w.player<(RINGS[0]+RINGS[1])*.5 else 0
	if duet:partner.start(w)
	hint="看铜钱底下的影子。等毽子落回腿边，再抬脚。"
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func strike(g,side:int)->void:
	var w:=work(g)
	if w.phase=="ground":
		if absf(w.player-w.x)>51:
			hint="毽子落在那块石板上了。走到它旁边就能拾。";return
		w.phase="hand";w.face=side;hint="捡起来了。再抛一回。";g.persist();return
	if w.phase=="hand":serve(g,side);return
	if pose_time>.13:return
	w.face=side;pose_time=.31
	if w.vh>0 or w.h>102:
		hint="脚尖落空了，等它从高处往下落。";return
	var offset:float=(w.x-w.player)*side
	if offset < -13. or offset > 93.:
		hint="还隔着一步。追上铜钱底下的影子。";return
	w.vx=side*(147. if moving else 108.);w.vh=367.;w.count+=1
	hint=""
	if duet:partner.sent(g,w,side)
	else:g.world["shuttle_best"]=maxi(int(g.world.get("shuttle_best",0)),w.count)
	g.play_foley(preload("res://assets/pin_bump.wav"));g.persist()

func land(g,w:Dictionary)->void:
	w.phase="ground";w.h=0.;w.vh=0.;w.vx=0.
	g.play_foley(preload("res://assets/step_stone.wav"))
	if duet:hint=partner.dropped(w)
	elif w.count>0 and absf(w.x-float(RINGS[w.goal]))<=44:
		g.world["shuttle_rings"]=int(g.world.get("shuttle_rings",0))+1
		g.fact("shuttle_ring");hint="铜钱落进粉圈了！从这头抛起，试着踢回去。"
	else:hint="羽毛倒在石板上。走过去把它捡起来。"
	g.persist()

func advance(g,dt:float)->void:
	if g.screen!="shuttlecock" or unfocused:return
	var w:=work(g)
	var span:=minf(dt,.1)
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
	moving=absf(w.player-old)>.01
	if moving:
		stride+=absf(w.player-old)*.078
		if pose_time<=0:w.face=1 if w.player>old else -1
	if w.phase=="air":
		w.x+=w.vx*span;w.h+=w.vh*span-.5*GRAVITY*span*span;w.vh-=GRAVITY*span
		if w.x<LIMITS.x or w.x>LIMITS.y:
			w.x=clampf(w.x,LIMITS.x,LIMITS.y);w.vx*=-.4
		if duet:partner.tick(g,w,span)
		if w.h<=0:land(g,w)
	else:
		if duet:partner.tick(g,w,span)
		if w.phase=="hand":w.x=w.player+w.face*23.;w.h=89.
	g.renderer.queue_redraw()

func key(g,k:Key,down:bool)->void:
	if k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		if down:held[k]=true;destination=INF;pickup=false
		else:held.erase(k)
		return
	if not down:return
	match k:
		KEY_ESCAPE:close(g)
		KEY_J:strike(g,-1)
		KEY_L:strike(g,1)
		KEY_SPACE,KEY_E,KEY_ENTER:strike(g,int(work(g).face))

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return
	var w:=work(g)
	if EXIT.has_point(at):close(g);return
	if w.phase=="ground" and RIGHT.has_point(at) and absf(w.player-w.x)>51:
		destination=w.x;pickup=true;return
	if LEFT.has_point(at) and w.phase!="ground":strike(g,-1);return
	if RIGHT.has_point(at):strike(g,1);return
	if w.phase=="ground" and at.distance_to(Vector2(w.x,GROUND-9))<48:
		if absf(w.player-w.x)<=51:strike(g,int(w.face));return
		destination=w.x;pickup=true;return
	if w.phase=="hand" and at.distance_to(Vector2(w.x,GROUND-w.h))<38:
		strike(g,int(w.face));return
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

func feather(v,tip:Vector2,tint:Color)->void:
	var axis:=tip.normalized()
	var cross:=axis.orthogonal()
	var side1:=PackedVector2Array();var side2:=PackedVector2Array()
	for i in 9:
		var t:=i/8.
		var stem:=tip*t+cross*sin(t*PI)*1.7
		var width:=sin(pow(t,.82)*PI)*4.
		side1.append(stem+cross*width);side2.insert(0,stem-cross*width)
	side1.append_array(side2)
	v.draw_colored_polygon(side1,tint)
	v.draw_line(Vector2.ZERO,tip,tint.lightened(.52),.75,true)
	for i in range(2,8):
		var t:=i/9.;var stem:=tip*t+cross*sin(t*PI)*1.7
		v.draw_line(stem,stem+axis*3.+cross*3.*sin(t*PI),tint.darkened(.3),.65,true)

func plume(v,base:Vector2,angle:float,scale_:float)->void:
	v.draw_set_transform(base,angle,Vector2.ONE*scale_)
	feather(v,Vector2(-11,-25),Color("#91422e"));feather(v,Vector2(9,-24),Color("#e2bf82"))
	feather(v,Vector2(2,-33),Color("#b85d43"))
	v.draw_line(Vector2(-3,-6),Vector2(3,-6),Color("#643926"),3,true)
	v.draw_line(Vector2(-4,-3),Vector2(4,-3),Color("#b18b43"),3.5,true)
	v.draw_line(Vector2(-4,0),Vector2(4,0),Color("#584335"),3,true)
	v.draw_set_transform(Vector2.ZERO)

func world_prop(v)->void:
	shadow(v,PROP.get_center()+Vector2(0,12),13,.12)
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
	var shade:=Color("#20352de6")
	v.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(346,0),Vector2(346,86),Vector2(0,86)]),PackedColorArray([shade,Color(shade,0),Color(shade,0),Color(shade,0)]))
	v.label_text(Vector2(25,39),"和娘对踢花毽" if duet else "门前踢花毽",23,v.CREAM,true)
	var record_:=int(g.world.get("shuttle_best",0))
	if duet and g.world.get("shuttle_duet_best",0)>0:
		v.label_text(Vector2(27,62),"这一趟接回 %d 次　·　最多 %d 次"%[w.passes,int(g.world.get("shuttle_duet_best",0))],14,v.CREAM)
	elif not duet and record_>0:v.label_text(Vector2(27,62),"这趟 %d　·　最多连踢 %d"%[w.count,record_],14,v.CREAM)
	v.draw_rect(EXIT,Color("#2c4038ed"));v.center(EXIT.get_center()+Vector2(0,5),"Esc　回水街",14,v.CREAM)
	v.rect(0,470,960,70,Color("#2a3c34f2"))
	var caption:=hint
	if caption=="":
		match w.phase:
			"hand":caption="娘把地方让出来了。朝她那边抛起，接着往右踢。" if duet else "抛起花毽，把它一路踢进对面的粉圈。"
			"air":caption="追着影子走，等毽子落回腿边再踢。"
			"ground":caption="点地上的花毽，拾起来接着玩。"
	v.label_text(Vector2(24,497),caption,16,v.CREAM)
	v.label_text(Vector2(24,521),"点石板或 ← → 挪步　·　J 往左踢　L 往右踢",13,v.DIM)
	for i in 2:
		if i==0 and w.phase=="ground":continue
		var box:Rect2=[LEFT,RIGHT][i]
		v.draw_rect(box,Color("#dacaab") if i==1 else Color("#3f564b"))
		var label_:String=["J　往左踢","L　往右踢"][i]
		if w.phase=="hand":label_=["J　朝左抛起","L　朝右抛起"][i]
		elif w.phase=="ground":label_="拾起花毽"
		v.center(box.get_center()+Vector2(0,5),label_,16,v.INK if i==1 else v.CREAM)
