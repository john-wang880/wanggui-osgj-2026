extends RefCounted

# A child's eye view of the washing lines. The opening moves with the two
# corks. A missed stroke only loosens this length of rope.
const Ink:=preload("res://glance_ink.gd")
const BACK:=Rect2(796,10,152,52)
const AGAIN:=Rect2(372,453,216,64)
const GATES:=[Vector2(292,178),Vector2(514,352),Vector2(732,214)]
const SWAY:=[14.,29.,41.]
const HALF:=[51.,45.,41.]
const DEPART:=Vector2(119,304)
const GOLD:=Color("#ffdf9c")
const MILK:=Color("#fff2cc")
var active:=false
var age:=0.
var at:=DEPART
var lane:=DEPART.y
var tilt:=0.
var net:=0
var misses:=0
var from:=DEPART
var stroke:=0.
var dash:=false
var bump:=0.
var glide:=0.
var splash:=Vector2.ZERO
var finish:=0.
var north:=false
var south:=false
var paused:=false

func open(g)->void:
	rest()
	active=true;paused=false;age=0.
	at=DEPART;lane=at.y;tilt=0.
	net=0;misses=0;dash=false;stroke=0.;bump=0.;glide=0.;finish=0.
	g.play_foley(g.fish_pen.SPLASH)

func rest()->void:
	north=false;south=false
	if active and not done():paused=true

func done()->bool:return net>=GATES.size()

func gap(i:int)->Vector2:
	return GATES[i]+Vector2(0,sin(age*(.72+i*.28)+i*2.4)*SWAY[i])

func width(i:int)->float:
	return HALF[i]+(mini(misses,4)*10. if net==i else 0.)

func swim(y:float)->void:
	if dash or glide>0. or bump>.28 or done():return
	lane=clampf(y,95.,439.)
	from=at;stroke=0.;dash=true

func input(g,e:InputEvent)->void:
	if e is InputEventKey and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k==KEY_ESCAPE and e.pressed:
			active=false;rest()
		elif paused:
			if e.pressed:paused=false
		elif k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
			if k in [KEY_UP,KEY_W]:north=e.pressed
			else:south=e.pressed
			if e.pressed and not dash:lane=clampf(lane+(-24. if north else 24.),95.,439.)
		elif e.pressed and k in [KEY_SPACE,KEY_ENTER,KEY_E,KEY_RIGHT]:
			if done():active=false
			else:swim(lane)
		elif e.pressed and k==KEY_R and done():open(g)
	elif e is InputEventMouseButton and e.pressed:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e.button_index==MOUSE_BUTTON_RIGHT or BACK.has_point(p):active=false
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if paused:paused=false
			elif done():
				if AGAIN.has_point(p):open(g)
				else:active=false
			else:swim(p.y)

func advance(g,dt:float)->void:
	age+=dt
	if done():
		finish+=dt
		at=at.lerp(Vector2(863,265),dt*3.)
		tilt=lerpf(tilt,0.,dt*5.)
		return
	bump=maxf(0.,bump-dt)
	var gate:=gap(net)
	if glide>0.:
		# Cross the open space before the next turn starts. Keep the tail
		# clear of this net even if another tap follows immediately.
		glide=maxf(0.,glide-dt)
		at.x=move_toward(at.x,gate.x-141.,dt*287.)
		tilt=lerpf(tilt,0.,dt*10.)
		return
	if not dash:
		lane=clampf(lane+float(int(south)-int(north))*dt*192.,95.,439.)
		tilt=lerpf(tilt,clampf((lane-at.y)*.016,-.82,.82),dt*10.)
		at.y=move_toward(at.y,lane,dt*295.)
		at.x=move_toward(at.x,gate.x-141.,dt*132.)
		return
	stroke=minf(stroke+dt/.42,1.)
	var tip:=Vector2(gate.x-26.,lane)
	at=from.lerp(tip,stroke)
	tilt=lerpf(tilt,from.direction_to(tip).angle(),dt*12.)
	if stroke<1.:return
	dash=false
	splash=at
	if absf(lane-gate.y)>width(net)-10.:
		misses+=1;bump=.72
		g.play_foley(g.fish_pen.SPLASH)
		return
	net+=1;misses=0;glide=.34
	if done() and not g.wayslip.carp.remembers(g):
		var state:Dictionary=g.wayslip.state(g).duplicate()
		state["loose_net"]=true
		g.world["wayside_slips"]=state
		g.persist()
	g.play_foley(g.landing.GLASS if done() else g.landing.SPLASH)

func tick(g,dt:float)->void:
	if g.screen!="wayside_look" or g.wayslip.prints.leaf!=0:
		active=false
		return
	if paused or finish>=2.4:return
	# Walk the full stroke even if a browser frame takes longer than the dash.
	var left:=minf(dt,.32)
	while left>0.:
		var step:=minf(left,1./60.)
		advance(g,step)
		left-=step
	g.renderer.queue_redraw()

func shine(v,p:Vector2,span:Vector2,color:Color)->void:
	v.draw_texture_rect(Ink.Light.wash_texture(),Rect2(p-span,span*2.),false,color)

