extends RefCounted

static var POOL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/sieve_pool.webp")
const DRY_SIEVE:=preload("res://assets/sieve_lift.webp")
const UNDER_SIEVE:=preload("res://assets/sieve_water.webp")
const SIEVE_PATCH:=Rect2(712,215,240,180)
const DIP:=preload("res://assets/water_dip.wav")
const STEP:=Vector2(193,65)
const START:=Vector2(188,145)
const BASKET:=Vector2(797,311)
const WATER:=Rect2(18,115,852,326)
const BACK:=Rect2(820,18,114,36)
const HAND:=Rect2(742,478,187,42)
const WAVE_SPEED:=160.0
const REACH:=119.0
enum Phase { IN_HAND, AFLOAT, CAUGHT }

var phase:=Phase.IN_HAND
var boat:=START
var speed:=Vector2.ZERO
var heading:=0.0
var finger:=Vector2(-40,0)
var key_aim:=false
var ripples:Array[Dictionary]=[]
var putting_down:=0.0
var lift_time:=0.0
var empty_time:=0.0
var resting:=false
var cooldown:=0.0
var save_time:=0.0
var words:=""

func reset()->void:
	phase=Phase.IN_HAND;putting_down=0;lift_time=0;empty_time=0;resting=false;boat=STEP;speed=Vector2.ZERO;heading=0
	ripples.clear();finger=Vector2(-40,0);cooldown=0;save_time=0;key_aim=false

func open(g)->void:
	if not g.notes.has("paper_boat"):return
	reset();words="豆子把筛沿浸进水里：「姐，你把船放下来！」"
	var saved:Variant=g.world.get("paper_current_"+g.room)
	if saved is Vector2 and saved.is_finite() and WATER.has_point(saved):
		boat=saved;phase=Phase.AFLOAT;words="豆子还守着那只竹筛，纸船又顺水往下走了。"
	g.screen="paper_current";g.scene_walk.stop();g.moving=false

func keep(g)->void:
	var id:String="paper_current_"+g.room
	if phase==Phase.AFLOAT:g.world[id]=boat
	else:g.world.erase(id)
	g.persist()

func release(g)->void:
	reset();phase=Phase.AFLOAT;boat=START;putting_down=1
	words="指尖拨哪里，水纹就从哪里散开。豆子在下游等。"
	g.play_foley(DIP);keep(g)

func rest(g)->void:
	if phase==Phase.AFLOAT:
		resting=true;keep(g)

func close(g)->void:
	keep(g);g.screen="walk"

func inside_sieve()->bool:
	return ((boat-BASKET)/Vector2(53,45)).length()<=1

func lift(g)->void:
	if phase!=Phase.AFLOAT:return
	if not inside_sieve():
		empty_time=.68
		words="豆子把空筛放回水里：「等船头进来再叫我！」"
		return
	phase=Phase.CAUGHT;empty_time=0;lift_time=0;speed=Vector2.ZERO;ripples.clear()
	if not g.notes.has("caught_paper"):g.world["paper_sieve_bank"]=g.room;g.fact("caught_paper")
	words="豆子托起竹筛。船舷上的小鱼也跟着出了水。" if g.world.get("paper_boat_face","")=="outside" else "豆子托起竹筛，弯腰往船肚里看：「鱼还睡在这儿！」"
	g.play_foley(preload("res://assets/paper_rustle.wav"));keep(g)

func splash(g,at:Vector2)->void:
	if not WATER.has_point(at) or cooldown>0:return
	if boat.distance_to(at)<13:
		words="豆子轻声说：「从旁边拨，碰着它就湿啦。」";return
	if ripples.size()>=6:ripples.pop_front()
	ripples.append({"center":at,"radius":0.0,"spent":false})
	cooldown=.18;words="";g.play_foley(DIP)

func finger_at()->Vector2:
	return (boat+finger).clamp(WATER.position+Vector2.ONE,WATER.end-Vector2.ONE)

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:close(g);return
	if resting:resting=false;return
	if k==KEY_R:release(g);return
	if k==KEY_SPACE:
		if phase==Phase.AFLOAT:lift(g)
		else:release(g)
		return
	if k in [KEY_E,KEY_ENTER]:
		if phase==Phase.AFLOAT:splash(g,finger_at())
		else:release(g)
		return
	if phase!=Phase.AFLOAT:return
	var dir:=Vector2.ZERO
	if k in [KEY_LEFT,KEY_A]:dir=Vector2.LEFT
	elif k in [KEY_RIGHT,KEY_D]:dir=Vector2.RIGHT
	elif k in [KEY_UP,KEY_W]:dir=Vector2.UP
	elif k in [KEY_DOWN,KEY_S]:dir=Vector2.DOWN
	if dir!=Vector2.ZERO:finger=dir*43;key_aim=true

