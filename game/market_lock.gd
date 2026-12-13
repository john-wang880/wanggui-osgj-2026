extends RefCounted

const Trim:=preload("res://lock_ink.gd")
const Reach:=preload("res://paper_reach.gd")
static var BASIN: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/paper_lock_basin.webp")
static var VALVE: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/paper_lock_screw.webp")
static var DOOR: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/paper_lock_door.webp")
static var FRAME: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/paper_lock_frame.webp")
static var BOAT:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/market_greens_tied.webp")
static var PULL:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_moor_pull.webp")
const SCRAPE:=preload("res://assets/wood_slide.wav")
const SPLASH:=preload("res://assets/water_dip.wav")
const TOWPATH:=264.0
const LOW:=348.0
const HIGH:=301.0
const INLET:=297.0
const OUTLET_X:=252.0
const HOIST:=638.0
const ROPE_X:=661.0
const STAIRS:=869.0
const DIVIDE:=723.0
const VALVE_BOX:=Rect2(208,192,85,77)
const GATE_BOX:=Rect2(643,116,154,245)
const STAIRS_BOX:=Rect2(820,236,99,132)
const PAUSE:=Rect2(822,16,116,34)
const HAND:=Rect2(733,480,204,43)
const TITLE:=Rect2(324,272,134,38)
const BACK:=Rect2(484,272,152,38)
const WEST:=Vector2(503,683)

var foot:=385.0
var level:=0.0
var lift:=0.0
var crossing:=0.0
var admission:=0
var facing:=1
var gait:=0.0
var walking:=false
var aim:=INF
var station:=""
var held:Dictionary={}
var turning:=false
var rope_from:=INF
var stroke:=-1.
var line_offset:=0.
var paused:=false
var clock:=0.0
var words:=""
var speaking:=0.0
var save_age:=0.0

func offer(g)->bool:
	return g.mother_walk.on_step(g) and g.mother_walk.mode=="offer" and g.mother_walk.kind()==0

func return_trip(g)->bool:
	return g.room=="mill" and g.world.get("market_berthed",false) and not g.world.get("crew",false) and g.hero.distance_to(Reach.MILL_FOOT)<85

func board(g)->void:
	if not offer(g):return
	g.mother_walk.mode="leaving";g.mother_walk.travel=0
	g.world["market_passage"]={}
	open(g)

func open(g)->void:
	var saved:Dictionary=g.world["market_passage"]
	foot=clampf(float(saved.get("foot",390)),112,917)
	level=clampf(float(saved.get("level",0)),0,1)
	lift=clampf(float(saved.get("lift",0)),0,1)
	crossing=clampf(float(saved.get("crossing",0)),0,1)
	admission=clampi(int(saved.get("admission",0)),-1,1)
	facing=clampi(int(saved.get("facing",1)),1,2);clock=0;gait=0;save_age=0
	paused=false;words="";speaking=0;release()
	g.scene_walk.stop();g.screen="market_lock";g.moving=false;keep(g)

func release()->void:
	held.clear();aim=INF;station="";let_go();walking=false

func keep(g)->void:
	g.world["market_passage"]={"foot":foot,"level":level,"lift":lift,"crossing":crossing,"admission":admission,"facing":facing}
	save_age=0;g.persist()

func rest(g)->void:
	release();paused=true;keep(g)

func home(g)->void:
	var from_mill:bool=g.room=="mill"
	g.world.erase("market_passage");g.world.erase("market_berthed");release()
	g.enter("street",WEST,3)
	g.alert("阿婆把船头靠回西渡的低阶。" if from_mill else "阿婆把菜船撑回西渡，送我回到娘身边。",3)

func arrive(g)->void:
	g.world.erase("market_passage");g.world["market_berthed"]=true;release()
	g.fact("market_lock");g.enter("mill",Reach.MILL_FOOT,3)
	g.alert("踩上纸坊的石阶，阿婆把菜船系在梯子边等我。",3.4)

func tell(line:String)->void:
	words=line;speaking=2.9

