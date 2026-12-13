extends RefCounted

# A memory on the second red seal of the west drawing. The flowers in
# the scoop are the tally. Missing one makes a ripple, never a reset.
const Ink:=preload("res://glance_ink.gd")
const Paint:=preload("res://painting_cache.gd")
static var CANAL:Texture2D:
	get:return Paint.fetch("res://assets/pear_canal.png")
static var SHEET:Texture2D:
	get:return Paint.props.fetch("res://assets/pear_dipper.png")
const NOTE:="pear_fold"
const JAR:="pear_jar"
const RACK:=Rect2(333,633,78,121)
const LIP:=Vector2(384,707)
const FOOT:=Vector2(465,712)
const BACK:=Rect2(10,9,144,47)
const Current:=preload("res://pear_current.gd")
const AGAIN:=Current.REFILL
var current:=Current.new()
const BLOOMS:=[Vector2(196,39),Vector2(852,103),Vector2(618,52)]
const WIND:=[117.,-144.,-132.]
const NEST:=[Vector2(-31,-3),Vector2(26,4),Vector2(-2,-9)]
const WATER:=368.
const RIM:=62.
const REST:=.86
const DROP:=2.66
var active:=false
var paused:=false
var age:=0.
var beat:=0.
var round_:=0
var caught:=0
var wave:=-1.
var splash:=0.
var wet:=false
var x:=480.
var target:=480.
var left:=false
var right:=false
var drag:=false
var tilt:=0.
var offset:=0.

# The painted jar and the seal open the same memory. Never create a
# drawing, grant a seal, or change the player's destination on the slip.
func visit(g)->void:
	g.scene_walk.stop()
	g.scene_walk.hover_id=""
	g.moving=false
	g.screen="pear_bank"
	open(g)

func branch(v,time:float)->void:
	var u:=fmod(time,5.6)
	var t:=smoothstep(.3,3.45,u)
	var p:=Vector2(346,641).lerp(LIP,t)
	p+=Vector2(sin(t*TAU*1.3)*16.,cos(t*TAU*1.8)*3.)*sin(PI*t)
	var f:=smoothstep(.0,.52,u)*(1.-smoothstep(4.8,5.6,u))
	glow(v,p,Vector2(22,17),f*.8)
	flower(v,SHEET,p,17.,t*4.,lerpf(.96,.43,t),f)
	if u>3.42 and u<4.48:
		var wave_:=(u-3.42)/1.06
		v.draw_set_transform(LIP,0,Vector2(1,.3))
		v.draw_arc(Vector2.ZERO,6.+9.*wave_,0,TAU,24,Color("#fff4af",1.-wave_),1.7,true)
		v.draw_set_transform(Vector2.ZERO)

func open(g)->void:
	current.reset()
	active=true;paused=false
	age=0.;beat=0.;round_=0;caught=0;wave=-1.;wet=false
	x=480.;target=x;tilt=0.
	release()
	g.play_foley(g.skipping.PLIP)

func release()->void:
	left=false;right=false;drag=false;target=x

func finished()->bool:return caught>=NEST.size()

func point()->Vector2:
	# The wind moves to another bough after a catch. Waiting under
	# one branch cannot fill the whole scoop.
	var i:=mini(caught,BLOOMS.size()-1)
	var f:=clampf((beat-REST)/DROP,0.,1.)
	# Drag limits the vertical speed. Each blossom swings through the
	# crosswind and flutters across its own path as it falls.
	var fall:=(f-.14*(1.-exp(-f/.14)))/.86011
	var start:Vector2=BLOOMS[i]
	return Vector2(start.x+(WIND[i]+24.*sin(float(round_-caught)*1.8))*smoothstep(0.,1.,f)+37.*sin(f*TAU*1.4)*sin(f*PI),
			lerpf(start.y,WATER,fall)+7.*sin(f*TAU*2.)*sin(f*PI))

func tick(g,dt:float)->void:
	if g.screen!="pear_bank" and (g.screen!="wayside_look" or g.wayslip.prints.leaf!=1):
		active=false;release();return
	if paused:return
	if current.active:
		current.tick(g,dt)
		return
	# Split low-refresh frames so a catch is judged when the bloom
	# actually passes the rim, even if the scoop has moved past it.
	var remaining:=minf(dt,.16)
	while remaining>0.:
		var step:=minf(remaining,1./90.)
		remaining-=step
		age+=step
		if wave>=0.:wave+=step
		var old:=x
		if left!=right:target=x+(-1. if left else 1.)*383.*step
		x=move_toward(x,clampf(target,96.,865.),537.*step)
		tilt=lerpf(tilt,(x-old)/step*.00012,1.-exp(-step*10.))
		if finished():continue
		beat+=step
		if beat<REST+DROP:continue
		splash=point().x
		wet=absf(x-splash)<=RIM
		wave=0.
		if wet:
			splash-=x;caught+=1
			if finished():release()
			g.skipping.bells.chime([.84,1.,1.26][caught-1],-11.)
		g.play_foley(g.skipping.PLIP)
		round_+=1;beat-=REST+DROP
	g.renderer.queue_redraw()

