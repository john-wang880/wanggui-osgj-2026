extends RefCounted

# The pillar tops on the south-bank painting, in the same coordinates
# as the game canvas. Each lamp and its reflection share a single source.
const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const STONES:=[Vector2(281,93),Vector2(442,52),Vector2(690,43),Vector2(832,67)]
const WATER:=214.
const PAIR:=Vector2(566,75)
const RICE:=Color("#fff3cf")
const GOLD:=Color("#ffca76")
const BACK:=Rect2(9,9,148,46)
const AGAIN:=Rect2(383,472,194,55)
var active:=false
var age:=0.
var lit:=0
var selected:=-1
var wave:=-1.
var touch:=Vector2.ZERO
var waiting:=0.
var called:=false
var answer:=0.
var finger:=-1

func open(g)->void:
	active=true;age=0.;lit=0;selected=-1;wave=-1.
	finger=-1;waiting=0.;called=false;answer=0.
	g.play_foley(g.skipping.PLIP)

func rest()->void:
	finger=-1

func tick(g,dt:float)->void:
	if g.screen!="wayside_look" or g.wayslip.prints.leaf!=0:
		active=false;return
	var step:=minf(dt,.13)
	age+=step
	if wave>=0.:
		wave+=step
		if wave>.89:wave=-1.
	if lit==15:waiting+=step
	if called:answer+=step
	g.renderer.queue_redraw()

func mirror(p:Vector2)->Vector2:
	return Vector2(p.x,WATER+(WATER-p.y)*1.05)

func shine(g,i:int)->void:
	if i<0 or i>4:return
	touch=mirror(PAIR if i==4 else STONES[i])
	wave=0.
	if i==4:
		if lit==15 and not called:
			called=true;selected=-1
			g.play_foley(g.skipping.ECHO)
		return
	if lit & (1<<i):
		g.play_foley(g.skipping.PLIP)
		return
	lit|=1<<i
	g.play_foley(g.landing.GLASS)
	if selected>=0:selected=next_lamp(1)

func next_lamp(dir:int)->int:
	if lit==15:return 4
	for j in 4:
		var i:=posmod((3 if selected<0 and dir==1 else maxi(selected,0))+dir*(j+1),4)
		if (lit & (1<<i))==0:return i
	return 4

func hit(p:Vector2)->int:
	if lit==15 and p.distance_to(mirror(PAIR))<73.:return 4
	for i in 4:
		if p.distance_to(mirror(STONES[i]))<55.:return i
	return -1