func nearby()->String:
	if absf(foot-INLET)<55:return "inlet"
	if absf(foot-HOIST)<52:return "hoist"
	if absf(foot-STAIRS)<53:return "stairs"
	return ""

func operate(g,site:String,drain:=false)->void:
	match site:
		"inlet":
			if crossing>0:tell("阿婆已经把船撑进上游，水口留给下一条船。");return
			if drain:admission=0 if admission==-1 else -1
			else:admission=0 if admission==1 else 1
			g.play_foley(SPLASH);keep(g)
		"hoist":
			if lift>=1:tell("闸板挂住了。船从底下过，去右边的石梯会合。");return
			if level<.94:tell("闸板吃着两头的水劲。先让菜船浮到那道白水痕。");return
			if not turning:g.play_foley(SCRAPE)
			turning=true
		"stairs":
			if crossing>=1:arrive(g)
			else:tell("阿婆还在闸那边。等她把菜船撑过来。")
		_:tell("沿着石岸走。石壁下有水口，木闸旁垂着拉绳。")

func let_go()->void:
	turning=false
	rope_from=INF
	stroke=-1.
	line_offset=0.

func hoist(g,by:float)->void:
	lift=minf(1.,lift+by)
	if lift==1.:
		admission=1
		let_go()
		g.play_foley(SPLASH)

# A still press uses the ordinary paced lift. Pulling the loose end
# takes over the ratchet until release. A return stroke only takes slack.
func haul(g,p:Vector2)->void:
	if not turning or not is_finite(rope_from) or paused:return
	if level<.94 or nearby()!="hoist":
		let_go()
		return
	var length:=clampf(p.y-rope_from,0.,102.)
	if stroke<0.:
		if length<8.:return
		stroke=0.
	line_offset=clampf(p.x-ROPE_X,-26.,26.)
	var by:=length-stroke
	stroke=length
	if by>0.:hoist(g,by/232.)

func step(g,dt:float)->void:
	if paused:return
	var span:=minf(dt,.12)
	clock+=span;speaking=maxf(0,speaking-span)
	var before:=foot
	var direction:=int(held.has(KEY_D) or held.has(KEY_RIGHT))-int(held.has(KEY_A) or held.has(KEY_LEFT))
	if direction:foot=clampf(foot+direction*span*162,112,917)
	elif is_finite(aim):
		foot=move_toward(foot,aim,span*162)
		if foot==aim:
			var use:=station
			aim=INF;station=""
			if use!="":operate(g,use)
			if g.screen!="market_lock":return
	walking=before!=foot
	if walking:
		gait+=absf(foot-before);facing=2 if foot>before else 1
		if nearby()!="hoist":let_go()
	var old_level:=level
	var old_lift:=lift
	var old_cross:=crossing
	if crossing==0:level=clampf(level+span*admission*.24,0,1)
	if turning:
		if level<.94 or nearby()!="hoist":let_go()
		elif stroke<0.:hoist(g,.37*span)
	if lift==1 and level>=.94:
		crossing=move_toward(crossing,1,span*.15)
		level=move_toward(level,1,span*.15)
	if walking or level!=old_level or lift!=old_lift or crossing!=old_cross:
		save_age+=span
		if save_age>.80 or (crossing==1 and crossing!=old_cross):keep(g)

