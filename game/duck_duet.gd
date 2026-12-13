extends RefCounted

static var IVORY: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/ivory_duck.webp")
const ENTRY:=Rect2(520,15,151,34)
const RETURN:=Rect2(812,16,128,35)
const REMATCH:=Rect2(756,471,178,44)
const AMBER:=Color("#e8ac65")
const INDIGO:=Color("#a6c7f2")
const NAMES:=["枣木鸭","白头鸭"]

class Racer:
	var pos:=Vector2.ZERO
	var speed:=Vector2.ZERO
	var aim:=Vector2.RIGHT
	var gates:=0
	var strokes:=0
	var finish:=-1.
	var held:=false
	var charge:=0.
	var ready:=false
	var wake:=PackedVector2Array()
	func store()->Dictionary:
		return {"p":pos,"v":speed,"aim":aim,"gates":gates,"strokes":strokes,"finish":finish,"ready":ready}
	func restore(d:Dictionary,start:Vector2)->void:
		pos=d.get("p",start);speed=d.get("v",Vector2.ZERO);aim=d.get("aim",Vector2.RIGHT)
		gates=int(d.get("gates",0));strokes=int(d.get("strokes",0));finish=float(d.get("finish",-1.))
		ready=bool(d.get("ready",false));held=false;charge=0.;wake.clear()

var ferrier:=preload("res://duck_ferrier.gd").new()
var solo_rival:=false
var racers:=[Racer.new(),Racer.new()]
var layout:=preload("res://duck_gate_layout.gd").new()
var stage:="ready"
var seconds:=0.
var countdown:=0.
var save_after:=0.
var paused:=false
var switched_lanes:=false
var mouse_grip:=false
var origin:=Vector2.ZERO
var finger:=Vector2.ZERO

func slot()->String:return layout.stat_key("duck_ferrier" if solo_rival else "duck_duet")

func load_round(g,saved:Dictionary)->void:
	stage=saved.get("stage","ready");seconds=float(saved.get("seconds",0.));countdown=float(saved.get("countdown",0.))
	paused=false;mouse_grip=false;save_after=0.;switched_lanes=bool(saved.get("swapped",false))
	for i in 2:
		var start:Vector2=g.duck_course.START+Vector2(0,(i-.5)*37.*(-1. if switched_lanes else 1.))
		racers[i].restore(saved.get(str(i),{}),start)
	if solo_rival:
		racers[1].ready=true;ferrier.wait=float(saved.get("recovery",.6));ferrier.windup=0.

func open(g,course:int,with_ferrier:bool=false)->void:
	if g.screen!="duck_course" or (with_ferrier and not ferrier.available(g)):return
	solo_rival=with_ferrier;layout.course=course
	load_round(g,g.world.get(slot(),{}))
	g.screen="duck_duet";g.persist()

func snapshot(g)->void:
	if solo_rival and g.save_path==g.Samples.slot(g.main_save_path,g.Samples.SEEDS.find("duck_ferrier")):g.world["sample_ferrier_course"]=layout.course
	g.world[slot()]={"stage":stage,"recovery":ferrier.wait,"swapped":switched_lanes,"seconds":seconds,"countdown":countdown,"0":racers[0].store(),"1":racers[1].store()}

func rest()->void:
	mouse_grip=false
	for duck in racers:duck.held=false;duck.charge=0.

func leave(g)->void:
	rest();snapshot(g);g.world.erase("sample_ferrier_course");g.screen="duck_course";g.persist()

func ready(g,id:int)->void:
	if stage!="ready":return
	racers[id].ready=true
	if racers[0].ready and racers[1].ready:stage="countdown";countdown=2.4
	g.play_foley(g.duck_course.WOOD);g.persist()

func stroke(g,id:int,delta:Vector2)->void:
	var duck:Racer=racers[id];duck.held=false;duck.charge=0.
	if delta.length()<8. or duck.finish>=0.:return
	g.duck_course.paddle(duck,delta)
	g.play_foley(g.duck_course.PLOP);g.persist()

