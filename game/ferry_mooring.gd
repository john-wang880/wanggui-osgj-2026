extends RefCounted

static var QUAY: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/west_mooring.webp")
static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")
static var COIL:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_moor_coil.webp")
static var CAST:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_moor_cast.webp")
static var PULLER:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_moor_pull.webp")
const Water:=preload("res://mooring_ink.gd")
const CORK:=preload("res://assets/water_dip.wav")
const POST:=Vector2(232,138)
const NECK:=Vector2(232,160)
const EXIT:=Rect2(786,18,148,36)
const HAND:=Rect2(769,474,163,43)

var homecoming:=false
var phase:="aim"
var aim:=Vector2.ZERO
var dragging:=false
var pulling:=false
var progress:=0.0
var strain:=0.0
var clock:=0.0
var flight:=0.0
var anchor:=Vector2.ZERO
var landing:=Vector2.ZERO
var drag_start:=Vector2.ZERO
var before_drag:=Vector2.ZERO
var caption:=""

func open(g,returning:bool)->void:
	homecoming=returning
	var draft:Dictionary=g.world.get(save_key(),{})
	progress=clampf(float(draft.get("progress",0)),0,.99)
	phase="tied" if draft.get("tied",false) else "aim"
	if phase=="aim":progress=0
	clock=0;strain=0;pulling=false;dragging=false;flight=0
	aim=POST+Vector2(98,40)
	caption="绕住了。按住收一段，手心发紧时松一松。" if phase=="tied" else ("沈娘把船头交给我。石阶上的红布桩，就是回家的地方。" if returning else "沈娘把缆圈递过来。岸上裹红布的那根桩，等我把圈儿搭过去。")
	g.screen="ferry_mooring";g.moving=false

func save_key()->String:return "return_mooring" if homecoming else "practice_mooring"

func keep(g)->void:
	g.world[save_key()]={"progress":progress,"tied":phase=="tied"}
	g.persist()

func bow()->Vector2:
	return Vector2(529-265*progress,291-80*progress)+Vector2(3*cos(clock*1.1),2.7*sin(clock*1.5))

func shoe()->Vector2:return bow()+Vector2(181,59)
func hand()->Vector2:return shoe()+Vector2(-37,-101)

func rope_hand()->Vector2:
	if phase=="tied":
		return shoe()+Vector2(-.36*170*PULLER.get_width()/PULLER.get_height(),-87)
	return hand() if phase=="aim" else shoe()+Vector2(16,-84)

func cancel_grip(g)->void:
	if pulling:keep(g)
	if dragging:aim=before_drag
	dragging=false;pulling=false

func leave(g)->void:
	cancel_grip(g)
	if homecoming:
		g.world.erase("return_mooring");g.world.erase("own_mooring")
		g.Mill.land(g,true)
	else:
		keep(g);g.screen="walk"

func finish(g)->void:
	pulling=false;dragging=false
	g.world.erase(save_key())
	if homecoming:
		g.world.erase("own_mooring");g.world["moored_family"]=true;g.Mill.land(g,true)
	else:
		g.world["learned_mooring"]=true;g.source="boatwoman"
		g.say("沈娘","船靠上了，你听，船帮只轻轻响了一声。下回接人回来，头缆就给你。");g.persist()

func cast_loop()->void:
	if phase!="aim":return
	dragging=false;flight=0;phase="cast";anchor=hand();landing=aim;caption=""

func offset_aim(delta:Vector2)->void:
	aim=(aim+delta).clamp(Vector2(35,66),Vector2(720,388))

func handle(g,k:Key,down:bool)->void:
	if dragging and down and k in [KEY_ESCAPE,KEY_Q]:cancel_grip(g);return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		if phase=="aim" and down:cast_loop()
		elif phase=="tied":
			if not down and pulling:keep(g)
			pulling=down
		return
	if not down:return
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if phase!="aim":return
	match k:
		KEY_LEFT,KEY_A:offset_aim(Vector2.LEFT*24)
		KEY_RIGHT,KEY_D:offset_aim(Vector2.RIGHT*24)
		KEY_UP,KEY_W:offset_aim(Vector2.UP*18)
		KEY_DOWN,KEY_S:offset_aim(Vector2.DOWN*18)

func catches(p:Vector2)->bool:
	return ((p-POST)/Vector2(35,23)).length()<=1

# A flick reaches farther than the hand. Once the loop reaches the post's
# radius, use the rest of the stroke to steer it, up to the post itself.
func reach(p:Vector2)->Vector2:
	var grip:=hand()
	var offset:=p-drag_start
	var radius:=grip.distance_to(POST)
	var direct:=smoothstep(.71,.97,grip.distance_to(p)/radius)
	offset=offset.lerp(p-grip,direct)
	var length:=offset.length()
	var distance:=minf(length*1.45,maxf(radius,length))
	return (grip+offset.normalized()*distance).clamp(Vector2(35,65),Vector2(840,407))

func course(t:float)->Vector2:
	var a:=anchor if phase=="cast" else hand()
	var b:=landing if phase=="cast" else aim
	return a.lerp(b,t)-Vector2(0,115*sin(t*PI))

# Test the same sagging line the player sees, even as the bow comes in.
func touches_rope(p:Vector2)->bool:
	var a:=rope_hand()
	var b:=NECK+Vector2(24,2)
	var t:=clampf(inverse_lerp(a.x,b.x,p.x),0.,1.)
	return p.distance_to(bight(a,b,(1.-strain)*46,t))<17.