func instructions()->String:
	if speaking>0:return words
	if crossing>=1:
		if nearby()=="stairs":return "阿婆把篙搭上石梯。“到了。纸坊就在上头。”"
		return "阿婆把篙搭上石梯。沿岸走到她那儿，一起进纸坊。"
	if crossing>0:return "闸板挂稳了。阿婆低了低头，把菜船撑过木闸。"
	if lift>0 and level>=.94:return "闸绳的木齿一格格咬住了。再收些，给船让出空当。"
	if level>=.94:return "船沿和白水痕齐了。去木闸旁，把垂下来的绳收上来。"
	if admission>0:return "阿婆扶稳菜筐。看船沿慢慢升，快到石壁上那道白痕了。"
	if admission<0:return "塘里的水从小口退下去，菜船也跟着落了些。"
	return "阿婆朝石壁上一指：“先开红把手的小水口，把我送到白水痕那儿。”"

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:
		if paused:paused=false
		else:rest(g)
		return
	if paused:
		if not down:return
		if k in [KEY_ENTER,KEY_E,KEY_SPACE]:paused=false
		elif k==KEY_B:home(g)
		elif k==KEY_T:
			keep(g);g.return_to_title()
			if g.screen=="walk":g.screen="market_lock";tell("这回没存好，等一等再试。")
		return
	if k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		if down:held[k]=true;aim=INF;station=""
		else:held.erase(k)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		if down:operate(g,nearby())
		else:let_go()
	elif down and k==KEY_R and nearby()=="inlet":operate(g,"inlet",true)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if e.button_mask&MOUSE_BUTTON_MASK_LEFT:haul(g,p)
		return
	if not e is InputEventMouseButton or e.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:return
	if not e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			var by_hand:=is_finite(rope_from)
			let_go()
			if by_hand:keep(g)
			if station=="hoist":station=""
		return
	if PAUSE.has_point(p):key(g,KEY_ESCAPE,true);return
	if paused:
		if TITLE.has_point(p):key(g,KEY_T,true)
		elif BACK.has_point(p):home(g)
		elif HAND.has_point(p):paused=false
		return
	if HAND.has_point(p):
		if e.button_index==MOUSE_BUTTON_RIGHT and nearby()=="inlet":operate(g,"inlet",true)
		elif e.button_index==MOUSE_BUTTON_LEFT:operate(g,nearby())
		return
	var id:=""
	var at:=p.x
	if VALVE_BOX.grow(12).has_point(p):id="inlet";at=INLET
	elif STAIRS_BOX.has_point(p):id="stairs";at=STAIRS
	elif GATE_BOX.has_point(p):id="hoist";at=HOIST
	elif absf(p.y-TOWPATH)>37:return
	if e.button_index==MOUSE_BUTTON_RIGHT:
		if id=="inlet" and nearby()=="inlet":operate(g,id,true)
		return
	held.clear();let_go()
	if id!="" and id==nearby():
		aim=INF;station=""
		operate(g,id)
		if turning and id=="hoist" and absf(p.x-ROPE_X)<=28.:rope_from=p.y
		return
	aim=clampf(at,112,917);station=id

func water(v,start:float,finish:float,y:float)->void:
	var size:=BASIN.get_size()
	# Crop both reaches from a single stretch of water. Their waterlines
	# differ in height, but the two banks of reflected sunlight stay aligned.
	var scale_y:=size.y*.241/(540.-HIGH)
	var sample:=Rect2(start/960.*size.x,size.y*.758+(y-HIGH)*scale_y,(finish-start)/960.*size.x,(540.-y)*scale_y)
	v.draw_texture_rect_region(BASIN,Rect2(start,y,finish-start,540.-y),sample)
	var ripple:=PackedVector2Array()
	for i in 51:
		var f:=i/50.0
		ripple.append(Vector2(lerpf(start,finish,f),y+.7*sin(i*1.65+clock*1.2)))
	v.draw_polyline(ripple,Color("#c0cfb895"),1.4,true)

func button(v,box:Rect2,label:String,light:=false)->void:
	v.draw_rect(box,Color("#ead6ad") if light else Color("#30453bdc"))
	v.center(box.get_center()+Vector2(0,6),label,16,Color("#344339") if light else v.CREAM)

