extends RefCounted

const BOAT:=preload("res://assets/mail_sampan.webp")
const PACKET:=preload("res://assets/mail_packet.webp")
const CLOTH:=preload("res://assets/mail_egret.webp")
const FLAG:=Vector2(11,-34)
const BAG:=Vector2(16,7)
const ALONGSIDE:=Vector2(38,6)
const HAIL_DISTANCE:=145.0
const INITIAL_PHASE:=4.60

var phase:=INITIAL_PHASE
var waiting:=0.0
var quiet:=0.0
var pulling:=false
var dragging:=false
var fraction:=0.0
var finger:=Vector2.ZERO
var message:=""
var message_time:=0.0

func stage(g)->String:
	return g.world.get("river_post",{}).get("stage","")

func menu(g,id:String)->void:
	match id:
		"boatwoman":
			if g.room=="street" and stage(g) in ["","sailing"]:
				g.options.append(["替小满接河邮的染样" if stage(g)=="" else "问河邮的船到哪了","riverpost:start"])
		"xiaoman":
			if stage(g)=="carrying":g.options.push_front(["把河邮的布包递给小满","riverpost:deliver"])
			if stage(g)=="hung":g.options.append(["和小满一起看河邮的染样","riverpost:look"])

func start(g)->void:
	if stage(g)=="":
		g.world["river_post"]={"stage":"sailing","phase":INITIAL_PHASE}
		g.persist()
	if g.skiff.dock(g.world)==0:g.skiff.open(g)
	else:g.say("沈娘","绿篷黄旗就是河邮。你的小划子还在"+str(g.skiff.NAMES[g.skiff.dock(g.world)])+"，解了缆就能追上。")

func receive(g)->void:
	if stage(g)!="carrying" or g.room!="market":return
	g.world.river_post["stage"]="hung";g.fact("river_post_dye");g.persist()
	g.play_foley(preload("res://assets/board_settle.wav"))
	g.say("小满","你看这翅膀，留白时一笔没断！来，帮我举高些，我把两只竹夹夹牢。")

func reset_grip()->void:
	pulling=false;dragging=false;fraction=0

func restore(g)->void:
	var state:Dictionary=g.world.get("river_post",{})
	phase=fposmod(float(state.get("phase",INITIAL_PHASE)),TAU)
	waiting=clampf(float(state.get("wait",0)),0,18)
	quiet=0;message_time=0;reset_grip()

func record(g)->void:
	if stage(g)!="":
		g.world.river_post["phase"]=phase
		g.world.river_post["wait"]=waiting

func on_water(g,skiff)->bool:
	return not skiff.inside_reach and stage(g)=="sailing"

func frame()->Transform2D:
	var pos:=Vector2(455+103*cos(phase),262+35*sin(phase))
	var forward:=Vector2(-103*sin(phase),35*cos(phase))
	return Transform2D(forward.angle()+PI/2,pos)

func cruising(skiff)->bool:
	var here:Vector2=frame().affine_inverse()*skiff.pos
	return waiting>0 and here.x>=18 and here.x<=65 and absf(here.y-BAG.y)<=35

func ready(skiff)->bool:
	return cruising(skiff) and quiet>=.36

func tell(words:String)->void:
	message=words;message_time=2.3

func hail(g,skiff)->void:
	var dist:float=skiff.pos.distance_to(frame().origin)
	if dist>HAIL_DISTANCE:
		tell("船夫还听不见。再向绿篷黄旗划一程。");return
	if waiting<=0:
		waiting=18;g.play_foley(preload("res://assets/board_settle.wav"))
		tell("船夫收了桨，把黄布包放低。「靠挂包的这一边！」")
	else:tell("他抬了抬手里的绳。把小划子停到黄布包旁。")
	record(g);skiff.keep(g)

func take_packet(g,skiff)->void:
	if not ready(skiff) or stage(g)!="sailing":return
	g.world.river_post["stage"]="carrying";waiting=0;reset_grip();message_time=0
	skiff.words="接住了！南市靛布底下有处埠头，把染样送给小满。"
	g.play_foley(preload("res://assets/board_settle.wav"));skiff.keep(g)

func key(g,skiff,down:bool)->void:
	if not down:reset_grip();return
	if not on_water(g,skiff):return
	if ready(skiff):pulling=true;fraction=0
	else:hail(g,skiff)

