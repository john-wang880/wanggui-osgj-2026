extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const NIGHT := Color("#0a2228")

static func cast_hint(v,m)->void:
	var good:bool=m.catches(m.aim)
	if m.dragging and m.aim.distance_to(m.hand())<24.:return
	var tint:=Ink.GREEN if good else Ink.HONEY
	if m.dragging:
		var curve:=PackedVector2Array()
		for i in range(1,27):curve.append(m.course(i/26.))
		v.draw_polyline(curve,Color("#0d2a3182"),2.7,true)
		v.draw_polyline(curve,Color(tint,.81),1.2,true)
		Ink.drop(v,curve[12],tint,4.5)
		v.draw_set_transform(m.aim,0,Vector2(1,.56))
		v.draw_arc(Vector2.ZERO,27.,0.,TAU,40,Ink.SHADOW,4.,true)
		v.draw_arc(Vector2.ZERO,27.,0.,TAU,40,tint,2.1,true)
		v.draw_set_transform(Vector2.ZERO)
	else:
		Ink.ring(v,m.aim,tint)
		Ink.Light.wash(v,m.hand(),Vector2(28,27),0.,Color("#ffb9618e"))
		Ink.drop(v,m.hand()+Vector2(-16,-11),Ink.SHADOW,6.)
		Ink.drop(v,m.hand()+Vector2(-16,-11),Ink.HONEY,4.5)

static func draw(v,m)->void:
	Art.mist(v,Rect2(0,0,960,101),Color(NIGHT,.94),Color(NIGHT,0))
	Art.mist(v,Rect2(0,351,960,82),Color(NIGHT,0),NIGHT)
	v.draw_rect(Rect2(0,433,960,107),NIGHT)
	Ink.heading(v,"归船头缆" if m.homecoming else "西渡抛缆",Vector2(116,44),Ink.HONEY)
	Ink.action(v,m.EXIT,"Esc","交给沈娘" if m.homecoming else "回石阶",false,v.CREAM)
	var words:String=m.caption
	if m.dragging:words="圈口对着桩了。松手！" if m.catches(m.aim) else "让绳圈落在红布上。"
	elif m.phase=="tied" and m.pulling and m.strain>.62:words="绳股绷直了。松松手，让船自己荡过来。"
	if words=="":words="绳圈离手，朝石阶飞过去。"
	v.label_text(Vector2(32,464),words,19,v.CREAM,true)
	var hint:="把手里的绳圈拖向红布桩　　方向键挪落点"
	if m.dragging:hint="松手抛缆　　右键收回"
	elif m.phase=="tied":hint="按住缆绳收船，松手歇力"
	v.label_text(Vector2(33,505),hint,15,Color("#b6d4c8"))
	if m.phase in ["aim","tied"]:
		Ink.action(v,m.HAND,"E","按住收缆" if m.phase=="tied" else "抛出缆圈",m.pulling,Ink.HONEY)
