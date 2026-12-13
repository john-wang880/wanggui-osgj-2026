extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Chart:=preload("res://town_chart_art.gd")
const NOTE:="cup_mended"
const PLACE:=Vector2(327,271)
const SCALE:=3.42
const BACK:=Rect2(792,477,145,44)
const DONE:=Rect2(681,469,250,52)
const COAL:=Color("#162422")
const MILK:=Color("#fff2d1")
const GOLD:=Color("#ffdc8d")
const COPPER:=Color("#9c4e28")
# Slots follow alternating slopes of the actual break. The hooks come
# in a different order on the cloth than their positions on the bowl.
const SITES:=[2,4,6]
const LENGTH:=[20.,8.,13.]
const SIZES:=[2,0,1]
var tool:=0
var slot:=0
var dragging:=false
var tip:=Vector2.ZERO
var hint:=""

func mask(g)->int:
	var bits=g.world.get("cup_rivets",0)
	return clampi(bits,0,7) if bits is int else 0

func filled(g,index:int)->bool:
	return (mask(g)&(1<<index))!=0

func used(g,index:int)->bool:
	return filled(g,SIZES[index])

func available(g)->bool:
	return g.room=="tea" and g.notes.has("cup_together") and not g.notes.has(NOTE)

func start(g)->void:
	if not available(g):return
	dragging=false;hint="";tip=Vector2.ZERO
	g.screen="cup_mend";g.moving=false;tool=0;slot=0
	advance(g)

func advance(g)->void:
	if mask(g)==7:return
	while used(g,tool):tool=(tool+1)%3
	while filled(g,slot):slot=(slot+1)%3

func socket(i:int,cup)->Vector2:
	if i==1:return cup.edge[4]
	var n:int=SITES[i]
	return cup.edge[n].lerp(cup.edge[n+1],.5)

func angle(i:int,cup)->float:
	if i==1:return PI/2.
	var n:int=SITES[i]
	return cup.edge[n].direction_to(cup.edge[n+1]).angle()+PI/2.

func pin(g,i:int)->Vector2:
	return PLACE+socket(i,g.journal_leaf.cup)*SCALE

func rack(i:int)->Vector2:
	return Vector2(713,170+86*i)

func nearest(g,p:Vector2)->int:
	var best:=43.
	var index:=-1
	for i in 3:
		var distance:=pin(g,i).distance_to(p)
		if distance<best:
			index=i;best=distance
	return index

func set_pin(g)->void:
	if filled(g,slot) or used(g,tool):return
	var size:int=SIZES[tool]
	if size!=slot:
		hint="钉脚伸过了孔眼，换小一号的。" if LENGTH[size]>LENGTH[slot] else "钉脚够不到两头，得换长的。"
		g.play_foley(preload("res://assets/tea_wood_tap.wav"))
		return
	g.world["cup_rivets"]=mask(g)|(1<<slot)
	hint="贴住了。再看下一处。"
	if mask(g)==7:
		g.fact(NOTE)
		g.play_foley(preload("res://assets/tea_lid_answer.wav"))
	else:
		g.play_foley(g.landing.METAL)
		advance(g)
	g.persist()

func back(g)->void:
	dragging=false
	if g.notes.has(NOTE):
		g.say("茶伯","我就说今天这茶盘不该晃。合着是盏里的燕子，等不及要出来了。","垫脚的东西？我衣袋里还有枚铜钱。你听，这下稳了。")
		g.play_foley(preload("res://assets/tea_wood_tap.wav"))
	else:g.choices("teaman")

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:back(g);return
	if g.notes.has(NOTE):
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:back(g)
		return
	if dragging:return
	hint=""
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		var step:=1 if k in [KEY_DOWN,KEY_S] else -1
		for i in 3:
			tool=posmod(tool+step,3)
			if not used(g,tool):break
	elif k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		var step:=1 if k in [KEY_D,KEY_RIGHT] else -1
		for i in 3:
			slot=posmod(slot+step,3)
			if not filled(g,slot):break
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:set_pin(g)

