extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const PAPER:=preload("res://assets/swallow_kite.webp")
const REEL:=preload("res://assets/kite_reel.webp")
const ID:="kite_rail"
const SIGHT:="红尾巴越过了柳梢。家里的后窗也望得见。"
const ITEM:="桥头的纸燕"
const FOOT:=Vector2(603,511)
const PROP:=Rect2(591,453,66,38)
const PAY:=Rect2(373,486,105,39)
const REEL_IN:=Rect2(480,486,94,39)
const LINE_START:=Vector2(402,478)
const LINE_LENGTH:=144
const SPOOL:=Rect2(390,463,168,23)
const SHORT:=28.
const LONG:=172.
var willow:=preload("res://kite_willow.gd").new()
var memory:=preload("res://kite_memory.gd").new()
var cord:=SHORT
var height:=0.
var pull:=0.
var phase:=0.
var aslant:=0.
var winding:=0
var mouse_hold:=false
var spool_target:=INF
var unfocused:=false
var grip:=Vector2.INF
var finger:=Vector2.ZERO
var previous_grip:=-1
var previous_mark:=-1
const DECK:=Rect2(539,464,420,98)

func steering()->bool:return grip.is_finite()

func tending()->bool:
	return steering() or mouse_hold or winding!=0

# Update the overlay only as the knot moves or the pointer changes
# direction. A stationary hand at the bridge end can keep the same ink.
func knot()->int:
	return roundi((cord-SHORT)/(LONG-SHORT)*LINE_LENGTH)

func aim_reel(x:float)->void:
	var fraction:=clampf((x-LINE_START.x)/LINE_LENGTH,0.,1.)
	spool_target=lerpf(SHORT,LONG,fraction)
	winding=int(signf(spool_target-cord))

func changed_grip()->bool:
	var current:=-1
	var mark:=-1
	if is_finite(spool_target):
		mark=roundi(inverse_lerp(SHORT,LONG,spool_target)*LINE_LENGTH)
	if steering() or winding!=0 or mark>=0:
		current=knot()*3+winding+1
		if steering():current+=3*145
	if previous_grip==current and previous_mark==mark:return false
	previous_mark=mark
	previous_grip=current
	return true

func steer(g,keyboard:Vector2)->Vector2:
	if not steering():return keyboard
	if not can_take(g) or not keyboard.is_zero_approx():
		release()
		return keyboard
	var dx:=finger.x-grip.x
	if (g.hero.x>=929 and dx>0) or (g.hero.x<=554 and dx<0):return Vector2.ZERO
	return Vector2(signf(dx)*smoothstep(10.,76.,absf(dx)),0.)

func can_take(g)->bool:
	return held(g) and not unfocused and g.screen=="walk" and DECK.has_point(g.hero) and not g.hold \
		and not g.minimap.expanded and not g.minimap.map_key_down and not g.egret_run.active() \
		and not g.handoff.dragging and not g.mother_walk.hand.joined(g) and not g.punt.aboard(g)

func on_screen(g)->Vector2:
	return (center_of(g)-g.cam)*g.zoom_factor

func reach(g,at:Vector2)->bool:
	if not can_take(g):return false
	return ((at-on_screen(g))/Vector2(49,35)).length()<=1.

func point(at:Vector2)->void:
	finger=at
	var dy:=finger.y-grip.y
	winding=1 if dy< -19 else (-1 if dy>19 else 0)

func held(g)->bool:return g.active=="kite" and g.room=="street" and g.world.get("swallow_kite",false)

func release()->void:
	winding=0;mouse_hold=false;grip=Vector2.INF;spool_target=INF

func fold()->void:
	memory.clear();willow.clear();release();cord=SHORT;height=0;pull=0;phase=0;aslant=0

