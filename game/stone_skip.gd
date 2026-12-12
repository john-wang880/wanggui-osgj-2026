extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/skip_bridge.webp")
const STONES:=[preload("res://assets/skip_stone_0.webp"),preload("res://assets/skip_stone_1.webp"),preload("res://assets/skip_stone_2.webp")]
const PLIP:=preload("res://assets/skip_plip.wav")
const ECHO:=preload("res://assets/skip_echo.wav")
const ID:="skipping_bank"
# Keep the stones on the paving clear of both the notice and the raised paddle.
const FOOT:=Vector2(428,462)
const PROP:=Rect2(407,447,38,17)
const HAND:=Vector2(265,449)
const BRIDGE:=18.0
const GRAVITY:=9.81
const LAUNCH_HEIGHT:=.5
const Sight:=preload("res://skip_sight.gd")
const SHELF:=[Vector2(75,493),Vector2(179,494),Vector2(273,491)]
const NAMES:=["薄青片","扁白片","圆黄石"]
const WIDTH:=[87.,76.,53.]
const BACK:=Rect2(846,15,96,33)
var boat:=preload("res://skip_paper_run.gd").new()
var bells:=preload("res://skip_chimes.gd").new()
var selected:=0
var aim:=Vector2(515,331)
var grip:=false
var from_shelf:=false
var show_aim:=false
var paused:=false
var flying:=false
var depth:=0.0
var height:=0.0
var speed:=0.0
var rise:=0.0
var bearing:=0.0
var passed:=false
var skips:=0
var ripples:Array[Dictionary]=[]
var words:=""

func open(g)->void:
	g.scene_walk.stop();g.screen="stone_skip";g.moving=false
	bells.active=false;boat.active=false;selected=0;aim=Vector2(515,331);rest();paused=false
	flying=false;ripples.clear();words=""

func rest()->void:
	boat.drop()
	grip=false;from_shelf=false;show_aim=false

func close(g)->void:
	if boat.active:boat.leave(g,self);return
	if bells.active:bells.sound.stop();open(g);return
	if flying:record(g)
	rest();flying=false;ripples.clear();g.screen="walk"

func record(g)->void:
	if skips>int(g.world.get("skip_best",0)):
		g.world["skip_best"]=skips;g.persist()

func distance_fraction(z:float)->float:
	return (z/(z+6.8))/(BRIDGE/(BRIDGE+6.8))

func project(z:float, heading:float)->Vector2:
	return HAND+Vector2(heading-HAND.x,206-HAND.y)*distance_fraction(z)

func surface(z:float)->Vector2:
	return project(z,bearing)

func under_arch(x:float)->bool:
	return x>=405. and x<=762.

func first_depth(y:float)->float:
	var up:=release_rise(y)
	return release_speed(y)*(up+sqrt(up*up+2.*GRAVITY*LAUNCH_HEIGHT))/GRAVITY

func first_splash()->Vector2:
	return project(first_depth(aim.y),bearing_at(aim))

func sinks(down:float,forward:float)->bool:
	return down/forward>[.52,.34,.13][selected] or forward<[5.1,6.1,7.][selected]

func plunges()->bool:
	var up:=release_rise(aim.y)
	return sinks(sqrt(up*up+2.*GRAVITY*LAUNCH_HEIGHT),release_speed(aim.y))

func bearing_at(at:Vector2)->float:
	return clampf(HAND.x+(at.x-HAND.x)*243/maxf(40,HAND.y-at.y),-70,1090)

func release_speed(y:float)->float:return 4+13*clampf((HAND.y-y)/243,.06,1)
func release_rise(y:float)->float:return -.65+clampf((184-y)/72,0,1)*3.8

func cast(g)->void:
	if flying or (boat.active and boat.arrived):return
	if bells.active:
		bells.tried=true;bells.rung=0;bells.wave=0.
	if boat.active:boat.cast(self)
	rest();depth=0;height=LAUNCH_HEIGHT
	speed=release_speed(aim.y)
	rise=release_rise(aim.y)
	bearing=bearing_at(aim) if not boat.active else HAND.x+(aim.x-HAND.x)*243./(HAND.y-aim.y)
	passed=false;skips=0;flying=true;words=""
	if boat.active:g.persist()
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func touch(g,sink:bool)->void:
	ripples.append({"p":surface(depth),"age":0.,"size":(1.4 if sink else 1.)/(1+depth*.065)})
	g.play_foley(preload("res://assets/water_dip.wav") if sink else PLIP)

