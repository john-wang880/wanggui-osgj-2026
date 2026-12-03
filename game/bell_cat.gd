extends RefCounted

const STEPS:=[preload("res://assets/cat_near_stride.webp"),preload("res://assets/cat_far_stride.webp")]
const SIT:=preload("res://assets/cat_listens.webp")
const KITTEN:=preload("res://assets/cat_kitten.webp")
const CHIME:=preload("res://assets/little_bell.wav")
const MEW:=preload("res://assets/cat_call.wav")
const MAT:=Vector2(174,508)
const CLOTH:=Vector2(345,299)
const NOSE:=Vector2(357,313)
const ACTION:=Rect2(770,398,171,35)

var room:=""
var foot:=MAT
var path:=PackedVector2Array()
var index:=0
var mode:="listen"
var left:=true
var moving:=false
var stride:=0.0
var echo:=0.0
var origin:=Vector2.ZERO
var rest_time:=0.0
var peek:=0.0
var walked:=0.0

func store(g)->void:
	g.world["bell_cat"]={"room":room,"at":foot,"path":path.duplicate(),"index":index,"mode":mode,"left":left,"peek":peek}

func capture(g)->void:
	if room!="" and room==g.room:store(g)

func enter(g)->void:
	var record:Dictionary=g.world.get("bell_cat",{})
	room=record.get("room","");foot=record.get("at",MAT);mode=record.get("mode","listen")
	path=record.get("path",PackedVector2Array()).duplicate();index=clampi(int(record.get("index",0)),0,path.size())
	left=record.get("left",true);peek=clampf(float(record.get("peek",0)),0,1)
	moving=false;stride=0;echo=0;rest_time=0;walked=0

func can_ring(g)->bool:
	if not g.world.get("bell",false) or g.room not in ["street","market"]:return false
	if room=="":return g.room=="street" and g.hero.distance_to(MAT)<200
	if mode=="together":return room==g.room and g.hero.distance_to(foot)<155
	return room==g.room and g.hero.distance_to(foot)<350

func start(g)->void:
	g.screen="walk"
	if room!="":
		if room!=g.room:g.alert("篮边只剩下几枚爪印，橘子在染坊的小门那一头。")
		else:ring(g)
		return
	room="street";foot=MAT;mode="listen";path.clear();index=0;echo=0
	g.alert("我把铜铃拢进手心，走几步再摇。橘子朝我竖起耳朵。",3.5)
	g.play_foley(CHIME);g.persist();g.renderer.queue_redraw()

func go(g,to:Vector2)->bool:
	var route=g.minimap.walking_route
	route.configure(g)
	path=route.links.short_path(g,foot,to,route.people);index=1
	return path.size()>1

func ring(g)->void:
	if not can_ring(g):return
	if room=="":start(g);return
	if mode=="together":
		g.alert("橘子眯起眼睛。小灰猫用两只爪子抱住了它的尾尖。",3)
		g.play_foley(MEW);g.cat_greeting.open(g);return
	if mode=="emerge":return
	if mode=="peek":
		g.alert("布底下露出一双眼睛。我把铃收在手心，往后让几步。",3)
		return
	var distance:float=foot.distance_to(g.hero)
	if rest_time>.16:return
	var repeated:=echo>.48
	echo=1.25;origin=g.hero;g.play_foley(CHIME)
	if repeated and distance<100:
		path.clear();index=0;mode="shy";rest_time=1.8
		g.alert("铃挨得太近，接连响了两次。橘子把爪子收回去了。",2.0)
	elif distance>235:
		g.alert("这声铃绕得太远。回到能看清它耳朵的地方再摇。",2.1)
	else:
		mode="listen"
		var target:Vector2=g.hero+g.hero.direction_to(foot)*(14 if g.world.has("cat_trust") else 24)
		if room=="market" and g.hero.distance_to(CLOTH)<81:target=NOSE
		if distance<27 and target!=NOSE:
			left=foot.x>g.hero.x;g.alert("它抬头等着。往前走些，再摇一下。",1.7)
		elif not go(g,target):g.alert("猫绕不过这一头的东西。换到过道上，它能跟近些。",2.4)
		else:
			left=foot.x>path[index].x
			g.alert("橘子认出捏铃的手，贴近了几步。" if g.world.has("cat_trust") else "橘子把尾巴竖起来，循着刚才那声铃走。",1.7)
	g.persist();g.renderer.queue_redraw()