func pointer(g,at:Vector2)->void:
	key_aim=false
	if BACK.has_point(at):close(g);return
	if resting:resting=false;return
	if phase!=Phase.AFLOAT:
		if HAND.has_point(at) or at.distance_to(boat)<54:release(g)
		return
	if HAND.has_point(at) or at.distance_to(BASKET)<53:lift(g);return
	splash(g,at)

func spread(step:float)->void:
	for i in range(ripples.size()-1,-1,-1):
		var wave:=ripples[i]
		var previous:float=wave.radius
		wave.radius+=step*WAVE_SPEED
		var at:Vector2=wave.center
		var dist:=boat.distance_to(at)
		if not wave.spent and dist>=previous-9 and dist<=wave.radius+9:
			speed=(speed+at.direction_to(boat)*lerpf(120,36,clampf(dist/REACH,0,1))).limit_length(166)
			wave.spent=true
		if wave.radius>REACH:ripples.remove_at(i)

func tick(g,dt:float)->void:
	if resting:return
	if phase==Phase.CAUGHT:lift_time=minf(1,lift_time+dt*1.7);return
	empty_time=maxf(0,empty_time-dt);putting_down=maxf(0,putting_down-dt*3.0)
	if phase!=Phase.AFLOAT:return
	var remaining:=minf(dt,.5)
	while remaining>.00001:
		var step:=minf(remaining,.025);remaining-=step
		cooldown=maxf(0,cooldown-step);spread(step)
		var flow:=Vector2(25,3.6*sin(boat.x*.016))
		var eddy:=boat-Vector2(448,253)
		flow+=eddy.orthogonal()*.30*exp(-eddy.length_squared()/6800)
		var drift:=speed+flow
		boat+=drift*step;boat.y=clampf(boat.y,WATER.position.y+17,WATER.end.y-17)
		boat.x=maxf(40,boat.x)
		speed*=exp(-1.62*step)
		heading=lerp_angle(heading,drift.angle(),1-exp(-step*2.8))
		if boat.x>WATER.end.x-13:
			reset();words="纸船擦过筛边。豆子沿着石阶追了两步，又把船递回来。";keep(g);return
	save_time+=dt
	if save_time>=1.1:save_time=0;keep(g)

func lifting()->float:
	return smoothstep(0,1,lift_time) if phase==Phase.CAUGHT else sin(PI*empty_time/.68)*.6

func sieve(v)->void:
	var amount:=lifting()
	if amount<=.004:return
	var rise:=Vector2(-18,-28)*amount
	v.draw_texture_rect(UNDER_SIEVE,SIEVE_PATCH,false)
	v.draw_texture_rect(DRY_SIEVE,Rect2(SIEVE_PATCH.position+Vector2(-1,4)*amount,SIEVE_PATCH.size),false,Color(.17,.23,.19,.35*amount))
	v.draw_texture_rect(DRY_SIEVE,Rect2(SIEVE_PATCH.position+rise,SIEVE_PATCH.size),false)
	for i in 5:
		var foot:=BASKET+Vector2(-42+i*18,45-absf(i-2)*4)+rise
		var length:=maxf(0,1-absf(amount-0.6-i*.04)*2.8)*12
		if length>1:v.draw_line(foot+Vector2(0,4),foot+Vector2(0,4+length),Color("#d3eee0ac"),1.2,true)