static func bight(a:Vector2,b:Vector2,sag:float,t:float)->Vector2:
	return a.lerp(b,t)+Vector2(0,sag*sin(t*PI))

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if dragging:
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
			cancel_grip(g);return
		aim=reach(p)
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:
			if p.distance_to(drag_start)>=16 and Rect2(0,0,960,433).has_point(p):cast_loop()
			else:cancel_grip(g)
		elif pulling:pulling=false;keep(g)
		return
	if EXIT.has_point(p):leave(g);return
	if phase=="aim":
		if hand().distance_to(p)<65:
			before_drag=aim;drag_start=p;dragging=true;aim=hand()
		elif HAND.has_point(p):cast_loop()
	elif phase=="tied" and (HAND.has_point(p) or rope_hand().distance_to(p)<75 or touches_rope(p)):pulling=true

func update(g,dt:float)->void:
	clock+=dt
	if phase=="cast":
		flight=minf(1,flight+dt/.7)
		if flight>=1:
			if catches(landing):
				phase="tied";strain=0;caption="缆圈落在红布下了。握住缆收船，看它绷直就松手。";keep(g)
			else:
				phase="miss";flight=0;g.play_foley(CORK)
				caption="绳圈擦过了桩边。" if landing.x<POST.x+30 else "还差一截。沈娘把湿绳抖开，又递给我。"
	elif phase=="miss":
		flight=minf(1,flight+dt/.65)
		if flight>=1:phase="aim"
	elif phase=="tied":
		# Integrate grip in small steps, so slow frames cannot jump past a slip.
		var left:=minf(dt,1.0)
		while left>.00001 and g.screen=="ferry_mooring":
			var step:=minf(left,.025);left-=step
			if pulling:
				progress+=step*(.23 if homecoming else .30)
				strain+=step*(.64 if homecoming else .56)
				if strain>=1:
					progress=maxf(0,progress-.12);strain=.45;pulling=false
					caption="缆一绷，掌心滑掉了一截。歇一口气，再慢慢收。";keep(g)
				elif progress>=1:finish(g)
			else:strain=maxf(0,strain-step*.91)

func line(v,a:Vector2,b:Vector2,sag:float,c:Color)->void:
	var poly:=PackedVector2Array()
	for i in 29:
		var t:=i/28.0
		poly.append(bight(a,b,sag,t))
	v.draw_polyline(poly,Color("#614b36"),4.3,true)
	v.draw_polyline(poly,c,2.3,true)
	for i in range(2,28,2):v.draw_line(poly[i]-Vector2(.5,1),poly[i]+Vector2(.5,1),c.lightened(.32),1,true)

func loop(v,p:Vector2,size:Vector2,c:Color)->void:
	var poly:=PackedVector2Array()
	for i in 41:poly.append(p+Vector2(cos(i*TAU/40),sin(i*TAU/40))*size)
	v.draw_polyline(poly,Color("#665139"),4.5,true);v.draw_polyline(poly,c,2.7,true)

func draw(v,g)->void:
	v.draw_texture_rect(QUAY,Rect2(0,0,960,454),false)
	var deck:=bow()
	v.draw_texture_rect(HULL,Rect2(deck-Vector2(7,140),Vector2(1020,340)),false)
	if homecoming and g.ferry_seats.valid_layout(g.world.get("ferry_seating",[])):
		var order:Array=g.world.get("ferry_seating",[])
		for i in order.size():
			var id:String=order[i]
			var tex:Texture2D=g.ferry_seats.FIGURES[id]
			var h:float=g.ferry_seats.HEIGHTS[id]*.78
			var size:=Vector2(h*tex.get_width()/tex.get_height(),h)
			var seat:=deck+Vector2(239+i*151,20-i*4)
			var facing_left:bool=(id=="chengsu" and order.find("douzi")<i) or (id=="douzi" and order.find("chengsu")<i)
			if facing_left:v.draw_set_transform_matrix(Transform2D(Vector2.LEFT,Vector2.DOWN,Vector2(2*seat.x,0)))
			v.draw_texture_rect(tex,Rect2(seat-size*Vector2(.5,.65 if id!="basket" else .95),size),false)
			if facing_left:v.draw_set_transform(Vector2.ZERO)
	var foot:=shoe()
	v.draw_set_transform(foot+Vector2(0,-1),0,Vector2(1,.22))
	v.draw_circle(Vector2.ZERO,30,Color("#2a332c55"))
	v.draw_set_transform(Vector2.ZERO)
	var tex:=PULLER if phase=="tied" else (COIL if phase=="aim" else CAST)
	var h:=170.0
	var dim:=Vector2(h*tex.get_width()/tex.get_height(),h)
	v.draw_texture_rect(tex,Rect2(foot-Vector2(dim.x*(.50 if phase=="tied" else (.53 if phase=="aim" else .68)),h),dim),false)
	var rope:=Color("#ddbb7f")
	var grip:=rope_hand()
	match phase:
		"aim":
			Water.cast_hint(v,self)
		"cast","miss":
			var p:=course(flight) if phase=="cast" else landing.lerp(grip,flight)
			line(v,grip,p,12,rope);loop(v,p,Vector2(27,12),rope)
		"tied":
			var c:=rope.lerp(Color("#e89455"),clampf((strain-.55)*2.4,0,1))
			line(v,grip,NECK+Vector2(24,2),(1-strain)*46,c)
			var curve:=PackedVector2Array()
			for i in 25:curve.append(NECK+Vector2(27*cos(i*PI/24),7*sin(i*PI/24)))
			v.draw_polyline(curve,Color("#6a4f34"),5,true);v.draw_polyline(curve,c,3,true)
	Water.draw(v,self)
