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

# Geometry2D takes packed points. Pack each bank once instead of
# converting two arrays for every corner of every predicted hull.
var upper_bank := PackedVector2Array(UPPER)
var lower_bank := PackedVector2Array(LOWER)
var upper_limit := bank_limit(upper_bank,true)
var lower_limit := bank_limit(lower_bank,false)
const REACH := 37 # longer than either diagonal, including the beam
const COLUMN := 32
static var channel := clear_water()
var line:=preload("res://ferry_line.gd").new()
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
	line.cancel()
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
	line.cancel()
	held.clear();target=Vector2.INF;speed=0;steering=0;stopped=true;rest_words="";keep(g)

static func bank_limit(bank:PackedVector2Array,upper:bool)->float:
	var limit:=bank[0].y
	for point in bank:
		limit=maxf(point.y,limit) if upper else minf(point.y,limit)
	return limit

func water(p:Vector2)->bool:
	if p.x<21 or p.x>944 or p.y<0 or p.y>448:return false
	if p.y<=upper_limit and Geometry2D.is_point_in_polygon(p,upper_bank):return false
	if p.y>=lower_limit and Geometry2D.is_point_in_polygon(p,lower_bank):return false
	return ((p-PIER)/Vector2(52,20)).length()>1

# Conservative bounds for the entire hull. Include both endpoints of
# every shoreline segment that could reach this column, even if they lie
# outside it. The narrow parts still use all six exact water tests.
static func clear_water()->PackedVector2Array:
	var bounds:=PackedVector2Array()
	for x in range(0,960,COLUMN):
		var a:=x-REACH
		var b:=x+COLUMN+REACH
		var top:=0.
		var bottom:=448.
		for edge in [UPPER,LOWER]:
			var upper:bool=edge==UPPER
			var p:Vector2=edge[-1]
			for q:Vector2 in edge:
				if maxf(p.x,q.x)>=a and minf(p.x,q.x)<=b:
					if upper:top=maxf(top,maxf(p.y,q.y))
					else:bottom=minf(bottom,minf(p.y,q.y))
				p=q
		bounds.append(Vector2(top+REACH,bottom-REACH))
	return bounds

func fits(at:Vector2,angle:float)->bool:
	if at.x>21+REACH and at.x<944-REACH:
		var span:=channel[floori(at.x/COLUMN)]
		if at.y>span.x and at.y<span.y and (absf(at.x-PIER.x)>52+REACH or absf(at.y-PIER.y)>20+REACH):
			return true
	var bow:=Vector2.from_angle(angle)
	var beam:=bow.orthogonal()*6
	for offset in [-31,0,36]:
		var cross:Vector2=at+bow*offset
		if not water(cross+beam) or not water(cross-beam):return false
	return true

func frame()->Transform2D:
	var half:=Vector2(480,WATER_HEIGHT*.5)/ZOOM
	var eye:=(pos+Vector2(95,-26)).clamp(half,Vector2(960,WATER_HEIGHT)-half)
	return Transform2D(0,Vector2.ONE*ZOOM,0,Vector2(480,WATER_HEIGHT*.5)-eye*ZOOM)

func drift()->float:
	return 7.0*sin((pos.x-94)/87.0)+2.5*cos(pos.x/39.0)

# Advance one hull, free of scene, audio and save side effects. The
# preview runs this exact motion on a second hull with the same trim.
func advance(dt:float)->bool:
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
	if not fits(proposed,heading):
		heading=old_heading
		return false
	pos=proposed
	return true

func step(g,dt:float)->void:
	if not advance(dt):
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
	line.follow(self)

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
	if down and line.active:
		line.cancel()
		if k in [KEY_ESCAPE,KEY_Q]:return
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
	if line.pointer(self,e,p):return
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
	line.begin(self,p)

func aim(p:Vector2)->void:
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
	if line.active:return line.caption()
	if stopped:return rest_words if not rest_words.is_empty() else "桨搭在船沿上，一家人陪你歇一会儿。"
	if show_words>0:return words
	if near_quay():return "沈娘：到红灯底下了。收了桨，船稳了就去船头接缆。"
	if pos.x<237:return "沈娘：苇尖底下浅。先把船头往敞水那边带一带。"
	if pos.x<442:return "爹：过了苇尖，往回收一点舵。看，那边露着两座石脚。"
	if pos.x<682:return "程素把豆子拢到身旁。他伸手指着残桥外边那道亮水。"
	return "豆子：那盏红灯！阿澄姐，那边就是西渡。"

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
	v.draw_set_transform(Vector2.ZERO)
	line.margins(v)
	v.draw_set_transform_matrix(cam)
	if line.active:line.paint(v)
	elif target.is_finite():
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
	line.hud(v,self)