func rope(v,start:Vector2,stop:Vector2,c:Color)->void:
	var n:=maxi(2,ceili(start.distance_to(stop)/13.))
	var across:=Vector2(20,0)
	var edge:=PackedVector2Array()
	var hem:=PackedVector2Array()
	# Two continuous zigzags meet along the middle of the panel.
	# Share the same cross-section with the edges as the cork drifts.
	var left:=PackedVector2Array()
	var right:=PackedVector2Array()
	for j in range(n+1):
		var t:=float(j)/n
		var mid:=start.lerp(stop,t)+Vector2(17.*sin(t*PI),0)
		var crossbar:=across*(1.-.23*sin(PI*t))
		var p:=mid+crossbar
		var q:=mid-crossbar
		left.append(p if j%2 else mid)
		right.append(q if j%2 else mid)
		if j%4==0 and j<n:v.draw_circle(mid,1.8,c)
		edge.append(p);hem.append(q)
	v.draw_polyline(left,c,1.12,true)
	v.draw_polyline(right,c,1.12,true)
	v.draw_polyline(edge,Color("#072827ac"),4.,true)
	v.draw_polyline(edge,c,2.1,true)
	v.draw_polyline(hem,c,1.5,true)
	v.draw_line(hem[0],edge[0],c,2.,true)

func draw_gate(v,i:int)->void:
	var p:=gap(i)
	var lit:=i==net
	var tint:=Color("#efce8de6") if lit else Color("#d2dcc567" if i>net else "#aacdb343")
	var span:=width(i)
	if lit:
		shine(v,p,Vector2(91,span*1.5),Color("#88ffdb63"))
		for j in 3:
			var u:=fmod(age*.7+j*.33,1.)
			var tip:=p+Vector2(-47+80*u,sin(u*TAU+j*2.)*7.)
			v.draw_line(tip-Vector2(9,0),tip,Color(MILK,sin(u*PI)*.86),1.7,true)
	for side in [-1.,1.]:
		var cork:=p+Vector2(0,span*side)
		rope(v,cork,Vector2(p.x-18.,-8. if side<0 else 548.),tint)
		if lit:shine(v,cork,Vector2(42,42),Color("#ffbd5068"))
		v.draw_set_transform(cork,.09)
		v.draw_line(Vector2(-16,2),Vector2(16,2),Color("#092728c0"),12.,true)
		v.draw_line(Vector2(-15,0),Vector2(15,0),Color("#bd5d29") if lit else tint,9.,true)
		v.draw_line(Vector2(-14,-2),Vector2(14,-2),GOLD if lit else tint,3.,true)
		for x in [-9.,9.]:v.draw_line(Vector2(x,-5),Vector2(x,4),Color("#593627bd"),2.,true)
		v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	var pen=g.fish_pen
	v.draw_texture_rect(pen.WATER,Rect2(-100,-42,1130,636),false,Color("#64889d"))
	v.draw_rect(Rect2(0,0,960,540),Color("#02202e78"))
	for i in 19:
		var speck:=Vector2(fmod(93.*i+age*12.,960.),82+fmod(89.*i,385.)+sin(age+i)*6.)
		Ink.drop(v,speck,Color(1.,.9,.68,.24+.19*sin(age+i*3)),2.8)
	for i in GATES.size():draw_gate(v,i)
	if bump>0.:g.fishing.rings(v,splash,(1.-bump)*49.,bump)
	if not done() and not dash and glide<=0.:
		var aligned:=absf(gap(net).y-lane)<width(net)-10.
		for j in 5:
			var q:=Vector2(lerpf(at.x+27.,gap(net).x-21.,j*.19),lane)
			Ink.drop(v,q,Color(MILK,.84 if aligned else .34),3.)
	if done():
		shine(v,Vector2(860,314),Vector2(234,176),Color("#f6daa058",smoothstep(0.,1.9,finish)*.3))
		var dad:=Vector2(1095,382).lerp(Vector2(824,314),smoothstep(.1,1.7,finish))
		shine(v,dad,Vector2(177,65),Color("#89ead152"))
		pen.fish_art(v,{"at":dad,"angle":PI-.09,"speed":53.,"fish":{"size":123.,"kind":2,"id":1}},age)
	shine(v,at,Vector2(82,50),Color("#ffca6f95"))
	pen.fish_art(v,{"at":at,"angle":tilt,"speed":295. if dash else 46.,"fish":{"size":69.,"kind":0,"id":3}},age)
	Ink.wash(v,Vector2(102,23),Vector2(196,62))
	v.label_text(Vector2(40,47),"漏 网 的 鱼",24,MILK,true)
	Ink.wash(v,Vector2(890,26),Vector2(135,52))
	v.center(BACK.get_center()+Vector2(0,6),"Esc  回到纸上",17,MILK,true)
	Ink.wash(v,Vector2(480,533),Vector2(479,104))
	if done():
		v.center(Vector2(480,488),"后来才知道，是爹悄悄松了手里的绳。",21,GOLD,true)
		v.center(Vector2(480,520),"R  再游一回",16,MILK,true)
	else:
		var line:="点亮着的两只浮子之间，钻过去。" if misses==0 else "浮子分开了一点，再试一回。"
		v.center(Vector2(480,491),line,20,GOLD,true)
		v.center(Vector2(480,521),"↑ ↓  游动      空格  摆尾",16,MILK,true)
	if paused:
		Ink.wash(v,Vector2(480,268),Vector2(240,73))
		v.center(Vector2(480,276),"点一下水面，接着游",20,MILK,true)
