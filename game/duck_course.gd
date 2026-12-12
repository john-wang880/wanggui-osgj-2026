extends RefCounted

static var COVE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/duck_run_cove.webp")
const DUCK := preload("res://assets/wooden_duck.webp")
const POLE := preload("res://assets/roll_hook.webp")
const PLOP := preload("res://assets/skip_plip.wav")
const WOOD := preload("res://assets/tea_wood_tap.wav")
const WORLD_DUCK := Rect2(479,600,33,23)
const START := Vector2(147,285)
const GATES := [Vector2(364,168),Vector2(612,333)]
const BERTH := Vector2(894,255)
const GATE_GAP := 48.
const CLOSE := Rect2(833,15,108,34)
const AGAIN := Rect2(633,464,137,42)
const TO_LAMP := Rect2(783,464,155,42)

const SHADOW := preload("res://assets/duck_water_shadow.webp")
const RACE := Rect2(450,464,168,42)
var layout := preload("res://duck_gate_layout.gd").new()
var shadow := preload("res://duck_shadow.gd").new()

var pos:=START
var speed:=Vector2.ZERO
var aim:=Vector2.RIGHT
var gates:=0
var strokes:=0
var mode:="tied"
var clock:=0.
var save_after:=0.
var hand:=""
var contact:=Vector2.ZERO
var finger:=Vector2.ZERO
var charge:=0.
var swing:=0.
var frozen:=false
var words:=""
var wake:=PackedVector2Array()

var duck_mask:BitMap

func at_duck(g,point:Vector2)->bool:
	var box:=world_box(g)
	if not box.has_point(point):return false
	if duck_mask==null:
		duck_mask=BitMap.new()
		duck_mask.create_from_image_alpha(DUCK.get_image(),.18)
	var uv:Vector2=(point-box.position)/box.size
	return duck_mask.get_bitv(Vector2i(uv*Vector2(duck_mask.get_size())))

static func world_box(g)->Rect2:
	var trip:Dictionary=g.world.get("duck_current",{})
	if trip.get("mode","tied")=="tied":return WORLD_DUCK
	var p:Vector2=trip.get("p",START)
	var at:=Vector2(618.,580.)+Vector2((p.x-START.x)*.105,(p.y-START.y)*.105)
	return Rect2(at-Vector2(13,10),Vector2(26,19))

func open(g)->void:
	if g.room!="street":return
	g.Story.take_hook(g)
	var saved:Dictionary=g.world.get("duck_current",{})
	layout.course=clampi(int(saved.get("course",layout.ORIGINAL)),0,8);layout.close()
	shadow.restore(saved.get("shadow",{}))
	pos=saved.get("p",START);speed=saved.get("speed",Vector2.ZERO)
	aim=saved.get("aim",Vector2.RIGHT);mode=saved.get("mode","tied")
	gates=clampi(int(saved.get("gates",0)),0,2);strokes=int(saved.get("strokes",0));clock=float(saved.get("clock",0))
	words="解开木鸭的短绳。先从红布之间过，再找下游的蓝布。" if mode=="tied" else ("小木鸭滑进埠口了。" if mode=="home" else "水还往下游去，木鸭留在刚才那一处。")
	hand="";charge=0.;swing=0.;save_after=0.;frozen=false;wake.clear()
	g.scene_walk.stop();g.screen="duck_course";g.moving=false;g.persist()

func snapshot(g)->void:
	g.world["duck_current"]={"p":pos,"speed":speed,"aim":aim,"mode":mode,"gates":gates,"strokes":strokes,"clock":clock,"shadow":shadow.save(),"course":layout.course}

func rest(g)->void:
	layout.dragging=false;frozen=true;hand="";charge=0.;g.persist()

func untie(g,against_best:bool=false)->void:
	if mode!="tied":return
	clock=0.;shadow.begin(pos,against_best);mode="running";words="水推着它走。把钩尖贴到木鸭身侧，朝想去的方向轻轻拨。";g.play_foley(PLOP);g.persist()

func race(g)->void:
	if not g.world.has(layout.stat_key("duck_fastest")):return
	reset(g);untie(g,true)
	words="白的是上次最快的水影。试试在第一道红门前赶上它。"

func reset(g)->void:
	shadow.restore({})
	pos=START;speed=Vector2.ZERO;aim=Vector2.RIGHT;gates=0;strokes=0;mode="tied";clock=0.;swing=0.;hand="";charge=0.;wake.clear()
	words="把短绳解开，再试试能不能少拨几下。";g.persist()

func land(g)->void:
	mode="home";pos=BERTH;speed=Vector2.ZERO;hand="";charge=0.
	shadow.finish(g,pos,layout.stat_key("duck_fastest"))
	var key_best:=layout.stat_key("duck_best")
	var old:int=g.world.get(key_best,-1)
	if old<0 or old>strokes:g.world[key_best]=strokes
	words="木鸭碰了碰埠边。你拨了 %d 下，最省的一趟是 %d 下。"%[strokes,g.world[key_best]]
	g.fact("duck_gates");g.play_foley(WOOD);g.persist()