func input(g,e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		match k:
			KEY_ESCAPE:active=false
			KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:
				if not called:selected=next_lamp(-1 if k in [KEY_LEFT,KEY_A] else 1)
			KEY_R:
				if called:open(g)
			KEY_SPACE,KEY_E,KEY_ENTER:
				if called:active=false
				elif selected<0:selected=next_lamp(1)
				else:shine(g,selected)
	elif e is InputEventMouseButton:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:active=false
		if e.button_index!=MOUSE_BUTTON_LEFT:return
		if not e.pressed:
			if finger>=0 and hit(p)==finger:shine(g,finger)
			finger=-1
			return
		if BACK.has_point(p):active=false;return
		if called:
			if AGAIN.has_point(p):open(g)
			return
		finger=-1;selected=-1
		var i:=hit(p)
		if i>=0:shine(g,i);return
		for j in 4:
			if p.distance_to(STONES[j])<53.:
				selected=j;finger=j;return
		if p.y>WATER:
			wave=0.;touch=p;g.play_foley(g.skipping.PLIP)

func light(v,p:Vector2,span:Vector2,color:Color)->void:
	v.draw_texture_rect(Ink.Light.wash_texture(),Rect2(p-span,span*2.),false,color)

func ring(v,p:Vector2,r:float,a:float)->void:
	v.draw_set_transform(p,0.,Vector2(1.,.31))
	v.draw_arc(Vector2.ZERO,r,.1,2.61,28,Color(RICE,.88*a),1.8,true)
	v.draw_arc(Vector2.ZERO,r,3.8,5.86,25,Color(GOLD,.76*a),1.8,true)
	v.draw_set_transform(Vector2.ZERO)

func background(v,plate:Texture2D)->void:
	v.draw_rect(Rect2(0,0,960,540),Color("#071e29"))
	v.draw_texture_rect(plate,Rect2(0,0,960,540),false,Color("#779ab9"))
	var scale:=plate.get_size()/Vector2(960,540)
	# Break the inverted bridge into thin moving bands. Preserve the bank
	# below it and the painted stone arch just above the waterline.
	var depth:=int(WATER)
	var top:=WATER
	for j in 32:
		var h:=mini(7,depth)
		if h<=0:break
		depth-=h
		var dx:=sin(age*1.83+j*2.32)*3.+sin(age*2.1+j)*1.7
		v.draw_set_transform(Vector2(dx,top+h*1.05),0.,Vector2(1.,-1.))
		v.draw_texture_rect_region(plate,Rect2(-6,0,972,h*1.05+.15),Rect2(Vector2(0,depth)*scale,Vector2(960,h)*scale),Color("#7cb4bf",(.72-.009*j)*(1.-smoothstep(25.,31.,j))))
		top+=h*1.05
	v.draw_set_transform(Vector2.ZERO)
	Mist.mist(v,Rect2(0,0,960,202),Color("#0a1a3d8b"),Color("#10365220"))
	Mist.mist(v,Rect2(0,208,960,333),Color("#07314c40"),Color("#021d27fb"))
	light(v,Vector2(569,165),Vector2(204,114),Color("#fcdb9252"))

func post(v,i:int)->void:
	var p:Vector2=STONES[i]
	var q:=mirror(p)
	var done:bool=(lit & (1<<i))!=0
	var a:=.83+sin(age*2.6+i)*.15
	if done:
		light(v,p,Vector2(67,67),Color("#ffad4d",a*.7))
		p+=Vector2(0,-10)
		v.draw_line(p,p+Vector2(0,14),Color("#572820"),2.)
		v.draw_set_transform(p,sin(i+age)*.057,Vector2(.83,1.))
		v.draw_circle(Vector2.ZERO,8.3,Color("#af4e27"),true,-1,true)
		v.draw_circle(Vector2.ZERO,6.9,Color("#ffb347"),true,-1,true)
		v.draw_circle(Vector2.ZERO,5.3,RICE,true,-1,true)
		for side in [-1.,1.]:
			v.draw_line(Vector2(-4,side*7),Vector2(4,side*7),Color("#793c22"),2.,true)
			v.draw_line(Vector2(side*2,-6),Vector2(side*2,6),Color("#d8864240"),.8,true)
		v.draw_set_transform(Vector2.ZERO)
	else:Ink.drop(v,p,Color(GOLD,a),5.)
	light(v,q,Vector2(58,49),Color("#ffbb60" if done else "#74ffff",.76 if done else a*.46))
	var c:=GOLD if done else Color("#c4fff1")
	for j in 7:
		var sw:=sin(j*2.4+age*2.+i)
		var place:=q+Vector2(sw*3,j*3-8)
		var dx:=Vector2(3.+absf(sw)*5.,0)
		v.draw_line(place-dx,place+dx,Color(c,a*(1.-.09*j)),1.64,true)
	if not done:ring(v,q,20+fmod(age*14.+17.*i,25.),.58)
	if i==selected:
		ring(v,q,42.,1.)
		Ink.drop(v,q-Vector2(0,25),RICE,6.)

func people(v,alpha:float)->void:
	var spot:=mirror(PAIR)
	var warm:=smoothstep(.08,1.24,answer)
	light(v,spot,Vector2(118,76),Color("#fcde99",alpha*.65))
	if called:
		light(v,PAIR-Vector2(0,19),Vector2(102,79),Color("#ffc773",warm*.86))
		for side in [-1.,1.]:
			light(v,PAIR+Vector2(side*12,6),Vector2(12,3),Color("#263233",warm*.67))
	for i in 2:
		var actor:Texture2D=v.actor_sheet("father" if i==0 else "acheng")
		var span:=actor.get_size()/4.
		var region:=Rect2(Vector2(0,1 if i==0 else 2)*span,span)
		var size:=Vector2(40,54)*(1.1 if i==0 else .75)
		var at:=PAIR+Vector2(12 if i==0 else -13,10)
		var box:=Rect2(Vector2(-size.x*.5,-size.y),size)
		v.draw_set_transform(mirror(at)+Vector2(sin(age*2+i),0),0.,Vector2(1.,-1.05))
		v.draw_texture_rect_region(actor,box,region,Color("#ffe1ad",alpha*.92))
		v.draw_set_transform(Vector2.ZERO)
		if called:
			v.draw_texture_rect_region(actor,Rect2(at+box.position,box.size),region,Color(RICE,warm))
	if not called:ring(v,spot+Vector2(0,21),46.+sin(age*3.)*6.,alpha)

func draw(v,g)->void:
	background(v,g.skipping.BANK)
	for i in 4:post(v,i)
	if lit==15:people(v,smoothstep(.05,.8,waiting))
	if wave>=0.:ring(v,touch,18.+wave*93.,1.-wave)
	Ink.wash(v,BACK.get_center(),Vector2(127,55))
	v.center(BACK.get_center()+Vector2(0,6),"Esc  回到纸上",17,RICE,true)
	Ink.wash(v,Vector2(465,536),Vector2(421,117))
	var line:="点一点水里的倒影，替我数数桥上的石柱。"
	if lit==15:line="四根都数过了。水里还映着谁？"
	if called:line="爹说我数得慢。我是想让他多陪我站一会儿。"
	v.center(Vector2(480,477),line,20,RICE,true)
	v.center(Vector2(480,510),"R   再数一回" if called else "←  →   找倒影       空格   点水",15,GOLD,true)
