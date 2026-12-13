extends RefCounted

static var CANAL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/bamboo_inlet.webp")
static var POLES: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/towed_bamboo.webp")
static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/market_bamboo_boat.webp")
static var CHILD: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_pole.webp")
static var TIED:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/market_bamboo_tied.webp")
const SPLASH := preload("res://assets/water_dip.wav")
const KNOCK := preload("res://assets/board_settle.wav")
const START := Vector2(177,165)
const DOCK := Vector2(852,160)
const RING := Vector2(938,124)
const FOOT := Vector2(479,698)
const TIE := Rect2(394,725,172,81)
const TOP_PIER := Rect2(291,114,163,84)
const LOW_PIER := Rect2(582,294,87,75)
const PAUSE := Rect2(830,16,108,35)
const ACTION := Rect2(777,476,160,39)
const DIRECTION := Rect2(599,476,163,39)
const RESUME := Rect2(302,280,104,38)
const TITLE := Rect2(418,280,115,38)
const HOME := Rect2(545,280,115,38)
const TOW_LENGTH := 99.0
const HITCH := 61.0

var bow := START
var heading := 0.0
var tow_angle := 0.0
var speed := 0.0
var keys := {}
var aim := Vector2.INF
var reverse_mouse := false
var paused := false
var clock := 0.0
var save_age := 0.0
var impact := Vector2.INF
var touch_age := 0.0
var hit_tow := false
var shove := Vector2.ZERO
var shove_left := 0.0
var wake_left := 0.0
var wake := PackedVector2Array()

func offer(g)->bool:
	return g.mother_walk.on_step(g) and g.mother_walk.mode=="offer" and g.mother_walk.kind()==1

func waits(g)->bool:
	return g.room=="quay" and g.world.get("bamboo_berthed",false) and not g.world.get("crew",false)

func at_quay(g)->bool:
	return waits(g) and g.hero.distance_to(FOOT)<85

func board(g)->void:
	if not offer(g):return
	g.mother_walk.mode="leaving"
	g.mother_walk.travel=0
	g.world["bamboo_passage"]={}
	open(g)

func open(g)->void:
	var saved:Dictionary=g.world.get("bamboo_passage",{})
	bow=saved.get("bow",START)
	heading=float(saved.get("heading",0))
	tow_angle=float(saved.get("tow_angle",0))
	if not is_finite(heading) or not is_finite(tow_angle) or not contact(bow,heading,tow_angle).is_empty():
		bow=START;heading=0;tow_angle=0
	paused=false;clock=0;touch_age=0;wake.clear();wake_left=0;stop()
	g.scene_walk.stop();g.screen="bamboo_inlet";g.moving=false;keep(g)

func keep(g)->void:
	g.world["bamboo_passage"]={"bow":bow,"heading":heading,"tow_angle":tow_angle}
	save_age=0;g.persist()

func stop()->void:
	keys.clear();aim=Vector2.INF;reverse_mouse=false;speed=0;shove_left=0

func rest(g)->void:
	stop();paused=true;keep(g)

func hitch(p:Vector2,a:float)->Vector2:
	return p-Vector2.from_angle(a)*HITCH

func tail(p:Vector2,a:float,tow:float)->Vector2:
	return hitch(p,a)-Vector2.from_angle(tow)*TOW_LENGTH

func in_water(p:Vector2)->bool:
	return p.x>2 and p.x<958 and p.y>127 and p.y<359 and not TOP_PIER.has_point(p) and not LOW_PIER.has_point(p)

func contact(p:Vector2,a:float,tow:float)->Dictionary:
	var axis:=Vector2.from_angle(a)
	var side:=axis.orthogonal()
	for length in [-40.,-20.,0.,22.,45.]:
		var half:=8.0 if absf(length)>35 else 15.0
		for offset in [-half,half]:
			var point:Vector2=p+axis*length+side*offset
			if not in_water(point):return {"at":point,"tow":false}
	var end:=tail(p,a,tow)
	axis=Vector2.from_angle(tow);side=axis.orthogonal()
	for i in 9:
		for offset in [-9.,9.]:
			var point:Vector2=end+axis*(TOW_LENGTH*i/8.)+side*offset
			if not in_water(point):return {"at":point,"tow":true}
	return {}

func ready()->bool:
	return absf(speed)<12 and bow.distance_to(DOCK)<44 and absf(wrapf(heading,-PI,PI))<.42 and absf(wrapf(tow_angle,-PI,PI))<.46 and tail(bow,heading,tow_angle).x>658

func land(g)->void:
	if not ready():return
	stop();g.world.erase("bamboo_passage");g.world["bamboo_berthed"]=true
	g.mother_walk.mode="waiting";g.mother_walk.capture_state(g)
	g.fact("bamboo_inlet");g.enter("quay",FOOT,3)
	g.alert("船工把竹捆系在内埠。“前面那条青边船，木牌还挂着。”",3.4)

