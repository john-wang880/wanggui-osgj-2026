extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/lamp_bench.webp")
const FABRIC:=preload("res://assets/swallow_cloth.png")
const Light:=preload("res://room_light.gd")
const CLOSE:=Rect2(822,18,115,35)
const CLOTH:=Vector2(224,327)
const DROPS:=[Vector2(373,86),Vector2(456,21),Vector2(537,91)]
const EMBER:=Vector2(794,346)
const WICK:=Vector2(468,298)
const ALL_DRY:=7
const TAKE:=Rect2(756,473,171,43)
const NAMES:=["台角的干布","提梁左侧","提梁顶上","提梁右侧","纸包里的火种","灯芯"]

var held:=""
var at:=Vector2.ZERO
var focus:=-1
var message:=""

func open(g)->void:
	if not g.fit.carried(g.world) or g.world.lit:return
	held=""
	focus=-1
	message=""
	g.screen="lamp_bench"

func dry(g)->int:
	return clampi(int(g.world.get("lamp_handle_dry",0)),0,ALL_DRY)

func position_of(id:int)->Vector2:
	if id==0:return CLOTH
	if id==4:return EMBER
	if id==5:return WICK
	return DROPS[id-1]

func which(p:Vector2)->int:
	if Rect2(CLOTH-Vector2(75,36),Vector2(150,72)).has_point(p):return 0
	for i in range(1,6):
		if p.distance_to(position_of(i)) < (35 if i==4 else 23):return i
	return -1

func next_drop(mask:int)->int:
	for i in 3:
		if (mask & (1<<i))==0:return i+1
	return 4

func rub(g,previous:Vector2,current:Vector2)->void:
	var before:=dry(g)
	var mask:=before
	for i in 3:
		var nearest:=current if previous.is_equal_approx(current) else Geometry2D.get_closest_point_to_segment(DROPS[i],previous,current)
		if nearest.distance_to(DROPS[i])<=20:mask|=1<<i
	if mask==before:return
	g.world["lamp_handle_dry"]=mask
	message="提梁干了。右边纸包里的火种还红着。" if mask==ALL_DRY else "布上洇开一小块深色，提梁这头干了。"
	g.persist()

func lift_ember(g)->bool:
	if dry(g)!=ALL_DRY:
		message="手往上一搭，提梁还是滑的。先用布把水擦了。"
		return false
	held="ember"
	at=EMBER
	message="火头在纸捻尖上。灯门开着。"
	return true

func light(g)->void:
	if held!="ember" or dry(g)!=ALL_DRY:return
	held=""
	focus=-1
	g.world.erase("lamp_handle_dry")
	g.world.wick=true
	g.world.lit=true
	g.active="lamp"
	message="灯芯亮了。提起来，光也跟着走。"
	g.persist()

func leave(g)->void:
	held=""
	if g.world.lit:g.screen="walk"
	else:g.choices("rack")

func pointer(g,event:InputEventMouse,point:Vector2)->bool:
	if event is InputEventMouseMotion:
		if held=="":
			var hit:=-1 if g.world.lit else which(point)
			if focus==hit:return false
			focus=hit
		else:
			if held=="cloth":rub(g,at,point)
			at=point
		return true
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return false
	if event.pressed:
		if CLOSE.has_point(point) or (g.world.lit and TAKE.has_point(point)):leave(g);return true
		if g.world.lit:return false
		focus=which(point)
		match focus:
			0:
				held="cloth"
				at=point
				message=""
			4:lift_ember(g)
			5:message="灯芯藏在罩里，捻头还是干的。"
			1,2,3:message="手指沾了水。台角搭着块干布。"
			_:return false
	elif held=="cloth":
		rub(g,at,point)
		held=""
	elif held=="ember":
		if which(point)==5:light(g)
		else:
			held=""
			message="纸捻搁回了碟边，火头还在。"
	else:return false
	return true

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if g.world.lit:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:leave(g)
		return
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var step:=-1 if k in [KEY_LEFT,KEY_A] else 1
		focus=posmod(focus+step,6) if focus>=0 else (5 if step<0 else 0)
		if held!="":at=position_of(focus)
		return
	if k not in [KEY_E,KEY_ENTER,KEY_SPACE]:return
	if focus<0:focus=0 if dry(g)!=ALL_DRY else 4
	match focus:
		0:
			held="cloth"
			focus=next_drop(dry(g))
			at=position_of(focus)
		1,2,3:
			if held!="cloth":message="水是擦得掉的。先取台角那块干布。";return
			at=position_of(focus)
			rub(g,at,at)
			focus=next_drop(dry(g))
			if focus==4:held=""
			else:at=position_of(focus)
		4:
			if lift_ember(g):focus=5;at=WICK
		5:
			if held=="ember":light(g)
			else:message="灯芯还是干的。"