func leave(g,visit:bool=false)->void:
	hand="";charge=0.;g.persist();g.screen="walk";g.chosen_spot="";g.scene_view.refresh_fixtures()
	if visit and not g.world.lamp:
		g.scene_walk.stop();g.scene_walk.spot_id="lamp";g.scene_walk.route_to(g,g.local_spots.lamp.p)

static func paddle(body,delta:Vector2)->void:
	body.aim=delta.normalized()
	body.strokes+=1
	body.speed=(body.speed+body.aim*clampf(delta.length()*1.30,16.,157.)).limit_length(204.)

func push(g,delta:Vector2)->void:
	hand="";charge=0.
	if delta.length()<8.:
		words="轻碰一下，木鸭还在原来的水路上。";return
	paddle(self,delta)
	swing=.37;words="木鸭借着竿劲滑出去，松手之后还会随水漂一段。"
	g.play_foley(PLOP);g.persist()

enum Drift { FREE, BLOCKED, GATE, BANK, PAST_BERTH }

static func current(at:Vector2,phase:float)->Vector2:
	return Vector2(33.+5.*sin(at.y*.023),5.5*sin(at.x*.021+phase*.175))

static func float_step(body,course,phase:float,dt:float)->int:
	var old:Vector2=body.pos
	body.speed*=exp(-dt*.92)
	body.pos+=(current(old,phase)+body.speed)*dt
	body.pos=body.pos.clamp(Vector2(78,76),Vector2(BERTH.x,420))
	var event:=Drift.FREE
	for i in GATES.size():
		var pole:Vector2=course.center(i)
		var rightward:bool=body.pos.x>=old.x
		var barrier:float=pole.x+(-19. if rightward else 19.)
		if absf(body.pos.y-pole.y)>GATE_GAP-13.:
			if (rightward and old.x<=pole.x and body.pos.x>barrier) or (not rightward and old.x>=pole.x and body.pos.x<barrier):
				body.pos.x=barrier;body.speed.x=0.;event=Drift.BLOCKED
		elif body.gates==i and old.x<=pole.x and body.pos.x>pole.x:
			body.gates+=1;event=Drift.GATE
	if body.pos.x>=BERTH.x-2.:
		if body.gates==2 and absf(body.pos.y-BERTH.y)<35.:return Drift.BANK
		body.pos.x=BERTH.x-2.;body.speed.x=0.;return Drift.PAST_BERTH
	return event

func flow(at:Vector2)->Vector2:return current(at,clock)

func tick(g,dt:float)->void:
	if frozen:return
	var left:=minf(dt,.25)
	while left>.00001:
		var step:=minf(left,1./40.);left-=step;clock+=step;swing=maxf(0.,swing-step)
		if mode!="running":continue
		if shadow.recording:shadow.elapsed+=step
		if hand=="keys":charge=minf(1.,charge+step*1.36)
		var hit:=float_step(self,layout,clock,step)
		if hand=="mouse" and pos.distance_to(contact)>62.:
			hand="";words="鸭子已经漂过了钩尖。挪一下竿，贴近了再拨。"
		match hit:
			Drift.BLOCKED:words="木鸭靠在拦绳上。沿绳拨一拨，等鸭头对准两根系布条的苇竿。"
			Drift.GATE:
				shadow.gate(pos);g.play_foley(WOOD)
				words=("红门过了。看前面的两条蓝布。" if layout.course!=layout.ORIGINAL else "红门过了。下边有两条蓝布，水路在那里。") if gates==1 else "蓝门也过了。看右岸两块木板之间，那里能收住它。"
				g.persist()
			Drift.BANK:land(g)
			Drift.PAST_BERTH:words="已经靠岸了。沿岸把木鸭送进右手边的小埠口。"
	if mode=="running":shadow.sample(pos)
	if mode=="running":
		if wake.is_empty() or pos.distance_to(wake[-1])>5:
			wake.append(pos)
			if wake.size()>11:wake.remove_at(0)
		save_after+=dt
		if save_after>=1.35:save_after=0.;g.persist()