func home(g)->void:
	stop();g.world.erase("bamboo_passage");g.world.erase("bamboo_berthed")
	g.enter("street",g.market_lock.WEST,3)
	var trip=g.mother_walk
	if trip.location=="street" and trip.foot.distance_to(trip.STREET[-1])<15:
		trip.mode="watch";trip.age=0;trip.travel=0;g.persist()
	g.alert("船工把我送回西渡低阶，竹梢在水上轻轻摇着。",3.2)

func away_from_bank(point:Vector2)->Vector2:
	for pier in [TOP_PIER,LOW_PIER]:
		if not pier.grow(2).has_point(point):continue
		var normal:=Vector2.DOWN if pier==TOP_PIER else Vector2.UP
		var edge:float=pier.end.y if pier==TOP_PIER else pier.position.y
		var gap:=absf(point.y-edge)
		if absf(point.x-pier.position.x)<gap:normal=Vector2.LEFT;gap=absf(point.x-pier.position.x)
		if absf(point.x-pier.end.x)<gap:normal=Vector2.RIGHT
		return normal
	if point.x<4:return Vector2.RIGHT
	if point.x>956:return Vector2.LEFT
	return Vector2.DOWN if point.y<200 else Vector2.UP

func fend(g)->void:
	if touch_age<=0 or shove_left>0:return
	stop();shove=away_from_bank(impact);shove_left=.65;touch_age=0
	g.play_foley(SPLASH)

func operate(g)->void:
	if ready():land(g)
	elif touch_age>0:fend(g)

func move_hull(g,dt:float,turn:float,drive:float)->void:
	speed=move_toward(speed,drive*(50.0 if drive>=0 else 29.0),dt*99)
	var next_angle:=wrapf(heading+turn*dt*.79,-PI,PI)
	var next:=bow+Vector2.from_angle(next_angle)*speed*dt
	var end:=tail(bow,heading,tow_angle)
	var new_tow:=end.angle_to_point(hitch(next,next_angle))
	var bump:=contact(next,next_angle,new_tow)
	if not bump.is_empty():
		if touch_age<=0 or impact.distance_to(bump.at)>19:g.play_foley(KNOCK)
		impact=bump.at;hit_tow=bump.tow;touch_age=2.2;speed=0
		return
	bow=next;heading=next_angle;tow_angle=new_tow
	if absf(speed)>3:wake_left=1.4
	var stern:=bow-Vector2.from_angle(heading)*43.
	if wake.is_empty() or wake[-1].distance_to(stern)>4.:
		wake.append(stern)
		if wake.size()>16:wake.remove_at(0)
	save_age+=dt
	if save_age>.75:keep(g)

func step(g,dt:float)->void:
	if paused:return
	var span:=minf(dt,.1)
	clock+=span;touch_age=maxf(0,touch_age-span)
	wake_left=maxf(0,wake_left-span)
	if wake_left==0:wake.clear()
	var steer:=float(keys.has(KEY_RIGHT) or keys.has(KEY_D))-float(keys.has(KEY_LEFT) or keys.has(KEY_A))
	var drive:=float(keys.has(KEY_UP) or keys.has(KEY_W))-float(keys.has(KEY_DOWN) or keys.has(KEY_S) or reverse_mouse)
	if aim.is_finite():
		var diff:=angle_difference(heading,bow.angle_to_point(aim))
		steer=clampf(diff*3.,-1,1)
		drive=1 if absf(diff)<.95 and bow.distance_to(aim)>8 else 0
	if shove_left>0:
		var slip:=minf(span,shove_left)
		var next:=bow+shove*slip*53.
		if contact(next,heading,tow_angle).is_empty():
			bow=next;save_age+=slip
			shove_left=maxf(0,shove_left-slip)
		else:shove_left=0
		return
	if drive!=0 or steer!=0 or speed!=0:move_hull(g,span,steer,drive)
	elif save_age>0:keep(g)

func key(g,k:Key,down:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q] and down:
		if paused:paused=false
		else:rest(g)
		return
	if paused:
		if not down:return
		match k:
			KEY_E,KEY_ENTER,KEY_SPACE:paused=false
			KEY_B:home(g)
			KEY_T:
				keep(g);g.return_to_title()
				if g.screen=="walk":g.screen="bamboo_inlet"
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE] and down:operate(g);return
	if k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D]:
		if down:keys[k]=true;aim=Vector2.INF
		else:keys.erase(k)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if aim.is_finite():aim=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:aim=Vector2.INF;reverse_mouse=false;return
	if PAUSE.has_point(p):key(g,KEY_ESCAPE,true);return
	if paused:
		if RESUME.has_point(p):paused=false
		elif TITLE.has_point(p):key(g,KEY_T,true)
		elif HOME.has_point(p):home(g)
		return
	if ACTION.has_point(p):operate(g);return
	if ready() and p.distance_to(RING)<49:land(g);return
	if touch_age>0 and p.distance_to(impact)<26:fend(g);return
	if DIRECTION.has_point(p):reverse_mouse=true;return
	if p.y<456:aim=p;keys.clear()