func input(g,e:InputEvent)->void:
	if e is InputEventKey and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if e.pressed:
			if k==KEY_F and current.active and current.home==3:
				keep(g)
				return
			if finished() and k==KEY_F and not current.active:
				current.start(g)
				return
			if current.active and k==KEY_SPACE:
				if current.home<3:current.stroke(g)
				return
			if k==KEY_ESCAPE or (finished() and k in [KEY_E,KEY_ENTER,KEY_SPACE]):
				active=false;release();return
			if k==KEY_R:open(g);return
		if finished():return
		if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			if e.pressed:drag=false
			if k in [KEY_LEFT,KEY_A]:left=e.pressed
			else:right=e.pressed
			target=x
	elif e is InputEventMouse:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e is InputEventMouseMotion:
			if drag:target=p.x+offset
			return
		if not e is InputEventMouseButton:return
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:active=false;release();return
		if e.button_index!=MOUSE_BUTTON_LEFT:return
		if not e.pressed:
			if drag:target=p.x+offset
			drag=false;return
		if BACK.has_point(p):active=false;release();return
		if finished():
			if current.active:
				if current.home<3:current.push(g,p)
				elif Current.KEEP.has_point(p):keep(g)
				elif Current.AGAIN.has_point(p):open(g)
			elif AGAIN.has_point(p):open(g)
			elif Current.LAUNCH.has_point(p) or Rect2(x-80,WATER-33,160,70).has_point(p):current.start(g)
			return
		left=false;right=false;drag=true
		offset=x-p.x if Rect2(x-163,WATER-27,237,96).has_point(p) else 0.
		target=p.x+offset

func keep(g)->void:
	active=false
	release()
	g.wayslip.prints.leaf=-1
	g.screen="walk"
	if not g.notes.has(NOTE):
		g.fact(NOTE)
		g.persist()
	g.play_foley(g.repair_drawer.RUSTLE)
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find(NOTE)

func pressed_scene(v,card:Rect2)->void:
	var size_:Vector2=CANAL.get_size()
	var crop:=Rect2(size_*Vector2(.584,.228),size_*Vector2(.415,.293))
	v.draw_texture_rect_region(CANAL,card,crop,Color("#eee4c9"))
	var p:=card.position+Vector2(20,47)
	var answered:bool=v.g.world.get("pear_hairpin",false)
	for i in (2 if answered else 3):
		flower(v,SHEET,p+Vector2(i*26,-10 if i==1 else 3),38.+4.*i,.45*i,.89)
	if not answered:return
	# One blossom slips away from the pair on the water. Ma kept
	# it tucked into the red thread at the head of her wooden pin.
	v.draw_set_transform(card.position+Vector2(151,24),-.33)
	for j in 2:
		var y:float=j*6.-3.
		var tip:=Vector2(-102.+j*5.,y*.66)
		var h:=Vector2(-5,y)
		v.draw_line(h,tip,Color("#361c14"),4.2,true)
		v.draw_line(h-Vector2(0,1),tip,Color("#efbb68"),1.6,true)
	for j in 5:
		v.draw_line(Vector2(-26+j*2,-6),Vector2(-23+j*2,6),Color("#af3b21" if j%2 else "#ee7650"),2.6,true)
	for j in 2:
		var bead:=Vector2(12+7*j,28-6*j)
		v.draw_line(Vector2.ZERO,bead,Color("#ffdd96"),1.3,true)
		v.draw_circle(bead,4.,Color("#972d14"),true,-1.,true)
		v.draw_circle(bead-Vector2(1,1),2.2,Color("#fa8a51"),true,-1.,true)
	v.draw_set_transform(Vector2.ZERO)
	flower(v,SHEET,card.position+Vector2(151,24),51.,.52,.91)

func flower(v,atlas:Texture2D,p:Vector2,size_:float,a:float,squash:float,alpha:=1.)->void:
	v.draw_set_transform(p,a,Vector2(1.,squash))
	v.draw_texture_rect_region(atlas,Rect2(-size_*.5,-size_*.5,size_,size_),Rect2(752,37,325,292),Color(Color.WHITE,alpha))
	v.draw_set_transform(Vector2.ZERO)

func glow(v,at:Vector2,span:Vector2,alpha:float)->void:
	v.draw_texture_rect(preload("res://room_light.gd").wash_texture(),Rect2(at-span,span*2.),false,Color("#ffe69b",alpha))