func restore(g)->void:
	fold();unfocused=false
	if not held(g):return
	var saved:Dictionary=g.world.get("kite_flight",{})
	cord=clampf(float(saved.get("cord",SHORT)),SHORT,LONG)
	height=clampf(float(saved.get("height",0.)),0.,cord)
	pull=clampf(float(saved.get("pull",0.)),0,1);phase=fposmod(float(saved.get("phase",0.)),TAU)
	aslant=clampf(float(saved.get("slant",0.)),-.3,.3)

func keep(g)->void:
	if held(g) and (height>1 or cord>SHORT+1):
		g.world["kite_flight"]={"cord":cord,"height":height,"pull":pull,"phase":phase,"slant":aslant}
	else:
		g.world.erase("kite_flight")
		if not held(g):fold()

func borrow(g)->void:
	if g.world.get("swallow_kite",false):return
	g.world["swallow_kite"]=true;g.active="kite";fold()
	g.scene_walk.stop();g.refresh_sketch_spots();g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()
	g.say("阿澄","娘糊的纸燕还靠在桥栏上。红尾巴朝西飘，风从东边来。","往东跑，按住空格放线。也可以捏住纸燕，往右上拖。")

func step(g,displacement:Vector2,dt:float)->void:
	if not held(g) or unfocused or g.screen!="walk" or dt<=0:return
	var open_span:float=smoothstep(532.,661.,g.hero.x)*(1.-smoothstep(883.,1010.,g.hero.x))
	var wind:float=.09+open_span*(.48+.1*sin(phase*.97))
	var into_wind:float=displacement.x/(g.SPEED*dt)
	var lift:=clampf(wind+into_wind*.82,0.,1.)
	var change:=float(winding)*dt*(115. if winding>0 else 109.)
	if is_finite(spool_target):
		cord=move_toward(cord,spool_target,absf(change))
		if cord==spool_target:winding=0
	else:
		cord=clampf(cord+change,SHORT,LONG)
	phase=fposmod(phase+dt*(1.2+lift*2.4),TAU)
	pull=lerpf(pull,lift,1.-exp(-dt*3.8))
	# Paying line into slack air lowers the nose. Reeling supplies brief tension.
	var taut:=clampf((pull-.27)/.70,0.,1.)
	if winding>0:taut*=smoothstep(.17,.66,pull)
	elif winding<0:taut=minf(1.,taut+.18)
	var lift_to:=cord*.84*taut
	height=clampf(move_toward(height,lift_to,dt*(124. if lift_to>height else 58.)),0.,cord)
	aslant=lerpf(aslant,clampf((.56-pull)*.30+sin(phase)*.10,-.26,.27),1.-exp(-dt*4))
	willow.step(g,dt)
	if g.notes.has("kite_span"):return
	memory.sample(g.hero.x,height,aslant,dt)
	if height>105 and g.hero.x>630 and g.hero.x<900:
		memory.save(g,height,aslant)
		g.fact("kite_span");g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()
		g.alert(SIGHT,3)

func control(g,e:InputEvent)->bool:
	if is_finite(spool_target):
		if e is InputEventMouseMotion:
			aim_reel(g.renderer.make_input_local(e).position.x)
			return true
		if e is InputEventMouseButton:
			if (e.button_index==MOUSE_BUTTON_LEFT and not e.pressed) or e.button_index==MOUSE_BUTTON_RIGHT:
				release();g.persist()
			return true
		if e is InputEventKey and e.pressed and not e.echo:release()
	if steering():
		if e is InputEventMouseMotion:
			point(g.renderer.make_input_local(e).position)
			return true
		if e is InputEventMouseButton:
			if not e.pressed or e.button_index==MOUSE_BUTTON_RIGHT:
				release();g.persist()
			return true
		if e is InputEventKey and e.pressed:release()
	if not held(g) or g.screen!="walk" or g.minimap.expanded or g.hold:return false
	if memory.follow(g,e):return true
	if e is InputEventKey:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k not in [KEY_SPACE,KEY_Z]:return false
		if e.echo or unfocused:return true
		var direction:=1 if k==KEY_SPACE else -1
		if e.pressed:winding=direction;mouse_hold=false
		elif winding==direction:release();g.persist()
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if mouse_hold and not e.pressed:release();g.persist();return true
		if not e.pressed or unfocused:return false
		var at:Vector2=g.renderer.make_input_local(e).position
		if willow.pinched(g,at):
			g.scene_walk.stop();g.scene_walk.hover_id=""
			winding=-1;mouse_hold=true
			return true
		if SPOOL.has_point(at):
			g.scene_walk.stop();g.scene_walk.hover_id=""
			mouse_hold=true
			aim_reel(at.x)
			return true
		if PAY.has_point(at) or REEL_IN.has_point(at):
			winding=1 if PAY.has_point(at) else -1;mouse_hold=true;return true
		if reach(g,at):
			g.scene_walk.stop()
			g.scene_walk.hover_id=""
			grip=at;point(at)
			return true
	return false

