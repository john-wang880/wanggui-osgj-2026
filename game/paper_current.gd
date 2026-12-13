extends RefCounted

static var POOL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/sieve_pool.webp")
static var DRY_SIEVE: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/sieve_lift.webp")
static var UNDER_SIEVE: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/sieve_water.webp")
const SIEVE_PATCH:=Rect2(712,215,240,180)
const DIP:=preload("res://assets/water_dip.wav")
const Art:=preload("res://sieve_ink.gd")
const BANK:="水边放船"
const STEP:=Vector2(288,68)
const START:=Vector2(188,145)
const BASKET:=Vector2(797,311)
const WATER:=Rect2(18,115,852,326)
const BACK:=Rect2(820,18,114,36)
const HAND:=Rect2(742,478,187,42)
const WAVE_SPEED:=160.0
const REACH:=119.0
enum Phase { IN_HAND, AFLOAT, CAUGHT }

var petals := preload("res://petal_run.gd").new()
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
var down:=Vector2.INF
var drag:=Vector2.ZERO

func invited(g)->bool:
	return g.screen=="talk" and g.room in ["mill","street"] and g.source=="douzi" and g.speaker=="豆子" and g.last_action=="paper_launch" and g.notes.has("paper_boat") and g.lines.size()==2 and g.lines[0].contains(BANK)

func follow(g)->void:
	g.lines.clear()
	g.after=""
	open(g)

func moving()->bool:
	return not resting and (phase==Phase.AFLOAT or (phase==Phase.CAUGHT and lift_time<1.))

func cancel()->void:
	down=Vector2.INF
	drag=Vector2.ZERO

func stroke()->Vector2:
	# A longer gesture starts the disturbance nearer the paper. It still
	# has to propagate through the water before it reaches the hull.
	var distance:=lerpf(59.,22.,clampf((drag.length()-12.)/102.,0.,1.))
	return (boat-drag.normalized()*distance).clamp(WATER.position+Vector2.ONE,WATER.end-Vector2.ONE)


func reset()->void:
	cancel()
	petals.reset()
	phase=Phase.IN_HAND;putting_down=0;lift_time=0;empty_time=0;resting=false;boat=STEP;speed=Vector2.ZERO;heading=0
	ripples.clear();finger=Vector2(-40,0);cooldown=0;save_time=0;key_aim=false

func open(g)->void:
	if not g.notes.has("paper_boat"):return
	reset();words="豆子把筛沿浸进水里：「姐，你把船放下来！」"
	var saved:Variant=g.world.get("paper_current_"+g.room)
	if saved is Vector2 and saved.is_finite() and WATER.has_point(saved):
		boat=saved;phase=Phase.AFLOAT;words="豆子还守着那只竹筛，纸船又顺水往下走了。"
		if g.notes.has("caught_paper"):
			petals.resume(g.world,g.room)
			if petals.active:words=petals.hint()
	g.screen="paper_current";g.scene_walk.stop();g.moving=false

func keep(g)->void:
	var id:String="paper_current_"+g.room
	if phase==Phase.AFLOAT:g.world[id]=boat
	else:g.world.erase(id)
	petals.save_at(g.world,g.room,phase==Phase.AFLOAT)
	g.persist()

func offers_petals(g)->bool:
	return phase!=Phase.AFLOAT and g.notes.has("caught_paper")

func release(g,with_petals:=false)->void:
	reset();phase=Phase.AFLOAT;boat=START;putting_down=1
	words="从船身朝竹筛划一下，松手。水纹会从船后推过来。"
	if with_petals:
		petals.reset(true)
		words=petals.hint()
	g.play_foley(DIP);keep(g)

func rest(g)->void:
	cancel()
	if phase==Phase.AFLOAT:
		resting=true;keep(g)

func close(g)->void:
	cancel()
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
	if petals.active:words=petals.land(g)
	g.play_foley(preload("res://assets/paper_rustle.wav"));keep(g)

func has_page(g)->bool:
	return phase==Phase.CAUGHT and petals.active and petals.mask==petals.FULL and g.notes.has("petal_boat")

func page(g)->void:
	close(g)
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find("petal_boat")
	g.play_foley(preload("res://assets/paper_rustle.wav"))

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
	if down.is_finite():
		if k==KEY_ESCAPE:cancel()
		return
	if k==KEY_ESCAPE:close(g);return
	if resting:resting=false;return
	if k==KEY_TAB and has_page(g):page(g);return
	if k==KEY_F and offers_petals(g):release(g,true);return
	if k==KEY_R:release(g,phase==Phase.AFLOAT and petals.active);return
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

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if down.is_finite():drag=at-down
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if not down.is_finite():return
		drag=at-down
		var point:=stroke() if drag.length()>=12. else boat
		cancel()
		splash(g,point)
		return
	key_aim=false
	if BACK.has_point(at):close(g);return
	if resting:resting=false;return
	if phase!=Phase.AFLOAT:
		if has_page(g) and Art.PAGE.has_point(at):page(g)
		elif offers_petals(g) and Art.PETALS.has_point(at):release(g,true)
		elif HAND.has_point(at) or at.distance_to(boat)<54:release(g)
		return
	if Art.REPEAT.has_point(at):release(g,petals.active);return
	if HAND.has_point(at) or at.distance_to(BASKET)<(68 if inside_sieve() else 53):lift(g);return
	if at.distance_to(boat)<28.:
		down=at;drag=Vector2.ZERO
		return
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
	cooldown=maxf(0,cooldown-dt)
	var remaining:=minf(dt,.5)*(.22 if down.is_finite() else 1.)
	while remaining>.00001:
		var step:=minf(remaining,.025);remaining-=step
		spread(step)
		var flow:=Vector2(25,3.6*sin(boat.x*.016))
		var eddy:=boat-Vector2(448,253)
		flow+=eddy.orthogonal()*.30*exp(-eddy.length_squared()/6800)
		# The shallow sieve breaks the current. Crossing its rim buys
		# time to lift the boat, without snapping it into the basket.
		var over:=inside_sieve()
		var drift:=(speed+flow)*(.47 if over else 1.)
		# Petals gather in small eddies. Let the bow settle as each one
		# lands so the next stroke can turn it against the last wave.
		if petals.touch_time>0.:drift*=lerpf(1.,.23,smoothstep(0.,.55,petals.touch_time))
		boat+=drift*step;boat.y=clampf(boat.y,WATER.position.y+17,WATER.end.y-17)
		boat.x=maxf(40,boat.x)
		speed*=exp((-10.0 if over else -1.62)*step)
		heading=lerp_angle(heading,drift.angle(),1-exp(-step*2.8))
		if petals.active and petals.skim(boat,step):
			speed*=.28
			words=petals.hint()
			g.play_foley(preload("res://assets/little_bell.wav"))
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
	if petals.active:petals.cargo(v,at,lean)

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
	if petals.active:petals.water(v)
	paper(v,g)
	Art.draw(v,g,self)
