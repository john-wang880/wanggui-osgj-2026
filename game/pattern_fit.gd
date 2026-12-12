extends RefCounted
# The centre slides, corners turn. The copper edge and dent use the very
# same tolerances for the glint, the finger press and the keyboard.
const Ink:=preload("res://glance_ink.gd")
const Chart:=preload("res://town_chart_art.gd")
const Light:=preload("res://room_light.gd")
const SHEET:=Rect2(-112,-97,224,194)
const CORNERS:=[Vector2(-96,-82),Vector2(96,-82),Vector2(96,82),Vector2(-96,82)]
const SPIN:=3
const SLIDE:=2
const DARK:=Color("#0b2323")
var down:=Vector2.ZERO
var initial:=0.
var corner:=-1
var moved:=false

static func near_edge(d)->bool:
	return d.at.distance_to(d.PATCH)<=13.

static func near_mark(d)->bool:
	return absf(wrapf(d.angle,-PI,PI))<=.105

static func ready(d)->bool:
	return near_edge(d) and near_mark(d)

func start(d,p:Vector2)->void:
	var local:Vector2=(p-d.at).rotated(-d.angle)
	corner=-1
	for i in 4:
		if local.distance_to(CORNERS[i])<26.:
			corner=i
			break
	if corner<0 and not SHEET.grow(5).has_point(local):return
	d.landed=d.at
	initial=d.angle
	down=p
	moved=false
	d.offset=d.at-p
	d.grip=SLIDE if corner<0 else SPIN
	d.words=""

func move(d,p:Vector2)->void:
	if down.distance_to(p)>5.:moved=true
	if d.grip==SPIN:
		if p.distance_to(d.at)>44.:
			d.angle=wrapf(initial+(down-d.at).angle_to(p-d.at),-PI,PI)
	elif d.grip==SLIDE:d.at=(p+d.offset).clamp(Vector2(61,62),Vector2(895,394))

func release(g,d,p:Vector2)->void:
	move(d,p)
	var tap:bool=d.grip==SLIDE and not moved and (down-d.landed).length()<83.
	if d.grip==SLIDE and not moved:d.at=d.landed
	var was_aligned:bool=d.landed.distance_to(d.PATCH)<=13. and absf(wrapf(initial,-PI,PI))<=.105
	d.grip=-1
	if tap and was_aligned:
		d.press(g)
		return
	if near_edge(d):d.at=d.PATCH
	if near_mark(d):d.angle=0.
	if moved and ready(d) and not was_aligned:g.play_foley(d.RUSTLE)
	d.keep_fit(g)

static func turn(d)->void:
	# A freehand angle can fall between two of R's thirty-degree detents.
	d.angle=wrapf((floorf((d.angle+.0001)/(PI/6))+1.)*(PI/6),-PI,PI)
	d.words=""

static func corner_ink(v,at:Vector2,angle:float,active:bool)->void:
	var color:=Ink.HONEY if active else Ink.GREEN
	var point:=Vector2.from_angle(angle)
	var c:=at-point*22
	Light.wash(v,at,Vector2(22,22),0,Color("#081b1de3"))
	v.draw_arc(c,22,angle-.51,angle+.51,14,color,1.8,true)
	var tip:=c+point.rotated(.56)*22
	var tangent:=point.rotated(.56+PI*.5)
	v.draw_colored_polygon(PackedVector2Array([tip+tangent*4,tip-tangent*2+point*3.4,tip-tangent*2-point*3.4]),color)

func plate(v,g,d)->void:
	v.draw_texture_rect_region(g.lamp_marks.BACK,Rect2(0,0,960,540),g.lamp_marks.BACK_CROP)
	var match_edge:=near_edge(d)
	var aligned:=ready(d)
	d.paper(v,d.at,d.angle,1.,true)
	if match_edge:
		v.draw_set_transform(d.PATCH)
		for i in [5,18,30]:
			v.draw_polyline(PackedVector2Array(d.EDGE.slice(i,i+7)),Ink.HONEY if aligned else Ink.GREEN,2.,true)
		if aligned:
			v.draw_polyline(PackedVector2Array(d.DENT),Ink.HONEY,2.4,true)
			for p in [d.DENT[0],d.DENT[-1]]:
				Light.wash(v,p,Vector2(13,13),0.,Color("#f5c253b2"))
				Ink.drop(v,p,Color("#fff3c4"),3.5)
		v.draw_set_transform(Vector2.ZERO)
	for i in 4:
		var arm:Vector2=CORNERS[i].rotated(d.angle)
		var gripping:bool=d.grip==SPIN and corner==i
		if gripping or (not aligned and d.grip!=SPIN):corner_ink(v,d.at+arm,arm.angle(),gripping)

func draw(v,g,d)->void:
	var fitting:bool=g.screen=="repair_fit"
	if fitting:plate(v,g,d)
	else:
		v.draw_texture_rect(d.DRAWER,Rect2(0,0,960,540),false)
		d.paper(v,Vector2(468,218),-.06,1.76)
	Chart.mist(v,Rect2(0,0,960,86),Color(DARK,.9),Color(DARK,0))
	Chart.mist(v,Rect2(0,366,960,104),Color(DARK,0),Color(DARK,.99))
	v.draw_rect(Rect2(0,470,960,70),DARK)
	Ink.heading(v,"纸样与灯底" if fitting else d.ITEM,Vector2(154,45),v.CREAM)
	v.center(d.LEAVE.get_center()+Vector2(0,6),"Esc   收起",16,v.MINT)
	var msg:String=d.words
	if not fitting:msg="补灯时爹扶着铜片，我把缺角和弯痕都描了下来。"
	elif msg.is_empty():
		if ready(d):msg="两道月牙重在一起了。按一按铜片。"
		elif near_edge(d):msg="捏住纸角转一转，让两道月牙也合上。"
		else:msg="纸上缺了一小角。挪到铜片上，看看边儿合不合。"
	v.label_text(Vector2(36,448),msg,21,v.CREAM,true)
	if fitting:
		v.label_text(Vector2(36,502),"拖纸面挪动，捏纸角旋转   /   方向键微调",16,v.MINT)
		Ink.action(v,d.TURN,"R","转纸",false,Ink.GREEN)
		Ink.action(v,d.PRESS,"E","按实",ready(d),Ink.HONEY)
	else:v.label_text(Vector2(36,502),"找到旧灯，再把纸样铺到灯底。",16,v.MINT)