func wake(v,mid:Vector2)->void:
	# An unbroken dark contact below the gourd, a broken bright rim on
	# the sunny side and a longer wash behind the hand as it changes course.
	var at:=mid+Vector2(8.,65.)
	var brush:=preload("res://room_light.gd").wash_texture()
	v.draw_texture_rect(brush,Rect2(at-Vector2(117,26),Vector2(218,45)),false,Color("#071f1ae6"))
	v.draw_texture_rect(brush,Rect2(at-Vector2(53,4),Vector2(126,31)),false,Color("#e48c344c"))
	var skew:=-tilt*510.
	v.draw_set_transform(at,0.,Vector2(1.,.18))
	for i in 3:
		var r:=64.+i*17.+5.*sin(age*2.-i)
		var center:=Vector2(skew*(i+1)*.45,0)
		v.draw_arc(center,r,.04,1.31,18,Color("#ffdd9f",.53-.14*i),2.4,true)
		v.draw_arc(center,r,2.,3.68,22,Color("#9adaa9",.43-.13*i),2.6,true)
	v.draw_set_transform(Vector2.ZERO)
	for i in 4:
		var px:=at+Vector2(9.+sin(i*1.3+age)*11.,6.+3.*i)
		v.draw_line(px-Vector2(28.-4.*i,0.),px+Vector2(19.-i*3.,0.),Color("#ffd786",.36-i*.08),1.25,true)

func cover(v)->void:
	var art:=SHEET
	var mid:=Vector2(652,206)
	v.draw_set_transform(mid,-.095)
	v.draw_texture_rect_region(art,Rect2(-258,-76.5,402,204),Rect2(0,0,670,340))
	v.draw_set_transform(Vector2.ZERO)
	flower(v,art,mid-Vector2(34,0),66.,.16,.59)
	flower(v,art,mid+Vector2(49,5),68.,-.1,.60)
	var third:=mid+Vector2(15,-88)
	glow(v,third,Vector2(77,67),.74)
	flower(v,art,third,64.,.47,.88)

func floating(mid:Vector2,i:int)->Vector2:
	var at:Vector2=mid+NEST[i].rotated(tilt)+Vector2(2.*sin(age+i),1.8*cos(age*3+i))
	# A miss splashes in the canal, not inside the moving scoop.
	if wet and i==caught-1 and wave<.54:
		return Vector2(mid.x+splash,mid.y).lerp(at,smoothstep(.0,.54,wave))
	return at

func draw(v,g)->void:
	if current.active:
		current.draw(v,g,self)
		back_label(v,g)
		return
	v.draw_texture_rect(CANAL,Rect2(0,0,960,540),false)
	var art:=SHEET
	var mid:=Vector2(x,WATER+2.*sin(age*2.))
	if not finished():
		var p:=point()
		var u:=clampf((beat-REST)/DROP,0.,1.)
		glow(v,p,Vector2(50,46),.6+.25*sin(beat*6.))
		flower(v,art,p,40.+8.*u,age*2.1,.80+.2*cos(beat*6.))
		if u>.48:
			var f:=smoothstep(.48,1.,u)
			glow(v,Vector2(p.x,WATER+8),Vector2(43,7),f)
			v.draw_arc(Vector2(p.x,WATER-25),34.,1.,2.13,12,Color("#ffeab1",f*.75),1.4,true)
	if wave>=0. and wave<1.3 and not wet:
		var pos:=Vector2(splash,WATER)
		flower(v,art,pos+Vector2(wave*8.,wave*3.),38.,.1,.42,1.-smoothstep(.48,1.3,wave))
		v.draw_set_transform(pos,0.,Vector2(1,.26))
		for side in [0.,PI]:
			v.draw_arc(Vector2.ZERO,18.+wave*54.,side+.08,side+PI-.08,24,Color("#ffefb6",.8*(1.-wave/1.3)),2.2,true)
		v.draw_set_transform(Vector2.ZERO)
	wake(v,mid)
	v.draw_set_transform(mid,tilt)
	v.draw_texture_rect_region(art,Rect2(-172,-51,268,136),Rect2(0,0,670,340))
	v.draw_set_transform(Vector2.ZERO)
	for i in caught:
		var at:=floating(mid,i)
		flower(v,art,at,46.,sin(age*1.6+i)*.14,.59)
	if wet and wave>=0. and wave<.55:
		var spot:=mid+Vector2(splash,0.)
		for d in [-1.,1.]:
			var q:=spot+Vector2(d*wave*35.,-sin(wave*PI/.55)*25.)
			v.draw_circle(q,2.2,Color("#fffbdc",1.-wave/.55),true,-1,true)
	back_label(v,g)
	Ink.wash(v,Vector2(480,531),Vector2(450,117),.87)
	var text:="爹乐了，说我舀了一瓢春天。" if finished() else "爹在上头浇花。我在底下接。"
	v.center(Vector2(480,472),text,20,Color("#fff1ce"),true)
	if finished():
		v.center(Current.LAUNCH.get_center()+Vector2(0,5),"F   送花过桥",17,Current.GOLD,true)
		v.center(AGAIN.get_center()+Vector2(0,5),"R   再接一瓢",16,Current.CREAM,true)
	else:v.center(Vector2(480,508),"拖动水瓢   ·   ←  →   接三朵白花",16,Current.GOLD,true)

func back_label(v,g)->void:
	Ink.wash(v,BACK.get_center(),Vector2(140,62),.9)
	v.center(BACK.get_center()+Vector2(0,6),"Esc  回到街上" if g.screen=="pear_bank" else "Esc  回到纸上",17,Color("#fff7de"),true)