func key(g,k:Key,down:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q] and down:leave(g);return
	if paused:return
	if stage=="done" and k==KEY_R and down:load_round(g,{"swapped":not switched_lanes});g.persist();return
	if solo_rival:
		k={KEY_UP:KEY_W,KEY_DOWN:KEY_S,KEY_LEFT:KEY_A,KEY_RIGHT:KEY_D,KEY_ENTER:KEY_SPACE,KEY_KP_ENTER:KEY_SPACE}.get(k,k)
	var id:=0 if k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SPACE] else 1
	if solo_rival and id==1:return
	var duck:Racer=racers[id]
	var dir:Vector2={KEY_W:Vector2.UP,KEY_A:Vector2.LEFT,KEY_S:Vector2.DOWN,KEY_D:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_LEFT:Vector2.LEFT,KEY_DOWN:Vector2.DOWN,KEY_RIGHT:Vector2.RIGHT}.get(k,Vector2.ZERO)
	if dir!=Vector2.ZERO and down:
		if duck.finish<0.:duck.aim=dir
		return
	if k not in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:return
	if stage=="ready" and down:ready(g,id);return
	if stage!="running" or duck.finish>=0. or (id==0 and mouse_grip):return
	if down:duck.held=true;duck.charge=0.
	elif duck.held:stroke(g,id,duck.aim*lerpf(27.,125.,duck.charge))

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if paused:return
	if e is InputEventMouseMotion:
		if mouse_grip:finger=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if mouse_grip:mouse_grip=false;stroke(g,0,p-origin)
		return
	if RETURN.has_point(p):leave(g);return
	if stage=="done" and REMATCH.has_point(p):key(g,KEY_R,true);return
	if stage=="ready":
		var id:=0 if p.distance_to(racers[0].pos)<p.distance_to(racers[1].pos) else 1
		if (id==0 or not solo_rival) and p.distance_to(racers[id].pos)<34:ready(g,id)
	elif stage=="running" and racers[0].finish<0. and not racers[0].held and p.distance_to(racers[0].pos)<38:
		origin=p;finger=p;mouse_grip=true

func tick(g,dt:float)->void:
	if paused:return
	if stage=="countdown":
		countdown-=minf(dt,.25)
		if countdown<=0.:stage="running";g.play_foley(g.duck_course.PLOP);g.persist()
		return
	if stage!="running":return
	var left:=minf(dt,.25)
	while left>.00001 and stage=="running":
		var step:=minf(left,.025);left-=step;seconds+=step
		if solo_rival:ferrier.advance(g,self,step)
		for i in 2:
			var duck:Racer=racers[i]
			if duck.finish>=0.:continue
			if duck.held:duck.charge=minf(1.,duck.charge+step*1.36)
			var hit:int=g.duck_course.float_step(duck,layout,seconds,step)
			if i==0 and mouse_grip and duck.pos.distance_to(origin)>62.:mouse_grip=false
			if hit==g.duck_course.Drift.GATE:g.play_foley(g.duck_course.WOOD)
			if hit==g.duck_course.Drift.BANK:
				duck.finish=seconds;duck.speed=Vector2.ZERO;duck.held=false;duck.charge=0.
				duck.pos=g.duck_course.BERTH+Vector2(-13 if i==0 else 8,(i-.5)*44.)
				if i==0:mouse_grip=false
				g.play_foley(g.duck_course.WOOD);g.persist()
			if duck.wake.is_empty() or duck.pos.distance_to(duck.wake[-1])>5.:
				duck.wake.append(duck.pos+Vector2(0,3))
				if duck.wake.size()>11:duck.wake.remove_at(0)
		if racers[0].finish>=0. and racers[1].finish>=0.:
			stage="done"
			if solo_rival:
				g.fact("duck_ferrier")
				if racers[0].finish<racers[1].finish-.0251:g.fact("duck_ferrier_win")
			else:g.fact("duck_pair")
			g.persist()
	save_after+=dt
	if save_after>1.35:save_after=0.;g.persist()

func entry(v)->void:
	v.draw_rect(ENTRY,Color("#6e4c37ed"));v.center(ENTRY.get_center()+Vector2(0,5),"V　两人放木鸭",15,v.CREAM)

func time_text(t:float)->String:return "%.2f 秒"%t

