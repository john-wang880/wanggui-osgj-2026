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
const SHELF:=[Vector2(75,493),Vector2(179,494),Vector2(273,491)]
const NAMES:=["薄青片","扁白片","圆黄石"]
const WIDTH:=[87.,76.,53.]
const BACK:=Rect2(846,15,96,33)
var boat:=preload("res://skip_paper_run.gd").new()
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
	boat.active=false;selected=0;aim=Vector2(515,331);rest();paused=false
	flying=false;ripples.clear();words=""

func rest()->void:
	grip=false;from_shelf=false;show_aim=false

func close(g)->void:
	if boat.active:boat.leave(g,self);return
	if flying:record(g)
	rest();flying=false;ripples.clear();g.screen="walk"

func record(g)->void:
	if skips>int(g.world.get("skip_best",0)):
		g.world["skip_best"]=skips;g.persist()

func distance_fraction(z:float)->float:
	return (z/(z+6.8))/(BRIDGE/(BRIDGE+6.8))

func surface(z:float)->Vector2:
	return HAND+Vector2(bearing-HAND.x,206-HAND.y)*distance_fraction(z)

func bearing_at(at:Vector2)->float:
	return clampf(HAND.x+(at.x-HAND.x)*243/maxf(40,HAND.y-at.y),-70,1090)

func release_speed(y:float)->float:return 4+13*clampf((HAND.y-y)/243,.06,1)
func release_rise(y:float)->float:return -.65+clampf((184-y)/72,0,1)*3.8

func cast(g)->void:
	if flying or (boat.active and boat.arrived):return
	if boat.active:boat.cast(self)
	rest();depth=0;height=.50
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
	if boat.active:return
	record(g)
	if passed:words="越过桥影，石拱里又回了一声。"
	elif skips>0:words="石片在水上弹了%d下，最后一圈慢慢散了。"%skips
	elif selected==2:words="咕咚。黄石沉得快，摸一片边缘薄的试试。"
	else:words="只开了一圈水纹。把薄边放平，再往远处掷。"

func travel(g,dt:float)->void:
	var old:=depth
	depth+=speed*dt
	rise-=9.81*dt;height+=rise*dt
	if old<BRIDGE and depth>=BRIDGE:
		if bearing<405 or bearing>762:
			depth=BRIDGE;touch(g,true);finish(g);words="碰上了桥脚。再偏向拱洞里面一点。";return
		if skips>0:
			passed=true;g.play_foley(ECHO)
			if not boat.active and not g.notes.has("skipping_arch"):g.fact("skipping_arch");g.persist()
	if height>0:return
	height=0
	var slope:float=-rise/speed
	var sink:bool=slope>[.52,.34,.13][selected] or speed<[5.1,6.1,7.][selected]
	touch(g,sink)
	if sink:finish(g);return
	skips+=1;height=.004
	rise=minf(-rise*.64+.65,2.9)*[1.,.88,.64][selected]
	speed*=[.85,.72,.54][selected]

func tick(g,dt:float)->void:
	if paused:return
	var left:=minf(dt,.3)
	while left>.00001:
		var delta:=minf(left,1./120.)
		for r in ripples:r.age+=delta
		while not ripples.is_empty() and ripples[0].age>1.5:ripples.pop_front()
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
		if grip and (not from_shelf or at.y<457):aim_at(at)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed and BACK.has_point(at):close(g);return
	if boat.active and boat.arrived:
		if e.pressed and boat.AGAIN.has_point(at):boat.launch(g,self,true)
		return
	if flying:return
	if e.pressed and not boat.active and (boat.INVITE.has_point(at) or boat.SHELF_BOAT.has_point(at)):boat.launch(g,self);return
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
		return
	if flying:return
	if k==KEY_G and not echo and not boat.active:boat.launch(g,self);return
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
	g.testimony.button(v,BACK,"Esc  收船" if boat.active else "Esc  起身")
	if not boat.active and not flying:
		boat.shelf(v);g.testimony.button(v,boat.INVITE,"G　用水漂送纸船")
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
		ring(v,aim,13,.92)
		var along:=HAND.direction_to(aim)
		for j in 4:
			var p:=HAND+along*(15+j*11)
			v.draw_line(p,p+along*4,Color("#f2eac9b0"),2,true)
	for i in 3:
		var s:Vector2=SHELF[i]
		stone(v,i,s+Vector2(-5,4),WIDTH[i]*.8)
		if not ((grip or flying) and selected==i):stone(v,i,s,WIDTH[i])
		v.center(s+Vector2(0,34),str(i+1)+"  "+NAMES[i],14,Color("#433c30"),selected==i)
		if i==selected:v.draw_line(s+Vector2(-24,39),s+Vector2(24,39),Color("#a65535"),2,true)
	if boat.active:boat.footer(v,g,self);return
	var tip:=words if words!="" else ("松手，把石片贴着水掷出去。" if grip else "从阶上拣一片，拖向水面松手。")
	if flying:tip="石片轻轻点了%d下水。"%skips if skips else ""
	if tip!="":v.label_text(Vector2(365,503),tip,17,Color("#42392e"),true)
	v.label_text(Vector2(366,526),"方向键瞄准　 空格掷出",14,Color("#554a37"))
	var best:=int(g.world.get("skip_best",0))
	if best>0:v.label_text(Vector2(780,525),"最多连弹 %d 下"%best,15,Color("#684f35"))