func paper(v,g)->void:
	var lean:=heading
	if cos(lean)<0:lean=wrapf(lean+PI,-PI,PI)
	var bob:=sin(g.age*3)*.8 if phase==Phase.AFLOAT else 0.0
	var at:=boat.lerp(STEP,smoothstep(0,1,putting_down))+Vector2(0,bob)
	if phase==Phase.AFLOAT and putting_down<.02:
		v.draw_set_transform(at,heading,Vector2.ONE)
		for side in [-1,1]:
			v.draw_polyline(PackedVector2Array([Vector2(-13,5*side),Vector2(-26,8*side),Vector2(-39,11*side)]),Color("#dae6c677"),1.1,true)
		v.draw_set_transform(Vector2.ZERO)
	if phase==Phase.CAUGHT:at=boat.lerp(BASKET,lifting()*.53)+Vector2(-18,-28)*lifting()
	v.draw_set_transform(at+Vector2(3,5),lean,Vector2(1,.42))
	v.draw_circle(Vector2.ZERO,25,Color("#43564b55"))
	v.draw_set_transform(at,lean,Vector2.ONE)
	folded_hull(v)
	v.draw_set_transform(at+(Vector2(11,5) if g.world.get("paper_boat_face","")=="outside" else Vector2(-11,-4)).rotated(lean),lean,Vector2(.13,.085))
	v.fish_watermark(Color("#736947"))
	v.draw_set_transform(Vector2.ZERO)

static func paper_face(v,shape:PackedVector2Array,tint:Color)->void:
	var uv:=PackedVector2Array()
	for corner in shape:uv.append((corner+Vector2(38,27))/Vector2(80,46))
	v.draw_polygon(shape,PackedColorArray([tint]),uv,preload("res://assets/piling_paper.webp"))

static func folded_hull(v)->void:
	var bow:=Vector2(33,-5);var stern:=Vector2(-32,-7)
	var lip:=Vector2(1,3);var keel:=Vector2(4,12)
	paper_face(v,PackedVector2Array([stern,Vector2(-9,-9),bow,lip]),Color("#9d885e"))
	paper_face(v,PackedVector2Array([Vector2(-17,-2),Vector2(2,-20),lip]),Color("#cbb486"))
	paper_face(v,PackedVector2Array([Vector2(2,-20),Vector2(17,-4),lip]),Color("#f5e7c8"))
	paper_face(v,PackedVector2Array([stern,lip,keel,Vector2(-21,7)]),Color("#ebd7a8"))
	paper_face(v,PackedVector2Array([lip,bow,Vector2(19,7),keel]),Color("#c5aa7d"))
	v.draw_polyline(PackedVector2Array([stern,lip,bow]),Color("#fff3cd"),1.5,true)

func draw(v,g)->void:
	v.draw_texture_rect(POOL,Rect2(0,0,960,540),false)
	for wave in ripples:
		var rad:float=wave.radius
		var glow:=Color("#fff4ba");glow.a=.92*(1-smoothstep(.49,1,rad/REACH))
		var shade:=Color("#254f48");shade.a=glow.a*.58
		v.draw_arc(wave.center,maxf(1,rad+1.6),0,TAU,64,shade,1.8,true)
		v.draw_arc(wave.center,maxf(1,rad),0,TAU,64,glow,1.7,true)
		if rad>10:v.draw_arc(wave.center,rad-8,-.2,PI*1.66,60,glow*.8,1.0,true)
	if key_aim and phase==Phase.AFLOAT:
		v.draw_arc(finger_at(),7,0,TAU,24,Color("#ffedbb"),1.5,true)
	sieve(v)
	paper(v,g)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,193,64),false)
	v.label_text(Vector2(30,45),"豆子的纸船",27,v.CREAM,true)
	v.draw_rect(BACK,Color("#2e443de8"));v.center(BACK.get_center()+Vector2(0,5),"起身　Esc",15,v.CREAM)
	v.rect(0,453,960,87,Color("#2b4038"))
	var caption:=words
	if phase==Phase.AFLOAT and inside_sieve():caption="船头进筛了。豆子看过来，等你叫他提起。"
	if caption=="":caption="水波碰着哪一侧，纸船就往另一侧荡过去。"
	if resting:caption="纸船停在这儿。点一下水面，接着放船。"
	v.label_text(Vector2(28,485),caption,17,v.CREAM)
	var tip:="点纸船，轻轻放下水"
	if phase==Phase.AFLOAT:tip="点船边拨水　·　方向键选择船侧，E 拨水　·　空格提筛　·　R 重放"
	elif phase==Phase.CAUGHT:tip="鱼纹还是你们折船时选的那一面。"
	v.label_text(Vector2(28,516),tip,14,v.DIM)
	v.draw_rect(HAND,Color("#dec69a"))
	var button:="放纸船下水　E" if phase==Phase.IN_HAND else ("再放一次　R" if phase==Phase.CAUGHT else "叫豆子提筛")
	v.center(HAND.get_center()+Vector2(0,6),button,16,Color("#33443a"))