func finish(g)->void:
	flying=false
	if boat.active or bells.active:return
	record(g)
	if passed:words="越过桥影，石拱里又回了一声。"
	elif skips>0:words="还差一点。往远处拖，让它多跳几下。"
	elif selected==2:words="咕咚。黄石沉得快，摸一片边缘薄的试试。"
	else:words="只开了一圈水纹。把薄边放平，再往远处掷。"

func travel(g,dt:float)->void:
	var old:=depth
	# Split the step at the actual contact. Aim, wake and bounce share one trajectory.
	var hit:=height+(rise-.5*GRAVITY*dt)*dt<=0.
	var step:=dt
	if hit:step=clampf((rise+sqrt(rise*rise+2.*GRAVITY*height))/GRAVITY,0.,dt)
	depth+=speed*step
	height+=(rise-.5*GRAVITY*step)*step
	rise-=GRAVITY*step
	if old<BRIDGE and depth>=BRIDGE:
		if not under_arch(bearing):
			depth=BRIDGE;touch(g,true);finish(g);words="碰上了桥脚。再偏向拱洞里面一点。";return
		if skips>0:
			passed=true;g.play_foley(ECHO)
			if not boat.active and not g.notes.has("skipping_arch"):g.fact("skipping_arch");g.persist()
	if not hit:return
	height=0
	var sink:=sinks(-rise,speed)
	touch(g,sink)
	if bells.active:bells.strike(g,surface(depth))
	if sink:finish(g);return
	skips+=1;height=.004
	rise=minf(-rise*.64+.65,2.9)*[1.,.88,.64][selected]
	speed*=[.85,.72,.54][selected]
	if dt>step:travel(g,dt-step)

# Refresh the slow flag and the moored boat less often than active water.
func advance(g,dt:float)->void:
	if paused:return
	if not flying and ripples.is_empty():
		if not boat.active:return
		if boat.speed.length_squared()<.01:
			var frame:=floori(boat.age*12.)
			boat.age+=minf(dt,.3)
			if floori(boat.age*12.)!=frame:g.renderer.queue_redraw()
			return
	tick(g,dt)
	g.renderer.queue_redraw()

func tick(g,dt:float)->void:
	if paused:return
	var left:=minf(dt,.3)
	while left>.00001:
		var delta:=minf(left,1./120.)
		for r in ripples:r.age+=delta
		while not ripples.is_empty() and ripples[0].age>1.5:ripples.pop_front()
		if bells.active:bells.wave=maxf(0.,bells.wave-delta)
		if flying:travel(g,delta)
		if boat.active:boat.advance(g,self,delta)
		left-=delta

func choose(i:int)->void:
	selected=i;words="";show_aim=false

func aim_at(at:Vector2)->void:
	if boat.active:boat.target(at);return
	aim=at.clamp(Vector2(12,101),Vector2(948,429));show_aim=true

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if paused:return
	if e is InputEventMouseMotion:
		if boat.steering:boat.steer(at)
		elif grip and (not from_shelf or at.y<457):aim_at(at)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed and BACK.has_point(at):close(g);return
	if boat.active and boat.arrived:
		if e.pressed and boat.AGAIN.has_point(at):boat.launch(g,self,true)
		elif e.pressed and boat.Wake.PAGE.has_point(at):boat.read(g,self)
		return
	if flying:return
	if boat.active:
		if e.pressed and boat.take(at):return
		if boat.steering:
			if not e.pressed:
				if boat.steer(at):cast(g)
				else:rest()
			return
	if e.pressed and bells.won() and bells.PAGE.has_point(at):bells.read(g,self);return
	if e.pressed and bells.available(g,self) and bells.BUTTON.has_point(at):
		bells.start(g,self);return
	if bells.cleared():return
	if e.pressed and not boat.active and not bells.active and (boat.INVITE.has_point(at) or boat.SHELF_BOAT.has_point(at)):boat.launch(g,self);return
	if e.pressed:
		for i in 3:
			if Rect2(SHELF[i]-Vector2(45,35),Vector2(90,75)).has_point(at):
				choose(i);grip=true;from_shelf=true;return
		if at.y<456:grip=true;from_shelf=false;aim_at(at)
	elif grip:
		if at.y<456:aim_at(at);cast(g)
		else:rest()

