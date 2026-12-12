extends RefCounted

static var BEND: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/ferry_home_bend.webp")
static var FAMILY:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/homebound_family.webp")
static var CANOPY:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/homebound_canopy.webp")
const DIP:=preload("res://assets/water_dip.wav")
const START:=Vector2(94,162)
const QUAY:=Vector2(875,126)
const ZOOM:=1.68
const WATER_HEIGHT:=451
const REST:=Rect2(814,16,118,37)
const HAND:=Rect2(747,474,185,43)
const SAVE:=Rect2(335,268,132,39)
const SHEN:=Rect2(481,268,150,39)
const UPPER:=[Vector2(0,0),Vector2(960,0),Vector2(960,85),Vector2(935,111),Vector2(836,109),Vector2(791,88),Vector2(616,95),Vector2(515,105),Vector2(474,121),Vector2(432,160),Vector2(394,209),Vector2(373,240),Vector2(351,247),Vector2(318,231),Vector2(297,204),Vector2(270,172),Vector2(243,131),Vector2(226,108),Vector2(113,111),Vector2(0,137)]
const LOWER:=[Vector2(0,379),Vector2(86,407),Vector2(234,431),Vector2(382,420),Vector2(424,395),Vector2(512,372),Vector2(528,348),Vector2(574,332),Vector2(614,343),Vector2(634,377),Vector2(694,395),Vector2(724,415),Vector2(850,416),Vector2(960,390),Vector2(960,451),Vector2(0,451)]
const PIER:=Vector2(623,248)

var pos:=START
var heading:=0.0
var speed:=0.0
var trim:=0
var held:Dictionary={}
var target:=Vector2.INF
var stopped:=false
var skimmed:=false
var last_saved:=START
var wake:=PackedVector2Array()
var clock:=0.0
var rest_words:=""
var words:=""
var show_words:=0.0
var steering:=0.0
var under_canopy:=false

func open(g)->void:
	var draft:Dictionary=g.world.get("ferry_at_helm",{})
	pos=draft.get("at",START);heading=clampf(float(draft.get("heading",0)),-1.22,1.22)
	if not fits(pos,heading):pos=START;heading=0
	skimmed=draft.get("skimmed",false);trim=clampi(int(draft.get("trim",0)),-3,3)
	var seats:Array=g.world.get("ferry_seating",[])
	under_canopy=seats.find("father")==3
	last_saved=pos;speed=0;stopped=false;target=Vector2.INF;held.clear();wake.clear()
	clock=0;steering=0;words="";rest_words="";show_words=0
	g.screen="ferry_helm";g.moving=false;keep(g)

func keep(g)->void:
	last_saved=pos
	g.world["ferry_at_helm"]={"at":pos,"heading":heading,"skimmed":skimmed,"trim":trim}
	g.persist()

func rest(g)->void:
	held.clear();target=Vector2.INF;speed=0;steering=0;stopped=true;rest_words="";keep(g)

func water(p:Vector2)->bool:
	if p.x<21 or p.x>944 or p.y<0 or p.y>448:return false
	if Geometry2D.is_point_in_polygon(p,UPPER) or Geometry2D.is_point_in_polygon(p,LOWER):return false
	return ((p-PIER)/Vector2(52,20)).length()>1

func fits(at:Vector2,angle:float)->bool:
	var bow:=Vector2.from_angle(angle)
	var beam:=bow.orthogonal()*6
	for offset in [-31,0,36]:
		var line:Vector2=at+bow*offset
		if not water(line+beam) or not water(line-beam):return false
	return true

func frame()->Transform2D:
	var half:=Vector2(480,WATER_HEIGHT*.5)/ZOOM
	var eye:=(pos+Vector2(95,-26)).clamp(half,Vector2(960,WATER_HEIGHT)-half)
	return Transform2D(0,Vector2.ONE*ZOOM,0,Vector2(480,WATER_HEIGHT*.5)-eye*ZOOM)

func drift()->float:
	return 7.0*sin((pos.x-94)/87.0)+2.5*cos(pos.x/39.0)

