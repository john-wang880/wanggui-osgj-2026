extends AudioStreamPlayer

const WOOD:=preload("res://assets/family_whistle.webp")
const TONE:=preload("res://assets/family_whistle.wav")
const BED:=Rect2(162,431,78,24)
const FOOT:=Vector2(234,535)
const Light := preload("res://room_light.gd")
const INSTRUMENT:=Rect2(16,390,187,49)
const LOW:=Vector2(91,403)
const HIGH:=Vector2(136,403)
const TINT:=[Color("#f1c575"),Color("#9be5df")]
const NAMES:=["低","高"]
var panner:=AudioEffectPanner.new()
var held:=-1
var by_mouse:=false
var breath:=0.0
const LESSON := Transform2D(Vector2(1.42,0),Vector2(0,1.42),Vector2(1,-164))
var trial := ""
var heard_at := Vector2.INF
var low_time:=-1.0
var low_reach:=0.0
var answering_low:=false
var listener:=""
var sequence:Array=[]
var delay:=0.0
var pulses:Array=[]
var fading:=0.0
var gain:=-12.0

func _ready()->void:
	var idx:=AudioServer.bus_count
	AudioServer.add_bus(idx)
	var name_:=StringName("Bamboo"+str(get_instance_id()))
	AudioServer.set_bus_name(idx,name_);bus=name_
	AudioServer.add_bus_effect(idx,panner)
	stream=TONE

func _exit_tree()->void:
	var idx:=AudioServer.get_bus_index(bus)
	if idx>0:AudioServer.remove_bus(idx)

func available(g)->bool:
	return g.screen=="walk" and g.active=="whistle" and not g.minimap.expanded and not g.punt.aboard(g)

func learning(g) -> bool:
	return g.screen=="talk" and g.source=="family_whistle" and g.room=="home" and g.active=="whistle" and g.after==""

func quiet()->void:
	trial = ""
	heard_at = Vector2.INF
	stop();held=-1;by_mouse=false;low_time=-1;answering_low=false;listener="";sequence.clear();pulses.clear();fading=0

func collect(g)->void:
	quiet()
	g.active="whistle";g.world["family_whistle"]=true;g.refresh_sketch_spots();g.persist()
	g.say("阿澄","爹削的那支哨，还搁在我的床沿上。","我小时候走丢了，就吹一低、一高。有人听见，会倒过来应我。")

func menu(g,id:String)->void:
	if not g.world.get("family_whistle",false):return
	if id=="mother":g.options.append(["听娘吹一遍竹哨","whistle:teach"])
	if id=="father" and g.notes.has("whistle_father"):g.options.append(["刚才是爹应的哨吗？","whistle:father"])

func demonstrate(g)->void:
	g.active="whistle";g.screen="walk";quiet();listener="mother";sequence=[0,1];delay=.15
	g.alert("娘把食指挪开半分。听，一低，再一高。",2.1);g.persist()

func tone(g,pitch:int,who:String,span:float)->void:
	var foot:Vector2=g.hero if who=="" else g.local_spots[who].p
	var dx:float=foot.x-g.hero.x
	panner.pan=clampf(dx/430.0,-.89,.89)
	pitch_scale=(1.335 if pitch==1 else 1.0)*(.94 if who=="father" else (1.055 if who=="mother" else 1.0))
	gain=-13.5-clampf(foot.distance_to(g.hero)/490.0,0,1)*9
	volume_db=gain;fading=0;play()
	pulses.append({"who":who,"at":foot,"pitch":pitch,"time":0.0,"span":span})
	g.renderer.queue_redraw()

func start_breath(g,pitch:int,mouse:bool)->void:
	if held!=-1:return
	heard_at = Vector2.INF
	trial = ""
	sequence.clear();listener="";held=pitch;by_mouse=mouse;breath=0.0
	answering_low=pitch==1 and low_time>=0
	low_time=-1
	g.scene_walk.stop();tone(g,pitch,"",1.1)

