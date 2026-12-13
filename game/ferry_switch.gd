extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const NIGHT := Color("#092126")
var grip := -1
var over := -1
var start := Vector2.INF
var dragging := false
var roll := 0.

func cancel()->void:
	grip=-1
	over=-1
	dragging=false

func reset()->void:
	cancel()
	roll=0.

# Use the projected moment without moving passengers or writing the draft.
func load_after(b)->int:
	var draft:Array=b.seats.duplicate()
	if grip>=0 and over>=0 and grip!=over:
		draft[over]=b.seats[grip]
		draft[grip]=b.seats[over]
	return b.moment(draft)

func settle(b,dt:float)->bool:
	var goal:=0.
	if dragging and over>=0:
		goal=(deg_to_rad(load_after(b)*.83)-b.angle())*.72
	if is_equal_approx(roll,goal):return false
	roll=lerpf(roll,goal,1.-exp(-dt*9.))
	if absf(goal-roll)<.0002:roll=goal
	return true

func seat(b,p:Vector2)->int:
	var local:Vector2=b.boat_frame().affine_inverse()*p
	for i in b.BENCHES.size():
		if Rect2(b.BENCHES[i]-Vector2(62,119),Vector2(124,178)).has_point(local):return i
	return -1

func pointer(g,b,e:InputEventMouse,p:Vector2)->bool:
	if e is InputEventMouseMotion:
		if grip>=0:
			dragging=dragging or p.distance_to(start)>9.
			over=seat(b,p)
		return true
	if not e is InputEventMouseButton:return false
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
		if grip>=0:cancel()
		else:b.key(g,KEY_R)
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		grip=seat(b,p)
		over=grip
		start=p
		return grip>=0
	if grip<0:return false
	var from:=grip
	var to:=seat(b,p)
	var tap:bool=not dragging and p.distance_to(start)<=9.
	cancel()
	if tap:b.change(g,from)
	elif to>=0 and to!=from:
		b.selected=from
		b.change(g,to)
	return true

static func water(v,b)->void:
	v.draw_texture_rect(b.BANK,Rect2(0,-12,960,462),false)
	Ink.Light.wash(v,Vector2(475,395),Vector2(470,56),.0,Color("#0d292adb"))

static func marker(v,b,frame:Transform2D,i:int,color:Color)->Vector2:
	var h:float=b.HEIGHTS[b.seats[i]]
	var p:Vector2=frame*(b.BENCHES[i]-Vector2(0,h*(.95 if b.seats[i]=="basket" else .64)+23))
	Ink.wash(v,p,Vector2(89 if b.seats[i]=="basket" else 61,28))
	v.center(p+Vector2(0,6),b.NAMES[b.seats[i]],16,color,true)
	Ink.drop(v,p+Vector2(0,19),Ink.SHADOW,6.)
	Ink.drop(v,p+Vector2(0,19),color,4.5)
	return p

func draw(v,b,frame:Transform2D)->void:
	Art.mist(v,Rect2(0,0,960,100),Color(NIGHT,.91),Color(NIGHT,0))
	Art.mist(v,Rect2(0,366,960,84),Color(NIGHT,0),NIGHT)
	v.draw_rect(Rect2(0,450,960,90),NIGHT)
	Ink.heading(v,"纸坊渡台",Vector2(114,44),Ink.HONEY)
	Ink.action(v,b.EXIT,"Esc","上岸",false,v.CREAM)
	var first:int=grip if grip>=0 else (b.selected if b.selected>=0 else b.cursor)
	var second:int=over if dragging else (b.cursor if b.selected>=0 and grip<0 else -1)
	if second>=0 and second!=first:
		Ink.trail(v,frame*b.BENCHES[first],frame*b.BENCHES[second],true)
		marker(v,b,frame,second,Ink.GREEN)
	marker(v,b,frame,first,Ink.HONEY if grip>=0 or b.selected>=0 else v.CREAM)
	var line:String=b.words if not b.words.is_empty() else b.snag()
	if dragging:
		line="把手指移到另一张板凳上。"
		if over>=0 and over!=grip:
			var weight:=load_after(b)
			line="船头还压着水。" if weight < -3 else ("篷那头要沾水了。" if weight > 3 else "这儿水面平了。")
			line+="　松手，让%s和%s换座。"%[b.NAMES[b.seats[grip]],b.NAMES[b.seats[over]]]
	if line.is_empty():line="大家都坐稳了。"
	v.label_text(Vector2(32,459),line,19,v.CREAM,true)
	v.label_text(Vector2(33,507),"拖动或点两处换座　　← → 选座　E 拾放",15,Color("#cad9cd"))
	if b.snag()=="" and not dragging:
		Ink.action(v,b.HELM,"T","我来掌舵",false,v.CREAM)
		Ink.action(v,b.MOOR,"G","到岸我接缆",false,v.CREAM)
	if dragging:Ink.action(v,b.CAST_OFF,"Esc","放回",false,v.CREAM)
	else:Ink.action(v,b.CAST_OFF,"F","请沈娘开船",false,Ink.HONEY)