func input_changed(g,e:InputEventMouse,p:Vector2)->bool:
	if e is InputEventMouseMotion and not dragging:
		var box:=DONE if g.notes.has(NOTE) else BACK
		var change:=box.has_point(tip)!=box.has_point(p)
		tip=p
		return change
	pointer(g,e,p)
	return true

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	tip=p
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:back(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	var closest:=nearest(g,p)
	if not e.pressed:
		if dragging and closest>=0:
			slot=closest
			set_pin(g)
		dragging=false
		return
	if g.notes.has(NOTE):
		if DONE.has_point(p):back(g)
		return
	if BACK.has_point(p):back(g);return
	if closest>=0:
		if not filled(g,closest):
			slot=closest;set_pin(g)
		return
	for i in 3:
		if not used(g,i) and Rect2(rack(i)-Vector2(93,32),Vector2(186,64)).has_point(p):
			tool=i;dragging=true;hint=""
			break

func copper(v,at:Vector2,span:float,theta:float,weight:float)->void:
	var along:=Vector2.from_angle(theta)
	var normal:=along.orthogonal().normalized()*weight
	var a:=at-along*span*.5
	var b:=at+along*span*.5
	for band in [[-1.5,8.5,Color("#382112a2")],[0.,7.,Color("#692e19")],[.7,5.,Color("#cc7136")],[1.7,2.,Color("#ffe59a")]]:
		v.draw_line(a+normal*band[0],b+normal*band[0],band[2],weight*band[1],true)
	for foot in [a,b]:
		v.draw_circle(foot,5.6*weight,Color("#542318"),true,-1,true)
		v.draw_circle(foot,4.3*weight,Color("#e9a64b"),true,-1,true)
		v.draw_circle(foot-normal*1.3,2.8*weight,COPPER,true,-1,true)
		v.draw_circle(foot+normal*1.4,1.65*weight,MILK,true,-1,true)

func show_pins(v,g,center:Vector2,zoom:float)->void:
	var cup=g.journal_leaf.cup
	for i in 3:
		var at:=center+socket(i,cup)*zoom
		var rotation:=angle(i,cup)
		if filled(g,i):
			copper(v,at,LENGTH[i]*zoom,rotation,zoom/SCALE)
		elif g.screen=="cup_mend":
			for sign_ in [-1.,1.]:
				var hole:Vector2=at+Vector2.from_angle(rotation)*LENGTH[i]*zoom*.5*sign_
				v.draw_circle(hole,5.5,MILK,true,-1,true)
				v.draw_circle(hole,4.1,Color("#653420"),true,-1,true)
				v.draw_circle(hole,2.85,COAL,true,-1,true)
				if i==(nearest(g,tip) if dragging else slot):
					v.draw_arc(hole,8.5,0.,TAU,28,COPPER,1.7,true)

func draw(v,g)->void:
	var cup=g.journal_leaf.cup
	var complete:bool=g.notes.has(NOTE)
	var desk:Texture2D=g.stub.DESK
	v.draw_texture_rect(desk,Rect2(0,0,960,540),false,Color("#ffebcc"))
	Chart.mist(v,Rect2(0,0,960,123),Color(COAL,.89),Color(COAL,0.))
	Chart.mist(v,Rect2(0,392,960,148),Color(COAL,0.),COAL)
	var name_:="三枚铜钉" if complete else "锔青盏"
	Ink.heading(v,name_,Vector2(480,49),MILK)
	cup.both(v,PLACE,SCALE)
	show_pins(v,g,PLACE,SCALE)
	var tray:=Rect2(597,101,232,302)
	v.draw_texture_rect(g.piling.PAPER,Rect2(tray.position+Vector2(4,8),tray.size),false,Color("#382111aa"))
	v.draw_texture_rect(g.piling.PAPER,tray,false,Color("#21443f"))
	v.draw_rect(tray.grow(-14),Color("#dec78d9b"),false,1.,true)
	if complete:
		for i in 3:
			var at:=tray.position+Vector2(164-52*i,54)
			var line:String=["铜钉横过旧裂口，","燕子照样飞，","盏底那颗星也在。"][i]
			for j in line.length():v.label_text(at+Vector2(0,25*j),line[j],18,GOLD if i==0 else MILK,true)
		Ink.action(v,DONE,"E","把盏递给茶伯",DONE.has_point(tip),GOLD)
		v.label_text(Vector2(39,491),"手指松开，青瓷稳稳当当地合在了一起。",19,MILK,true)
		return
	for i in 3:
		var p:=rack(i)
		v.draw_line(p-Vector2(60,0),p+Vector2(60,0),Color("#143830"),2.,true)
		if not used(g,i) and not (dragging and tool==i):
			if tool==i:
				Ink.drop(v,p-Vector2(74,0),GOLD,5.)
				Ink.drop(v,p+Vector2(74,0),GOLD,5.)
			copper(v,p,LENGTH[SIZES[i]]*SCALE,0.,1.07)
		if i!=2:v.draw_line(p+Vector2(-77,43),p+Vector2(77,43),Color("#c8cfaf55"),1.,true)
	if dragging:
		var near_:=nearest(g,tip)
		var pos_:=pin(g,near_) if near_>=0 else tip
		var angle_:=angle(near_,cup) if near_>=0 else -.32
		copper(v,pos_,LENGTH[SIZES[tool]]*SCALE,angle_,1.1)
	var line_:="把铜钉拖到断口上，两脚都要落进孔眼。" if hint=="" else hint
	v.label_text(Vector2(39,475),line_,19,MILK,true)
	v.label_text(Vector2(40,511),"↑ ↓ 选铜钉　　← → 挑孔眼　　E 试一试",16,GOLD,true)
	Ink.action(v,BACK,"Esc","先搁下",BACK.has_point(tip),MILK)