func sprite(v,img:Texture2D,center:Vector2,angle:float,length:float)->void:
	var size:=Vector2(length*img.get_width()/img.get_height(),length)
	v.draw_set_transform(center,angle+PI/2)
	v.draw_texture_rect(img,Rect2(-size*.5+Vector2(2,3),size),false,Color(.19,.27,.21,.35))
	v.draw_texture_rect(img,Rect2(-size*.5,size),false)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(CANAL,Rect2(0,0,960,456),false)
	var axis:=Vector2.from_angle(heading)
	var link:=hitch(bow,heading)
	var end:=tail(bow,heading,tow_angle)
	if wake.size()>1 and wake_left>0:
		for i in range(1,wake.size()):
			var side:=wake[i-1].direction_to(wake[i]).orthogonal()
			var fade:=float(i)/wake.size()
			for sign_ in [-1.,1.]:
				var offset:Vector2=side*sign_*(15.-fade*8.)
				v.draw_line(wake[i-1]+offset,wake[i]+offset,Color(.85,.89,.78,fade*.62*minf(wake_left,1.)),1.8,true)
	v.draw_line(bow-axis*42,link,Color("#755f42"),2.4,true)
	sprite(v,POLES,(link+end)*.5,tow_angle,TOW_LENGTH+2.)
	sprite(v,HULL,bow,heading,101.)
	var stroke:=sin(clock*4.)*3. if absf(speed)>2 else 0.
	v.draw_set_transform(bow+axis*18.,heading+PI/2+stroke*.018)
	v.draw_texture_rect(CHILD,Rect2(-8,-34,22,43),false)
	v.draw_set_transform(Vector2.ZERO)
	if shove_left>0:
		var grip:=impact+shove*(15.+(.65-shove_left)*53.)
		v.draw_line(impact,grip,Color("#c8a26f"),3.,true)
	if touch_age>0:
		v.draw_arc(impact,7.+3.*sin(clock*5.),0,TAU,27,Color(.95,.91,.77,minf(touch_age,.8)),1.5,true)
	if ready():
		v.draw_arc(RING,12.+sin(clock*3.)*2,0,TAU,34,Color("#efe3bd"),2,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,342,67),false)
	v.label_text(Vector2(25,42),"竹船进内埠",26,v.CREAM,true)
	g.testimony.button(v,PAUSE,"Esc　歇篙")
	v.draw_rect(Rect2(0,456,960,84),Color("#263e34"))
	var line:="船工把篙让给我。带着后面的长竹捆，去右岸挂红布的埠头。"
	if ready():line="竹捆已经顺直。就靠这里，搭住缆圈上岸。"
	elif touch_age>0:line="竹梢蹭了岸。点水圈用篙撑开，给长竹留个转身的空当。" if hit_tow else "船头挨着石沿了。倒一点，或朝水圈里点一篙。"
	elif bow.x>664:line="右上方的埠头挂着红布。把船身和长竹顺着岸摆直。"
	elif bow.x>422:line="南边的小码头伸进河里了。回头瞧瞧，竹尾还在拐弯。"
	v.label_text(Vector2(24,489),line,17,v.CREAM)
	v.label_text(Vector2(25,520),"按住水面引船　·　↑ ↓ 撑船或倒船　·　← → 掉头",15,v.MINT)
	g.testimony.button(v,DIRECTION,"按住倒船　↓")
	if ready():g.testimony.button(v,ACTION,"E　搭缆上岸")
	elif touch_age>0:g.testimony.button(v,ACTION,"E　撑离石沿")
	if paused:
		v.draw_rect(Rect2(273,173,414,164),Color("#253d33f8"))
		v.center(Vector2(480,216),"把篙搁在船边",23,v.CREAM,true)
		v.center(Vector2(480,252),"正在重玩，原来的进度会保留。" if v.g.sample_replay else "下回可以从这段水路接着走。",16,v.MINT)
		for item in [[RESUME,"E　继续"],[TITLE,"T　回标题"],[HOME,"B　回西渡"]]:g.testimony.button(v,item[0],item[1])

func quay_boat(v)->void:
	var poles:=Vector2(TIE.position.x-53.,TIE.end.y-11.)
	v.draw_polyline(PackedVector2Array([Vector2(387,740),poles+Vector2(25,0),TIE.position+Vector2(13,59)]),Color("#a3865f"),2,true)
	v.draw_set_transform(poles,PI*.51)
	v.draw_texture_rect(POLES,Rect2(-9,-57,18,114),false)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(TIED,TIE,false)