func pointer(g,skiff,e:InputEventMouse,p:Vector2)->bool:
	if not on_water(g,skiff):return false
	var wet:Vector2=skiff.deck.camera(skiff).affine_inverse()*p
	if dragging:
		if e is InputEventMouseMotion or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
			finger=wet
			if e is InputEventMouseButton and not e.pressed:
				if wet.distance_to(skiff.pos)<20:take_packet(g,skiff)
				reset_grip()
			return true
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT or p.y<55 or p.y>450:return false
	var local:=frame().affine_inverse()*wet
	if ready(skiff) and local.distance_to(BAG)<13:
		dragging=true;finger=wet;return true
	if local.distance_to(FLAG)<13 or Rect2(-12,-39,25,78).has_point(local) or local.distance_to(BAG)<9:
		hail(g,skiff);return true
	return false

func tick(g,skiff,dt:float)->void:
	if skiff.inside_reach or stage(g)=="":return
	if stage(g)!="sailing":
		phase=fposmod(phase+dt*.16,TAU);return
	message_time=maxf(0,message_time-dt)
	if waiting>0:
		# The courier holds position while the two boats are lying together.
		if not cruising(skiff):waiting=maxf(0,waiting-dt)
	else:phase=fposmod(phase+dt*.16,TAU)
	if cruising(skiff) and skiff.velocity.length()<24:quiet+=dt
	else:quiet=0;reset_grip()
	if pulling and ready(skiff):
		fraction=minf(1,fraction+dt*1.25)
		if fraction>=1:take_packet(g,skiff)

func hint(g,skiff)->String:
	if stage(g)=="carrying" and not skiff.inside_reach:return "黄布包在船头。划到靛蓝晾布下靠岸，把染样递给小满。"
	if not on_water(g,skiff):return ""
	if dragging or pulling:return "慢慢把布包带进自己的船舱。"
	if ready(skiff):return "够到了。把黄布包拖进自己的船舱，或按住 H 收绳。"
	if message_time>0:return message
	if waiting>0:return "他放低了黄布包。划到挂包的船边，按 R 稳住。"
	return "找一找绿篷黄旗。划近后点旗，或按 H 招呼船夫。"

func paint(v,g,skiff,view:Transform2D)->void:
	if skiff.inside_reach or stage(g)=="":return
	var boat:=frame()
	v.draw_set_transform_matrix(view*boat)
	if waiting<=0:
		for side in [-1,1]:
			v.draw_polyline(PackedVector2Array([Vector2(side*7,30),Vector2(side*10,40),Vector2(side*15,49)]),Color("#d6e8cbab"),1.3,true)
	v.draw_texture_rect(BOAT,Rect2(-12,-43,30.4,86),false)
	if stage(g)!="sailing":
		v.draw_set_transform_matrix(view);return
	var bag:=BAG if waiting>0 else Vector2(3,-24)
	var packet:Vector2=boat*bag
	if waiting>0:
		v.draw_line(Vector2(7,4),bag,Color("#e4c888"),1.5,true)
		v.draw_set_transform_matrix(view)
		if dragging:packet=finger
		if pulling:packet=packet.lerp(skiff.pos,fraction)
		if dragging or pulling:v.draw_line(boat*bag,packet,Color("#edd598"),1.4,true)
		elif not ready(skiff):
			var berth:=boat*ALONGSIDE
			v.draw_set_transform_matrix(view*Transform2D(boat.get_rotation(),berth))
			v.draw_arc(Vector2.ZERO,6,0,TAU,26,Color("#f0dcaaac"),1.2,true)
	v.draw_set_transform_matrix(view)
	v.draw_texture_rect(PACKET,Rect2(packet-Vector2(5.3,4.8),Vector2(10.6,9.6)),false)

func approaching_hull(now:Vector2,next:Vector2)->bool:
	var inverse:=frame().affine_inverse()
	var old:=inverse*now
	var point:=inverse*next
	# Capsule around the timber hull; boats accidentally touching may back away.
	var old_gap:=old.distance_to(Vector2(0,clampf(old.y,-29,29)))
	var gap:=point.distance_to(Vector2(0,clampf(point.y,-29,29)))
	return gap<17 and gap<old_gap