func step(g,dt:float)->void:
	var toward:=0.0
	var drive:=0.0
	if target.is_finite():
		var gap:=target-pos
		if gap.length()<9 or gap.x < -4:
			target=Vector2.INF
		else:
			toward=clampf(gap.angle(),-1.19,1.19)
			drive=clampf(gap.length()/45,.30,1.0)
	else:
		toward=1.13*(float(held.has(KEY_DOWN) or held.has(KEY_S))-float(held.has(KEY_UP) or held.has(KEY_W)))
		drive=float(held.has(KEY_RIGHT) or held.has(KEY_D))-float(held.has(KEY_LEFT) or held.has(KEY_A))
	var desired:=drive*(56 if drive>=0 else 22)
	var accel:=19.0 if drive>0 else (37.0 if drive<0 else 12.0)
	speed=move_toward(speed,desired,accel*dt)
	var old_heading:=heading
	heading=move_toward(heading,toward,(.77-absf(trim)*.032)*dt)
	steering=move_toward(steering,clampf((heading-old_heading)/dt,-.8,.8),2.8*dt)
	var surge:=Vector2.from_angle(heading)*speed
	surge.y+=(drift()+trim*.65)*minf(absf(speed)/32,1.0)
	var proposed:=pos+surge*dt
	if fits(proposed,heading):
		pos=proposed
	else:
		heading=old_heading
		if absf(speed)>7:
			skimmed=true;words="沈娘：船头擦到浅水了。倒半桨，再顺着深色的水走。";show_words=3.2
			g.play_foley(DIP)
		var retreat:=pos-Vector2.from_angle(heading)*signf(speed)*2
		if fits(retreat,heading):pos=retreat
		speed=0;target=Vector2.INF
	if wake.is_empty() or wake[-1].distance_to(pos)>3.0:
		wake.append(pos)
		if wake.size()>30:wake.remove_at(0)
	if pos.distance_to(last_saved)>28:keep(g)

func tick(g,dt:float)->void:
	if stopped:return
	var left:=minf(dt,.32)
	clock+=left;show_words=maxf(0,show_words-left)
	while left>.00001:
		var span:=minf(left,1.0/60)
		step(g,span);left-=span

func near_quay()->bool:return pos.distance_to(QUAY)<35

func finish(g,own:bool)->void:
	g.world.erase("ferry_at_helm");held.clear();target=Vector2.INF
	if own:
		g.world["own_mooring"]=true;g.fact("ferry_helm");g.mooring.open(g,true);g.persist()
	else:
		g.world.erase("own_mooring");g.Mill.land(g,true)

func take_line(g)->void:
	if not near_quay():
		words="豆子指着右岸。西渡的红灯挂在木栈桥旁。";show_words=3
	elif absf(speed)>17:
		words="沈娘：船还走得急。先收桨，等船身慢下来。";show_words=3
	else:finish(g,true)

func key(g,k:Key,down:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q] and down:
		if stopped:stopped=false
		else:rest(g)
		return
	if stopped:
		if not down:return
		if k in [KEY_SPACE,KEY_E,KEY_ENTER]:stopped=false
		elif k==KEY_T:
			keep(g);g.return_to_title()
			if g.screen=="walk":g.screen="ferry_helm";rest_words="存档暂时没写好，再试一次。"
		elif k==KEY_G:finish(g,false)
		return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:
		if down:
			target=Vector2.INF;held[k]=true
		else:held.erase(k)
		return
	if not down:return
	if k in [KEY_E,KEY_ENTER]:take_line(g)
	elif k in [KEY_R,KEY_SPACE]:
		target=Vector2.INF;held.clear();words="我把桨放平，船还载着我们往前悠悠滑了一段。";show_words=2.3

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return
	if REST.has_point(p):key(g,KEY_ESCAPE,true);return
	if stopped:
		if SAVE.has_point(p):key(g,KEY_T,true)
		elif SHEN.has_point(p):key(g,KEY_G,true)
		elif HAND.has_point(p):stopped=false
		return
	if HAND.has_point(p):
		if near_quay() and absf(speed)<=17:take_line(g)
		else:key(g,KEY_R,true)
		return
	if p.y>=WATER_HEIGHT:return
	var at:Vector2=frame().affine_inverse()*p
	if at.distance_to(QUAY)<40:at=QUAY
	if not water(at):
		words="沈娘：挑块能走船的水面。";show_words=2;return
	if at.x<pos.x-4:
		words="沈娘：要倒船，按住 ← 倒半桨。";show_words=2
		held.clear();target=Vector2.INF
		speed=-13;return
	target=at;held.clear();show_words=0

