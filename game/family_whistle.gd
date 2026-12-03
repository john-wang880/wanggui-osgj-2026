extends AudioStreamPlayer

const WOOD:=preload("res://assets/family_whistle.webp")
const TONE:=preload("res://assets/family_whistle.wav")
const BED:=Rect2(162,431,78,24)
const FOOT:=Vector2(234,535)
const INSTRUMENT:=Rect2(21,400,169,45)
const LOW:=Vector2(89,412)
const HIGH:=Vector2(130,412)
const TINT:=[Color("#f1c575"),Color("#9be5df")]
const NAMES:=["低","高"]
var panner:=AudioEffectPanner.new()
var held:=-1
var by_mouse:=false
var breath:=0.0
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

func quiet()->void:
	stop();held=-1;by_mouse=false;low_time=-1;answering_low=false;listener="";sequence.clear();pulses.clear();fading=0

func collect(g)->void:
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
					listener=id;sequence=[1,0];delay=.34+g.hero.distance_to(spot.p)/1250.0;break
			if sequence.is_empty():g.alert("哨音散了。再靠近些，或把两声都吹长些。",2.6)
	answering_low=false
	g.renderer.queue_redraw()

func handle(g,e:InputEvent)->bool:
	if not available(g):return false
	if e is InputEventKey:
		var keycode:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if keycode not in [KEY_Z,KEY_X]:return false
		var pitch:=int(keycode==KEY_X)
		if e.pressed and not e.echo:start_breath(g,pitch,false)
		elif not e.pressed and held==pitch and not by_mouse:end_breath(g)
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed and by_mouse:end_breath(g);return true
		var at:Vector2=g.renderer.make_input_local(e).position
		if not Rect2(LOW-Vector2(20,16),Vector2(HIGH.x-LOW.x+41,51)).has_point(at):return false
		if e.pressed:start_breath(g,0 if at.x<(LOW.x+HIGH.x)*.5 else 1,true)
		return true
	return false

func tick(g,dt:float)->void:
	if held<0 and low_time<0 and sequence.is_empty() and pulses.is_empty() and fading<=0:return
	if not available(g):quiet();return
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
	# A dark cloth tab separates the held instrument from similarly colored scenery.
	var tab:=PackedVector2Array([Vector2(0,396),Vector2(194,396),Vector2(205,421),Vector2(194,448),Vector2(0,448)])
	v.draw_colored_polygon(tab,Color("#1c302cf1"))
	v.draw_line(Vector2(0,398),Vector2(193,398),Color("#887c53"),1,true)
	v.draw_line(Vector2(0,446),Vector2(193,446),Color("#887c53"),1,true)
	v.draw_texture_rect(WOOD,INSTRUMENT,false)
	for i in 2:
		var at:Vector2=[LOW,HIGH][i]
		if i==held:v.draw_arc(at,10+2*sin(g.age*8),0,TAU,25,TINT[i],2,true)
		var label_at:=at+Vector2(0,29)
		v.draw_line(label_at-Vector2(0,14),at+Vector2(0,7),Color("#d9c8a7"),1,true)
		v.center(label_at,["Z 低","X 高"][i],13,Color("#fff0c9"))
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