func key(g,k:Key,down:bool)->void:
	if layout.editing:
		if down and not frozen:layout.key(g,self,k)
		return
	if not down:
		if k in [KEY_E,KEY_SPACE,KEY_ENTER] and hand=="keys":push(g,aim*lerpf(27.,125.,charge))
		return
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if frozen:return
	if mode in ["home","tied"] and k==KEY_C:g.duck_duet.open(g,layout.course,true);return
	if mode in ["home","tied"] and k==KEY_V:g.duck_duet.open(g,layout.course);return
	if mode in ["home","tied"] and k==KEY_B:layout.begin();return
	if mode=="home":
		if k==KEY_T:race(g)
		elif k==KEY_R:reset(g)
		elif k in [KEY_E,KEY_ENTER]:leave(g,true)
		return
	if mode=="tied":
		if k==KEY_T:race(g);return
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:untie(g)
		return
	match k:
		KEY_LEFT,KEY_A:aim=Vector2.LEFT
		KEY_RIGHT,KEY_D:aim=Vector2.RIGHT
		KEY_UP,KEY_W:aim=Vector2.UP
		KEY_DOWN,KEY_S:aim=Vector2.DOWN
		KEY_E,KEY_SPACE,KEY_ENTER:
			if hand=="":hand="keys";charge=0.

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if frozen:return
	if layout.editing:layout.pointer(g,self,e,p);return
	if e is InputEventMouseMotion:
		if hand=="mouse":finger=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if hand=="mouse":push(g,p-contact)
		return
	if CLOSE.has_point(p):leave(g);return
	if mode in ["tied","home"] and g.duck_duet.ferrier.ENTRY.has_point(p) and g.duck_duet.ferrier.available(g):g.duck_duet.open(g,layout.course,true);return
	if mode in ["tied","home"] and g.duck_duet.ENTRY.has_point(p):g.duck_duet.open(g,layout.course);return
	if mode in ["tied","home"] and layout.EDIT.has_point(p):layout.begin();return
	if mode in ["tied","home"] and g.world.has(layout.stat_key("duck_fastest")) and RACE.has_point(p):race(g);return
	if mode=="home":
		if AGAIN.has_point(p):reset(g)
		elif TO_LAMP.has_point(p):leave(g,true)
		return
	if p.distance_to(pos)>54.:
		if mode=="running":words="钩尖在空水里晃了晃。先贴住木鸭，再向想去的那边拨。"
		return
	if mode=="tied":untie(g);return
	if hand=="":hand="mouse";contact=p;finger=p

static func duck(v,box:Rect2,tint:=Color.WHITE)->void:v.draw_texture_rect(DUCK,box,false,tint)

func barrier(v,point:Vector2,index:int,phase:float=clock)->void:
	var cloth:=Color("#b9503f") if index==0 else Color("#365f83")
	for side in [-1,1]:
		var foot:=point+Vector2(0,side*GATE_GAP)
		var end:=Vector2(foot.x+side*18.,62. if side<0 else 439.)
		var mid:=(foot+end)*.5+Vector2(5,0)
		var string:=PackedVector2Array([foot,mid,end])
		v.draw_polyline(string,Color("#52644dd5"),3.6,true);v.draw_polyline(string,Color("#bba46c"),1.8,true)
		for j in 4:
			var cork:=foot.lerp(end,(j+.45)/4.)+Vector2(sin(PI*(j+.45)/4.)*4.,0)
			v.draw_line(cork-Vector2(1,5),cork+Vector2(1,5),Color("#987943"),5,true)
		var head:=foot+Vector2(-3,-25)
		v.draw_line(foot,foot+Vector2(-6,17),Color("#4e655b75"),4,true)
		v.draw_line(foot,head,Color("#705a39"),6.,true);v.draw_line(foot-Vector2(1.5,0),head-Vector2(1.5,0),Color("#ccb47b"),2.,true)
		var wave:=sin(phase*2.+side)*2.7
		v.draw_colored_polygon(PackedVector2Array([head,head+Vector2(21,-3+wave),head+Vector2(17,3+wave),head+Vector2(23,7+wave),head+Vector2(0,8)]),cloth)