func caption()->String:
	if stopped:return rest_words if not rest_words.is_empty() else "桨搭在船沿上，一家人陪你歇一会儿。"
	if show_words>0:return words
	if near_quay():return "沈娘：到红灯底下了。收了桨，船稳了就去船头接缆。"
	if pos.x<237:return "沈娘：苇尖底下浅。先把船头往敞水那边带一带。"
	if pos.x<442:return "爹：过了苇尖，往回收一点舵。看，那边露着两座石脚。"
	if pos.x<682:return "程素把豆子拢到身旁。他伸手指着残桥外边那道亮水。"
	return "豆子：那盏红灯！阿澄姐，那边就是西渡。"

func button(v,box:Rect2,text:String,light:=false)->void:
	v.draw_rect(box,Color("#eccea1") if light else Color("#304339ed"))
	v.center(box.get_center()+Vector2(0,6),text,16,Color("#344337") if light else v.CREAM)

func draw_wake(v)->void:
	if wake.size()<2 or absf(speed)<2:return
	for side in [-1,1]:
		var points:=PackedVector2Array()
		for i in range(1,wake.size()):
			var frac:=i/float(wake.size()-1)
			var d:=wake[i].direction_to(wake[i-1])
			points.append(wake[i]+d*27+d.orthogonal()*side*(5.8+13*(1-frac)))
		if points.size()>1:v.draw_polyline(points,Color(.89,.94,.84,.33*minf(absf(speed)/24,1)),1.2,true)

func draw(v,g)->void:
	var cam:=frame()
	v.draw_set_transform_matrix(cam)
	v.draw_texture_rect(BEND,Rect2(0,0,960,WATER_HEIGHT),false)
	draw_wake(v)
	if target.is_finite():
		var ring:=PackedVector2Array()
		for i in 27:
			var a:=i*TAU/26
			ring.append(target+Vector2(9*cos(a),3.5*sin(a)))
		v.draw_polyline(ring,Color("#f6e9c5c9"),1.15,true)
	var hull_axis:=Vector2(cos(heading),sin(heading)*.82)
	var boat:=cam*Transform2D(hull_axis,Vector2(steering*.032,1),pos+Vector2(0,sin(clock*1.9)))
	var family:=CANOPY if under_canopy else FAMILY
	var wide:=123.0
	var high:=wide*family.get_height()/family.get_width()
	var box:=Rect2(-wide*.52,-high*.81,wide,high)
	v.draw_set_transform_matrix(boat*Transform2D(0,Vector2(1,-.2),0,Vector2(1,2)))
	v.draw_texture_rect(family,box,false,Color("#325a4361"))
	v.draw_set_transform_matrix(boat);v.draw_texture_rect(family,box,false)
	var lapping:=PackedVector2Array()
	for i in 16:
		var t:=i/15.0
		lapping.append(Vector2(lerpf(-32,29,t),2.0+sin(PI*t)*2.2+.55*sin(clock*2.4+i*.63)))
	v.draw_polyline(lapping,Color(.94,.93,.77,.38),.8,true)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,330,67),false)
	v.label_text(Vector2(28,43),"归船 · "+("纸坊水口" if pos.x<327 else ("残桥水湾" if pos.x<710 else "西渡灯下")),23,v.CREAM,true)
	button(v,REST,"歇桨  Esc" if not stopped else "接着划  Esc")
	if stopped:
		v.draw_rect(Rect2(287,166,385,162),Color("#30453cf4"))
		v.center(Vector2(480,207),"把船稳在水上",24,v.CREAM)
		v.center(Vector2(480,239),"正在重玩，原来的进度会保留。" if v.g.sample_replay else "下回掌舵，还从这段河湾出发。",15,v.DIM)
		button(v,SAVE,"回标题  T");button(v,SHEN,"交给沈娘  G")
	v.rect(0,WATER_HEIGHT,960,89,Color("#2c4038"))
	v.label_text(Vector2(27,482),caption(),17,v.CREAM)
	v.label_text(Vector2(28,515),"点前方水面行船　·　↑ ↓ 掌舵　 → 摇桨　 ← 倒桨",15,v.DIM)
	var label:="继续掌舵  E" if stopped else ("去船头接缆  E" if near_quay() and absf(speed)<=17 else "收桨滑行  R")
	button(v,HAND,label,true)