func rag(view,center:Vector2)->void:
	var corners:=PackedVector2Array([center+Vector2(-70,-14),center+Vector2(22,-32),center+Vector2(73,-6),center+Vector2(46,23),center+Vector2(-43,34)])
	var shadow:=corners.duplicate()
	for i in shadow.size():shadow[i]+=Vector2(2,4)
	view.draw_colored_polygon(shadow,Color("#20251c80"))
	var uv:=PackedVector2Array([Vector2(.03,.38),Vector2(.52,.27),Vector2(.83,.45),Vector2(.73,.83),Vector2(.11,.91)])
	view.draw_polygon(corners,PackedColorArray([Color("#c7bd9d")]),uv,FABRIC)
	var flap:=PackedVector2Array([corners[0],corners[1],center+Vector2(2,10),corners[4]])
	view.draw_polygon(flap,PackedColorArray([Color("#989e92")]),PackedVector2Array([uv[0],uv[1],Vector2(.35,.68),uv[4]]),FABRIC)
	view.draw_polyline(PackedVector2Array([corners[1],center+Vector2(2,10),corners[4]]),Color("#d1c7a066"),1.4,true)

func droplet(view,p:Vector2)->void:
	var body:=PackedVector2Array([p+Vector2(0,-8),p+Vector2(4,-1),p+Vector2(4,3),p+Vector2(1,5),p+Vector2(-3,4),p+Vector2(-4,1)])
	view.draw_colored_polygon(body,Color("#a5d1dce0"))
	view.draw_line(p+Vector2(-2,-1),p+Vector2(0,-4),Color("#faf5dc"),1.8,true)

func draw(view,g)->void:
	view.draw_texture_rect(BOARD,Rect2(0,0,960,540),false)
	var lit:bool=g.world.lit
	if not lit:
		var mask:=dry(g)
		for i in 3:
			if (mask & (1<<i))==0:droplet(view,DROPS[i])
	if held!="cloth":rag(view,CLOTH)
	if lit or held=="ember":
		var tip:=WICK if lit else at
		Light.wash(view,tip,Vector2(88,91) if lit else Vector2(18,19),0,Color(1,.58,.14,.45))
		if lit:
			view.draw_colored_polygon(PackedVector2Array([tip+Vector2(-4,0),tip+Vector2(-5,-7),tip+Vector2(1,-20),tip+Vector2(2,-11),tip+Vector2(5,-5),tip+Vector2(3,0)]),Color("#ffbd50"))
			view.draw_line(tip+Vector2(0,-1),tip+Vector2(1,-9),Color("#fff1a3"),3,true)
		else:
			view.draw_line(tip+Vector2(24,23),tip,Color("#624b36"),4,true)
			view.draw_circle(tip,3,Color("#ffb963"),true,-1,true)
	if held=="cloth":rag(view,at)
	view.draw_texture_rect(view.TITLE_SHADE,Rect2(0,0,410,73),false)
	view.label_text(Vector2(30,46),"借用台",27,view.CREAM,true)
	view.draw_rect(CLOSE,Color("#233732ed"))
	view.center(CLOSE.get_center()+Vector2(0,6),"起身　Esc",15,view.CREAM)
	if focus>=0 and not lit:
		var target:=position_of(focus)
		var label_pos:=Vector2(target.x+20,maxf(7,target.y-25))
		view.draw_arc(target,18,2.0,4.8,17,Color("#f4d8a2"),1.5,true)
		var width:float=view.SANS.get_string_size(NAMES[focus],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+19
		view.draw_rect(Rect2(label_pos,Vector2(width,26)),Color("#293a33ed"))
		view.label_text(label_pos+Vector2(9,18),NAMES[focus],15,view.CREAM)
	view.rect(0,426,960,114,Color("#21342ffa"))
	var words:=message
	if words=="":words="提梁干了。纸包里的火种还亮着。" if dry(g)==ALL_DRY else "手一提，水从灯把上滴下来。"
	view.label_text(Vector2(33,468),words,22,view.CREAM,true)
	if lit:
		view.draw_rect(TAKE,Color("#e7d4ac"))
		view.center(TAKE.get_center()+Vector2(0,7),"提灯起身　E",17,Color("#2d4038"),true)
	else:
		var tip:="把火种拖到灯芯" if dry(g)==ALL_DRY else "拖动干布，擦过提梁上的水珠"
		view.label_text(Vector2(34,511),tip+"　　　← → 选择　 E 动手",16,view.MINT)