func draw(v,g)->void:
	v.draw_texture_rect(COVE,Rect2(0,0,960,540),false)
	for i in 17:
		var at:=Vector2(fposmod(clock*(19+i%4)+i*71.,923.)+15.,83.+fposmod(i*53.,330.))
		v.draw_arc(at,12,PI*.11,PI*.25,7,Color(.85,1.,.93,.47),1.4,true)
	if layout.editing:
		duck(v,Rect2(START-Vector2(30,22),Vector2(60,43)))
		layout.draw(v,g,self);return
	for i in GATES.size():barrier(v,layout.center(i),i)
	var best:Dictionary=g.world.get(layout.stat_key("duck_fastest"),{})
	if mode=="running" and shadow.racing and not best.is_empty():
		var route:PackedVector3Array=best.samples
		var ghost:Vector2=shadow.at(route,shadow.elapsed)
		var before:Vector2=shadow.at(route,shadow.elapsed-.20)
		var path:=PackedVector2Array()
		for i in 10:path.append(shadow.at(route,shadow.elapsed-(9-i)*.13)+Vector2(0,5))
		v.draw_polyline(path,Color("#dbf9ef88"),3.4,true)
		v.draw_set_transform(ghost,clampf(atan2(ghost.y-before.y,absf(ghost.x-before.x)+3.),-.6,.6))
		v.draw_texture_rect(SHADOW,Rect2(-31,-23,62,43),false,Color(1,1,1,.72));v.draw_set_transform(Vector2.ZERO)
	var tip:=pos
	if mode=="tied":v.draw_polyline(PackedVector2Array([Vector2(48,316),Vector2(94,320),pos]),Color("#bba47b"),2.4,true)
	elif mode=="running" and wake.size()>2:
		v.draw_polyline(wake,Color("#d1efe36b"),3.,true)
	var heading:=clampf(atan2((flow(pos)+speed).y,absf((flow(pos)+speed).x)+27.),-.60,.60)
	var body:=pos+Vector2(0,sin(clock*2.7)*1.5)
	v.draw_arc(pos+Vector2(1,6),23,.22,PI-.22,24,Color("#b5dac4bf"),1.7,true)
	v.draw_set_transform(body,heading)
	duck(v,Rect2(-31,-23,62,43));v.draw_set_transform(Vector2.ZERO)
	if mode=="running":
		tip=pos-aim*35.
		if hand=="mouse":
			var stroke:=finger-contact
			tip=pos+stroke.limit_length(80.)*.55
		elif hand=="keys":tip-=aim*charge*27.
		elif swing>0.:tip+=aim*(swing/.37)*48.
		var heel:=tip+Vector2(-140,122)
		v.draw_texture_rect(POLE,Rect2(heel.x,tip.y-7,148,132),false)
		if hand!="":
			var delta:Vector2=(finger-contact).limit_length(95.) if hand=="mouse" else aim*lerpf(27.,100.,charge)
			if delta.length()>8.:
				v.draw_line(pos,pos+delta,Color("#f8e5acbe"),2.,true)
				v.draw_circle(pos+delta,3.4,Color("#fff2c4"),true,-1,true)
	if mode in ["tied","home"]:
		g.duck_duet.entry(v)
		if g.duck_duet.ferrier.available(g):g.duck_duet.ferrier.button(v)
		v.draw_rect(layout.EDIT,Color("#32493fec"));v.center(layout.EDIT.get_center()+Vector2(0,5),"B　挪两道苇门",15,v.CREAM)
	v.draw_rect(CLOSE,Color("#32493fec"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　回岸上",15,v.CREAM)
	v.draw_rect(Rect2(0,451,960,89),Color("#273e36f2"))
	if mode in ["home","tied"] and not best.is_empty():
		v.draw_rect(RACE,Color("#83b7aa"));v.center(RACE.get_center()+Vector2(0,5),"T　和水影赛一趟",16,Color("#243c36"))
	if mode=="running" and shadow.racing and not best.is_empty():
		var board:=Rect2(18,16,245,58)
		v.draw_rect(board,Color("#254038e8"))
		v.label_text(Vector2(31,39),"这趟  "+shadow.time_text(shadow.elapsed)+"    水影  "+shadow.time_text(best.time),16,v.CREAM)
		var split:="白色水影是自己最快的一趟"
		if gates>0:split=("红门  " if gates==1 else "蓝门  ")+shadow.margin(shadow.splits[gates-1]-best.splits[gates-1])
		v.label_text(Vector2(31,63),split,15,Color("#d3e7d7"))
	if mode=="home":
		var record:="这一趟 %d 拨。最省的一趟 %d 拨。"%[strokes,int(g.world.get(layout.stat_key("duck_best"),strokes))]
		var headline:="木鸭顺着两道苇门，靠上了埠口。"
		if shadow.elapsed>0. and not best.is_empty():
			headline="靠岸  "+shadow.time_text(shadow.elapsed)+"　"+(shadow.result if shadow.result!="" else "水影最快  "+shadow.time_text(best.time))
		v.label_text(Vector2(22,483),headline,19,v.CREAM);v.label_text(Vector2(22,514),record,15,v.DIM)
		for pair in [[AGAIN,"R　再放一趟"],[TO_LAMP,"E　回借用台" if g.world.lamp else "E　去低阶看灯"]]:
			var box:Rect2=pair[0];v.draw_rect(box,Color("#c4ad7e"));v.center(box.get_center()+Vector2(0,5),pair[1],15,Color("#293a31"))
	else:
		var prompt:=("解开短绳，或跟自己的水影比赛。" if mode=="tied" and not best.is_empty() else words)
		v.label_text(Vector2(20,482),prompt,18,v.CREAM)
		v.label_text(Vector2(20,517),"点木鸭解绳　·　按住鸭身向外拨　　方向键定向，按住空格蓄力、松开拨水" if mode=="tied" else "按住鸭身向外拨　·　方向键定向，按住空格蓄力、松开拨水",15,v.DIM)