func draw(v)->void:
	v.draw_texture_rect(BASIN,Rect2(0,0,960,458),false)
	var y:=lerpf(LOW,HIGH,level)
	water(v,0,DIVIDE,y);water(v,DIVIDE,960,HIGH)
	for i in 15:
		var x:=342+i*8.0
		v.draw_line(Vector2(x,HIGH+sin(i)*1.4),Vector2(x+4,HIGH+sin(i+.3)),Color("#dbd9c4c8"),2.1,true)
	v.draw_texture_rect(VALVE,VALVE_BOX,false)
	# A dark opening and drips connect the small screw to the basin below it.
	v.draw_arc(Vector2(OUTLET_X,324),13,PI,TAU,20,Color("#514a3d"),6,true)
	v.draw_line(Vector2(OUTLET_X-12,324),Vector2(OUTLET_X+12,324),Color("#554a3c"),3,true)
	if admission==1 and level<.99 and y>318:
		for i in 5:
			var xx:=OUTLET_X-11+i*4.0
			v.draw_line(Vector2(xx,321),Vector2(xx+2,y+1.5*sin(clock*6+i)),Color("#d5ebd9a8"),2,true)
	for x in [STAIRS-12,STAIRS+12]:
		v.draw_line(Vector2(x,260),Vector2(x+4,339),Color("#574733"),5,true)
	for i in 7:
		var k:=i*11.0
		v.draw_line(Vector2(STAIRS-11+k*.05,264+k),Vector2(STAIRS+11+k*.05,264+k),Color("#a38962"),3.2,true)
	var gate_y:=251.0-lift*116.0
	v.draw_texture_rect(DOOR,Rect2(DIVIDE-55,gate_y,110,113),false)
	v.draw_line(Vector2(DIVIDE,141),Vector2(DIVIDE,gate_y+6),Color("#684b32"),2.7,true)
	v.draw_texture_rect(FRAME,Rect2(DIVIDE-77,115,154,251),false)
	# Show where the player can take the free end of the tackle.
	var pull:=sin(clock*8)*5.0 if turning else 0.0
	if stroke>=0.:pull=stroke*.1
	var grip:=Vector2(foot+10,TOWPATH-30+pull*.43) if turning else Vector2(ROPE_X,232)
	var end:=grip+Vector2(-1,7)
	if stroke>=0.:end=Vector2(ROPE_X+line_offset,239+stroke)
	Trim.rope(v,self,grip,end)
	var boat_x:=lerpf(461,867,smoothstep(0,1,crossing))
	var hull_y:=y+8+sin(clock*1.6)*1.1
	var size:=Vector2(181,181.0*BOAT.get_height()/BOAT.get_width())
	var box:=Rect2(-size.x*.5,-size.y+3,size.x,size.y)
	v.draw_set_transform(Vector2(boat_x,hull_y),0,Vector2(-1,-.22))
	v.draw_texture_rect(BOAT,box,false,Color("#63897974"))
	v.draw_set_transform(Vector2(boat_x,hull_y),0,Vector2(-1,1));v.draw_texture_rect(BOAT,box,false)
	v.draw_set_transform(Vector2.ZERO)
	# The near upright briefly occludes the hull as it rows through the throat.
	var frame_size:=FRAME.get_size()
	v.draw_texture_rect_region(FRAME,Rect2(DIVIDE+51,115,26,251),Rect2(frame_size.x*128/154,0,frame_size.x*26/154,frame_size.y))
	var look:=facing
	if not walking and nearby()=="inlet":look=1
	elif not walking and nearby()=="hoist":look=2
	if turning:
		var height:=70.0-pull*.70
		var width:=height*PULL.get_width()/PULL.get_height()
		v.draw_set_transform(Vector2(foot,TOWPATH),0,Vector2(-1,1))
		v.draw_texture_rect(PULL,Rect2(-width*.5,-height,width,height),false)
		v.draw_set_transform(Vector2.ZERO)
	else:v.draw_person("acheng",Vector2(foot,TOWPATH),look,floori(gait/12)%4 if walking else 0,1.48)
	Trim.draw(v,self)

func quay_boat(v)->void:
	var w:=139.0
	var h:=w*BOAT.get_height()/BOAT.get_width()
	v.draw_texture_rect(BOAT,Rect2(Reach.MILL_TIE+Vector2(-57,-h+7),Vector2(w,h)),false)