func prop(v)->void:
	v.shade(PROP.get_center()+Vector2(3,17),Vector2(34,5))
	v.draw_texture_rect(PAPER,PROP,false)
	v.draw_texture_rect(REEL,Rect2(PROP.end-Vector2(10,7),Vector2(16,8)),false)

func body(v,where:Vector2,width:float,angle:float)->void:
	v.draw_set_transform(where,angle,Vector2.ONE)
	var size_:=Vector2(width,width*PAPER.get_height()/PAPER.get_width())
	v.draw_texture_rect(PAPER,Rect2(-size_*.5,size_),false)
	v.draw_set_transform(Vector2.ZERO)

func hand_offset(g)->Vector2:return Vector2(-17 if g.facing==1 else 17,-38)

func drift_at(taut:float)->float:
	return sqrt(maxf(0.,cord*cord-height*height))*(.25+.6*taut)

func center_of(g)->Vector2:
	var taut:=clampf(pull*1.3,0,1)
	return g.drawn_hero+hand_offset(g)+offset_from_hand(g,taut,drift_at(taut))

func offset_from_hand(g,taut:float,drift:float)->Vector2:
	# A short, slack kite is carried beside the hip, clear of the walker.
	var slack:=(1.-smoothstep(.0,.69,pull))*(1.-smoothstep(30.,66.,cord))
	var side:=signf(hand_offset(g).x)
	return Vector2(lerpf(-drift-8*sin(phase)*taut,21.*side,slack),19-height)

func ribbon_root(at:Vector2,side:int)->Vector2:
	var width:=68.-height*.065
	return at+Vector2(side*width*.35,width*.07).rotated(aslant)

func ribbon_offset(side:int,t:float,taut:float)->Vector2:
	return Vector2(-19*t*taut+sin(phase*2-t*5+side)*4*t,t*(20+height*.10))

func ribbon_tip(at:Vector2,side:int)->Vector2:
	return ribbon_root(at,side)+ribbon_offset(side,1.,clampf(pull*1.3,0,1))

func world(v,g)->void:
	if not g.world.get("swallow_kite",false):prop(v);return
	if not held(g):return
	var hand:Vector2=g.drawn_hero+hand_offset(g)
	var taut:=clampf(pull*1.3,0,1)
	var drift:=drift_at(taut)
	var at:=hand+offset_from_hand(g,taut,drift)
	var size_:=68.-height*.065
	var sag:=lerpf(5.,20.,1.-taut)+maxf(0,cord-height-drift)*.18
	var strand:=PackedVector2Array()
	for i in 18:
		var t:=float(i)/17
		strand.append(hand.lerp(at,t)+Vector2(0,4*t*(1-t)*sag))
	v.draw_polyline(strand,Color("#503e2caa"),2,true)
	v.draw_polyline(strand,Color("#f7dda4"),.95,true)
	for i in [-1,1]:
		var tail:=PackedVector2Array()
		var start:=ribbon_root(at,i)
		for j in 12:tail.append(start+ribbon_offset(i,float(j)/11,taut))
		v.draw_polyline(tail,Color("#a34d37"),2.8,true)
	body(v,at,size_,aslant)
	willow.paint(v,g,at)
	memory.guide(v,g)
	if can_take(g) and not tending() and cord<=SHORT+1 and not g.moving and not g.notes.has("kite_span"):
		var path:=PackedVector2Array([at+Vector2(29,-4),at+Vector2(47,-9),at+Vector2(64,-23),at+Vector2(71,-34)])
		v.draw_polyline(path,Color("#092521c4"),3.4,true)
		v.draw_polyline(path,Color("#ffe8ac"),1.5,true)
		var tip:=path[-1]
		v.draw_colored_polygon(PackedVector2Array([tip+Vector2(4,-6),tip+Vector2(-7,-1),tip,tip+Vector2(3,7)]),Color("#ffe6b1"))
		var guide:=at+Vector2(97,-53)
		Ink.wash(v,guide,Vector2(101,32),.94)
		v.center(guide+Vector2(0,5),"往右上拖纸燕",15,v.CREAM,true)