func through_gate(g,dest:String)->void:
	if room!=g.room or mode not in ["listen","shy"]:return
	var threshold:Vector2=g.local_spots["net_pass" if g.room=="street" else "dye_pass"].p
	if foot.distance_to(threshold)>86:return
	room=dest;foot=Vector2(194,473) if dest=="market" else Vector2(79,494)
	mode="listen";path.clear();index=0;store(g)

func step(g,dt:float)->void:
	moving=false
	if g.room!=room or g.screen!="walk":return
	var span:=minf(dt,.12)
	echo=maxf(0,echo-span);rest_time=maxf(0,rest_time-span)
	if mode=="shy" and rest_time<=0:mode="listen"
	if mode=="emerge":
		peek=move_toward(peek,1,span*.7)
		if peek==1:
			mode="together";g.fact("bell_kitten");g.play_foley(MEW);g.persist()
			g.alert("灰团子挨着橘子坐下。小满笑着把布角往上夹了一截。",3.5)
		return
	if mode=="peek":
		if g.hero.distance_to(CLOTH)>100:
			mode="emerge";peek=0;g.persist()
		return
	if index>=path.size():return
	var before:=foot
	foot=foot.move_toward(path[index],span*103)
	var delta:=foot-before
	if absf(delta.x)>.05:left=delta.x<0
	var d:=delta.length()
	moving=d>.01;stride+=d;walked+=d
	if foot==path[index]:
		index+=1
		if index==path.size():
			path.clear();index=0;moving=false
			if room=="market" and foot.distance_to(NOSE)<8:
				mode="peek";left=true;g.renderer.queue_redraw();g.play_foley(MEW)
				g.alert("橘子蹲住了。布脚下还露着一对灰耳朵。往后让些地方。",3.4)
			g.persist()
	if walked>24:walked=0;g.persist()

func cat_at(v,tex:Texture2D,at:Vector2,height:float,faces_left:bool)->void:
	var size:=tex.get_size()*(height/tex.get_height())
	v.draw_texture_rect(preload("res://assets/foot_shadow.tres"),Rect2(at-Vector2(size.x*.33,3),Vector2(size.x*.70,6)),false)
	v.draw_set_transform(at,0,Vector2(1 if faces_left else -1,1))
	v.draw_texture_rect(tex,Rect2(-size.x*.5,-height,size.x,height),false)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	if g.room!=room or room=="":return
	if mode in ["peek","emerge","together"]:
		var end:=NOSE+Vector2(-28,6)
		if mode=="peek":
			var portion:=Rect2(0,0,KITTEN.get_width(),KITTEN.get_height()*.40)
			v.draw_texture_rect_region(KITTEN,Rect2(CLOTH-Vector2(10,8),Vector2(19,10)),portion)
		else:cat_at(v,KITTEN,CLOTH.lerp(end,smoothstep(0,1,peek)),25,false)
	var texture:Texture2D=STEPS[floori(stride/11)%2] if moving else SIT
	cat_at(v,texture,foot,(39.0 if moving else (31.0 if mode=="shy" else 40.0)),left)
	if echo>0:
		var fraction:=1-echo/1.25
		for i in 2:
			var r:=8+fraction*26+i*6
			v.draw_arc(origin-Vector2(0,27),r,-2.90,-2.20,12,Color(.98,.90,.65,(1-fraction)*.88),1.7,true)

func click(g,world_point:Vector2)->bool:
	if not can_ring(g):return false
	var at:=foot if room!="" else MAT
	if Rect2(at-Vector2(25,42),Vector2(50,49)).has_point(world_point):
		ring(g);return true
	if room=="market" and mode=="peek" and world_point.distance_to(CLOTH)<29:
		ring(g);return true
	return false

func hud(v,g)->void:
	if not can_ring(g) or mode in ["peek","emerge"]:return
	var label:="轻摇铜铃" if mode!="together" else "看看两只猫"
	v.draw_rect(ACTION,Color("#2d4238eb"))
	v.draw_key(ACTION.position+Vector2(8,6),"B",24)
	v.label_text(ACTION.position+Vector2(43,24),label,16,v.CREAM)