func end_breath(g)->void:
	if held<0:return
	var pitch:=held
	held=-1;by_mouse=false;fading=.11
	var reach:=145.0+minf(breath,1.35)*255.0
	if breath>=.065:
		if pitch==0:
			low_time=0;low_reach=reach
		elif answering_low:
			var radius:=minf(low_reach,reach)
			for id in ["father","mother"]:
				var spot:Dictionary=g.local_spots.get(id,{})
				if spot.get("person",false) and g.hero.distance_to(spot.p)<=radius:
					if id=="mother" and g.mother_walk.whistle_path.waiting(g): heard_at = g.hero
					listener=id;sequence=[1,0];delay=.34+g.hero.distance_to(spot.p)/1250.0;break
			if sequence.is_empty():
				if learning(g):
					trial = "两声都再吹长些，等声音传到娘那边。" if g.local_spots.has("mother") else "屋里没人应。带着竹哨出门再试。"
				else: g.alert("哨音散了。再靠近些，或把两声都吹长些。",2.6)
			elif learning(g):
				g.lines.clear()
				g.screen="walk"
		elif learning(g): trial = "先吹低的。再吹高的。"
	elif learning(g): trial = "按住一小会儿，别急着松手。"
	answering_low=false
	g.renderer.queue_redraw()

func handle(g,e:InputEvent)->bool:
	var practice := learning(g)
	if not practice and not available(g):return false
	if e is InputEventKey:
		var keycode:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if keycode not in [KEY_Z,KEY_X]:return false
		var pitch:=int(keycode==KEY_X)
		if e.pressed and not e.echo:start_breath(g,pitch,false)
		elif not e.pressed and held==pitch and not by_mouse:end_breath(g)
		return true
	if e is InputEventMouseMotion and by_mouse:
		var at: Vector2 = g.renderer.make_input_local(e).position
		if practice: at = LESSON.affine_inverse()*at
		if held==0 and breath>=.065 and at.distance_to(HIGH)<18:
			end_breath(g)
			start_breath(g,1,true)
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed and by_mouse:end_breath(g);return true
		var at:Vector2=g.renderer.make_input_local(e).position
		if practice: at = LESSON.affine_inverse()*at
		if not Rect2(50,382,131,65).has_point(at):return false
		if e.pressed:start_breath(g,0 if at.x<(LOW.x+HIGH.x)*.5 else 1,true)
		return true
	return false

func tick(g,dt:float)->void:
	if held<0 and low_time<0 and sequence.is_empty() and pulses.is_empty() and fading<=0:return
	if not available(g) and not learning(g):quiet();return
	if low_time>=0:
		low_time+=dt
		if low_time>2.5:low_time=-1
	if held>=0:
		breath+=dt
		if breath>=1.7:end_breath(g)
	if not sequence.is_empty():
		delay-=dt
		if delay<=0:
			if not g.local_spots.has(listener):quiet();return
			var pitch:int=sequence.pop_front()
			tone(g,pitch,listener,1.35)
			delay=.53;fading=.42
			if sequence.is_empty() and pitch==0 and listener=="mother":
				g.mother_walk.whistle_path.start(g,heard_at)
				heard_at = Vector2.INF
			if sequence.is_empty() and pitch==0 and listener=="father" and g.room=="mill" and not g.notes.has("whistle_father"):
				g.fact("whistle_father");g.persist()
	if fading>0:
		fading=maxf(0,fading-dt)
		volume_db=gain-30.0*(1-minf(1,fading/.11))
		if fading==0:stop()
	for i in range(pulses.size()-1,-1,-1):
		pulses[i].time+=dt
		if pulses[i].time>=pulses[i].span:pulses.remove_at(i)
	g.renderer.queue_redraw()