func progress(id:int)->String:
	var duck:Racer=racers[id]
	if solo_rival and id==1 and stage=="ready":return "等你解绳"
	if stage=="ready":return "已备好" if duck.ready else ("按空格准备" if id==0 else "按回车准备")
	if duck.finish>=0.:return time_text(duck.finish)
	return ["往红门","往蓝门","往埠口"][duck.gates]

func result()->String:
	var difference:float=racers[0].finish-racers[1].finish
	if absf(difference)<.0251:return "两只木鸭一同碰到了岸边。"
	return "%s先靠岸，快了 %.2f 秒。"%[NAMES[0 if difference<0. else 1],absf(difference)]

func draw(v,g)->void:
	var toy=g.duck_course
	v.draw_texture_rect(toy.COVE,Rect2(0,0,960,540),false)
	for i in 9:
		var at:=Vector2(35.+fposmod(seconds*(13.+i%3)+i*101.,875.),100.+fposmod(i*47.,307.))
		v.draw_arc(at,12.,PI*.11,PI*.32,8,Color("#cbecdb61"),1.4,true)
	for i in 2:toy.barrier(v,layout.center(i),i,seconds)
	for i in 2:
		var duck:Racer=racers[i];var tint:Color=AMBER if i==0 else INDIGO
		if duck.wake.size()>1:v.draw_polyline(duck.wake,Color(tint,.60),2.6,true)
		var at:=duck.pos+Vector2(0,sin(seconds*2.7+i)*1.5)
		var heading:=clampf(atan2(duck.speed.y,absf(duck.speed.x)+55.),-.55,.55)
		v.draw_arc(at+Vector2(0,5),22,.18,PI-.18,25,Color(tint,.9),2.,true)
		v.draw_set_transform(at,heading)
		v.draw_texture_rect(toy.DUCK if i==0 else IVORY,Rect2(-32,-23,64,43),false)
		v.draw_set_transform(Vector2.ZERO)
		if solo_rival and i==1 and duck.held:
			var tip:=at-duck.aim*(13.+duck.charge*12.)
			v.draw_texture_rect(toy.POLE,Rect2(tip.x-88,tip.y-4,92,82),false)
		if duck.finish<0. and stage=="running":
			var aim:Vector2=(finger-origin).limit_length(75.) if i==0 and mouse_grip else duck.aim*(25.+duck.charge*40.)
			if aim.length()>2.:
				var end:=at+aim
				v.draw_line(at+aim.normalized()*16.,end,tint,2.4,true)
				v.draw_circle(end,2.8,tint,true,-1,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,447,72),false);v.label_text(Vector2(23,40),"西渡 · 跟沈娘赛木鸭" if solo_rival else "西渡 · 两人放木鸭",23,v.CREAM,true)
	v.draw_rect(RETURN,Color("#2b4037ef"));v.center(RETURN.get_center()+Vector2(0,5),"Esc　收回木鸭",15,v.CREAM)
	if stage=="countdown":
		v.center(Vector2(480,239),str(ceili(countdown/.8)),48,v.CREAM,true)
	v.rect(0,448,960,92,Color("#243c34f6"))
	if stage=="done":
		v.label_text(Vector2(25,484),result(),21,v.CREAM,true)
		v.label_text(Vector2(25,519),"枣木鸭  %s / %d 拨　　 白头鸭  %s / %d 拨"%[time_text(racers[0].finish),racers[0].strokes,time_text(racers[1].finish),racers[1].strokes],16,v.MINT)
		v.draw_rect(REMATCH,Color("#dbc59d"));v.center(REMATCH.get_center()+Vector2(0,6),"R　再赛一趟",17,Color("#293b31"));return
	for i in 2:
		var left:=25+i*480
		v.label_text(Vector2(left,482),("沈娘的白头鸭" if solo_rival and i==1 else NAMES[i])+"　"+progress(i),18,AMBER if i==0 else INDIGO,true)
		var controls:="WASD 定向　空格蓄力，松开拨水" if i==0 else "方向键定向　回车蓄力，松开拨水"
		if solo_rival:controls="方向键或 WASD 定向　空格或回车拨水" if i==0 else ferrier.cue(self)
		v.label_text(Vector2(left,517),controls,16,v.CREAM)