func flight(v,g)->void:
	var mid:=Vector2(480,505)
	Ink.wash(v,mid,Vector2(223,50),.93)
	var left:=Vector2(408,516)
	var tie:=left+Vector2(knot(),0)
	v.draw_line(left,left+Vector2(144,0),Color("#a1cebe8a"),1.5,true)
	if tie!=left:v.draw_line(left,tie,Ink.HONEY,1.6,true)
	for side in [-1,1]:
		var at:=mid+Vector2(side*105,1)
		var tint:=Ink.HONEY if winding==side else Ink.GREEN
		v.center(at+Vector2(0,5),"下收" if side<0 else "上放",16,tint,true)
		Ink.drop(v,mid+Vector2(side*72,11),Ink.GREEN,2.)
	Ink.drop(v,tie,Color("#a4422b"),6.)
	Ink.drop(v,tie,Ink.HONEY,4.)
	v.center(mid-Vector2(0,3),"下拖收柳叶" if willow.ribbon!=0 else "松手停步",15,Ink.HONEY if willow.ribbon!=0 else v.CREAM,true)
	sighting(v,g)

func sighting(v,g)->void:
	if g.notice_time>0 and g.notice in [SIGHT,willow.WORDS]:
		var words:=Vector2(480,447)
		Ink.wash(v,words,Vector2(245,30),.91)
		v.center(words+Vector2(0,6),g.notice,16,v.CREAM,true)

func hud(v,g)->void:
	if not held(g) or g.minimap.expanded:return
	var center:=Vector2(474,505)
	Ink.wash(v,center,Vector2(174,61),.95)
	var left:=LINE_START
	var right:=left+Vector2(LINE_LENGTH,0)
	var at:=left+Vector2(knot(),0)
	v.draw_line(left,right,Color("#a1cebeae"),1.4,true)
	if at!=left:v.draw_line(left,at,Ink.HONEY,1.7,true)
	for mark in [left,right]:Ink.drop(v,mark,Ink.GREEN,3.)
	if is_finite(spool_target):
		var mark:=left.lerp(right,inverse_lerp(SHORT,LONG,spool_target))
		v.draw_line(at,mark,Color("#fff3b9ce"),1.7,true)
		v.draw_arc(mark,10.,0.,TAU,28,Ink.HONEY,1.5,true)
	Ink.drop(v,at,Color("#702110"),8.)
	Ink.drop(v,at,Ink.HONEY,5.7)
	Ink.drop(v,at,Color("#dc6b41"),3.)
	Ink.action(v,PAY,"空格","放线",winding>0,Ink.HONEY)
	Ink.action(v,REEL_IN,"Z","收线",winding<0,Ink.GREEN)
	if winding!=0:
		var tip:=at+Vector2(winding*11,0)
		v.draw_polyline(PackedVector2Array([tip-Vector2(winding*4,3),tip,tip-Vector2(winding*4,-3)]),Ink.HONEY,1.6,true)