func draw(v,g)->void:
	if not available(g):return
	var path = g.mother_walk.whistle_path
	path.mark(v,g)
	Light.wash(v,Vector2(88,411),Vector2(294,108),0,Color("#071e21fb"))
	var words := ""
	if path.target.is_finite(): words = "娘正寻声过来"
	elif not sequence.is_empty(): words = "听，一声高，一声低" if sequence[-1]==0 else "娘在教我吹"
	elif held>=0 or low_time>=0: words = cue()
	elif path.waiting(g): words = "一低一高，唤娘过来"
	if words!="":
		Light.wash(v,Vector2(114,368),Vector2(218,47),0,Color("#081f21ef"))
		v.center(Vector2(112,373),words,16,Color("#f9e8bc"),true)
	instrument(v)
	rings(v,g)

func cue() -> String:
	if held==0: return "吹长些，再滑到高音" if by_mouse else "松开，再按 X"
	if held==1: return "松开，听回声" if answering_low else "先低，再高"
	if low_time>=0: return "再吹一声高的"
	return trial

func lesson(v, g) -> void:
	v.draw_set_transform_matrix(LESSON)
	instrument(v)
	v.draw_set_transform(Vector2.ZERO)
	rings(v,g)
	var hint := cue()
	if hint=="": hint = "按住低音孔，滑到高音孔再松手"
	v.center(Vector2(160,502),hint,15,Color("#bce5d8"),true)

func instrument(v) -> void:
	v.draw_texture_rect(WOOD,INSTRUMENT,false)
	var linking := held==0 or answering_low or low_time>=0
	if linking:
		v.draw_line(LOW+Vector2(11,0),HIGH-Vector2(11,0),Color("#66401a"),3.5,true)
		v.draw_line(LOW+Vector2(11,0),HIGH-Vector2(11,0),TINT[0],1.6,true)
	for i in 2:
		var at: Vector2 = LOW if i==0 else HIGH
		var active := held==i
		var waiting := i==1 and not active and linking
		v.draw_circle(at,7,Color("#2d1a11"),true,-1,true)
		v.draw_arc(at,7,0,TAU,24,TINT[i],1.35,true)
		if active or waiting:
			Light.wash(v,at,Vector2(24,24),0,Color(TINT[i],.54))
			var amount := clampf(breath/1.35,.03,1.) if active else clampf(1.-maxf(0,low_time)/2.5,.05,1.)
			v.draw_arc(at,13,-PI*.5,TAU*amount-PI*.5,40,Color("#171d15"),4,true)
			v.draw_arc(at,13,-PI*.5,TAU*amount-PI*.5,40,TINT[i],2.5,true)
		v.center(at+Vector2(0,38),["Z 低","X 高"][i],15,TINT[i] if active or waiting else Color("#fff3d4"),true)

func rings(v,g) -> void:
	for pulse in pulses:
		var body:Vector2=g.drawn_hero if pulse.who=="" else g.local_spots.get(pulse.who,{}).get("p",pulse.at)
		var origin:Vector2=(body-g.cam)*g.zoom_factor+Vector2(14,-78 if g.room in g.Map.OUTDOORS else -95)
		origin=origin.clamp(Vector2(40,74),Vector2(917,455))
		var t:float=pulse.time/pulse.span
		var ease_out:=1-pow(1-t,2.0)
		var mark:Vector2=origin+(Vector2(11,-11) if pulse.pitch==1 else Vector2(-7,2))
		var radius:float=11+ease_out*(42 if pulse.pitch==1 else 31)
		var ink:Color=TINT[pulse.pitch];ink.a=1-smoothstep(.3,1,t)
		for offset in [0.0,PI]:
			var sector:float=offset+(.08 if pulse.pitch==0 else -.55)
			v.draw_arc(mark,radius,sector,sector+1.17,20,Color(.15,.18,.14,ink.a*.82),3.2,true)
			v.draw_arc(mark,radius,sector,sector+1.17,20,ink,2.2,true)
		if pulse.who!="":
			var tag:Vector2=mark+Vector2(-14,-13)
			v.draw_circle(tag,10,Color(.12,.17,.16,ink.a),true,-1,true)
			v.center(tag+Vector2(0,5),NAMES[pulse.pitch],13,ink)