func key(g,k:Key,echo:bool)->void:
	if k==KEY_ESCAPE and not echo:close(g);return
	if paused:return
	if boat.active and boat.arrived:
		if k==KEY_R and not echo:boat.launch(g,self,true)
		elif k==KEY_TAB and not echo:boat.read(g,self)
		return
	if flying:return
	if boat.steering:return
	if not echo and bells.won() and k==KEY_TAB:bells.read(g,self);return
	if not echo and bells.available(g,self) and (k==KEY_B or (bells.cleared() and k in [KEY_E,KEY_ENTER,KEY_SPACE])):
		bells.start(g,self);return
	if bells.cleared():return
	if k==KEY_G and not echo and not boat.active and not bells.active:boat.launch(g,self);return
	var current:Vector2=boat.cursor if boat.active else aim
	match k:
		KEY_A,KEY_LEFT:aim_at(current+Vector2.LEFT*15)
		KEY_D,KEY_RIGHT:aim_at(current+Vector2.RIGHT*15)
		KEY_W,KEY_UP:aim_at(current+Vector2.UP*12)
		KEY_S,KEY_DOWN:aim_at(current+Vector2.DOWN*12)
		KEY_1,KEY_2,KEY_3:
			if not echo:choose(k-KEY_1);show_aim=true
		KEY_ENTER,KEY_SPACE,KEY_E:
			if not echo:cast(g)

func stone(v,i:int,at:Vector2,width:float,shadow:=true)->void:
	var sprite:Texture2D=STONES[i];var size_:=sprite.get_size()*width/sprite.get_width()
	var rect:=Rect2(at-size_*.5,size_)
	if shadow:v.draw_texture_rect(sprite,Rect2(rect.position+Vector2(1.4,2),size_),false,Color(.23,.24,.19,.44))
	v.draw_texture_rect(sprite,rect,false)

func prop(v)->void:
	stone(v,0,PROP.position+Vector2(11,9),22);stone(v,1,PROP.position+Vector2(24,6),16);stone(v,2,PROP.position+Vector2(30,12),12)

func ring(v,at:Vector2,rx:float,opacity:float)->void:
	var points:=PackedVector2Array()
	for j in 37:
		var a:=j*TAU/36
		points.append(at+Vector2(rx*cos(a),maxf(.7,rx*.24)*sin(a)))
	v.draw_polyline(points,Color(.13,.38,.37,opacity*.82),3.3,true)
	v.draw_polyline(points,Color(.98,1.,.91,opacity),1.7,true)

func draw(v,g)->void:
	v.draw_texture_rect(BANK,Rect2(0,0,960,540),false)
	Sight.bank(v,g,self)
	if boat.active:boat.field(v,self)
	for r in ripples:
		var t:float=r.age;var scale_:float=r.size
		ring(v,r.p,(6+t*48)*scale_,maxf(0,1-t/1.5))
		if t>.16:ring(v,r.p,(2+(t-.16)*39)*scale_,maxf(0,.69-t*.45))
		if t<.41:
			for j in 4:
				var jump:Vector2=Vector2((j-1.5)*63*t,-(86+17*(j%2))*t+213*t*t)*scale_
				v.draw_circle(r.p+jump,maxf(1.15,(3.6-2*t)*scale_),Color("#f8f8dcdc"),true,-1,true)
	if flying:
		var water:=surface(depth);var scale_:=1./(1+depth*.105)
		var up:=height*100*scale_
		v.draw_set_transform(water,0,Vector2(1,.26))
		v.draw_circle(Vector2.ZERO,maxf(2,10*scale_),Color("#25433960"),true,-1,true)
		v.draw_set_transform(Vector2.ZERO)
		var where:=water-Vector2(0,up)
		var old:=surface(maxf(0,depth-speed*.026))-Vector2(0,(height-rise*.026)*100*scale_)
		v.draw_line(old,where,Color("#fff5cb9e"),maxf(1.1,3*scale_),true)
		stone(v,selected,where,maxf(7,32*scale_),false)
	elif show_aim and not boat.active:
		Sight.guide(v,self)
	Sight.ledge(v,g,self)
