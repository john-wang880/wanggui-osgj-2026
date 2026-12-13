extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")

static func rest(v,f)->void:
	v.draw_rect(Rect2(0,0,960,540),Color("#10202671"))
	var at:=Vector2(480,246)
	Ink.wash(v,at,Vector2(435,165))
	Quay.tide(v,at-Vector2(113,47),-1,Quay.GOLD)
	Quay.tide(v,at+Vector2(113,-47),1,Quay.GOLD)
	v.center(at-Vector2(0,39),"在水闸边歇脚",24,Quay.PAPER,true)
	v.center(at-Vector2(0,4),"正在重玩，原来的进度会保留。" if v.g.sample_replay else "留在这里，下回可以接着开闸。",16,Ink.GREEN)
	Ink.action(v,f.TITLE,"T","回标题" if v.g.sample_replay else "存档回标题",false,Quay.PAPER)
	Ink.action(v,f.BACK,"B","随船回西渡",false,Quay.PAPER)
	Ink.action(v,f.HAND,"E","接着走",false,Quay.GOLD)

static func draw(v,f)->void:
	Quay.heading(v,"纸坊水口 · 过菜船",f.PAUSE,"接着走" if f.paused else "歇脚",Vector2.INF)
	Quay.mist(v)
	if f.paused:
		rest(v,f)
		return
	var guide:="点岸边走动　·　← → 走　 E 动手"
	var label:=""
	var status:=""
	match f.nearby():
		"inlet":
			if f.crossing>0.:status="船已过闸"
			else:
				guide="点红把手开关水口　·　右键或 R 退水"
				label="合上水口" if f.admission==1 else "拧开放水"
		"hoist":
			if f.lift>=1.:status="闸板已挂稳"
			elif f.level<.94:guide="等水面涨到白痕，再收绳"
			else:
				guide="往下拽绳结，再抬手　·　也可以一直按住 E"
				label="按住收闸绳" if f.stroke<0. else ""
		"stairs":
			if f.crossing>=1.:
				label="进纸坊"
				guide="点石梯，随阿婆上岸"
			else:
				status="在石梯等船"
				guide="点岸边走回木闸" if f.lift<1. else "等船头靠稳"
	Quay.caption(v,f.instructions(),guide,Quay.PAPER,Quay.GOLD,655.)
	if not label.is_empty():
		Ink.action(v,f.HAND,"E",label,f.turning,Quay.GOLD)
	elif not status.is_empty():
		v.center(f.HAND.get_center()+Vector2(-15,6),status,17,Ink.GREEN,true)

static func rope(v,f,grip:Vector2,knot:Vector2)->void:
	var cord:=PackedVector2Array([Vector2(f.DIVIDE,141),Vector2(f.ROPE_X,146),grip,knot])
	v.draw_polyline(cord,Color("#603e24"),3.7,true)
	v.draw_polyline(cord,Color("#ce9655"),1.5,true)
	if f.level>=.94 and f.lift<1. and not f.paused:
		var gold:=Quay.GOLD
		Ink.Light.wash(v,knot,Vector2(20,22),0.,Color(gold,.66))
		v.draw_arc(knot,9,0,TAU,24,Quay.NIGHT,2.7,true)
		v.draw_arc(knot,9,0,TAU,24,gold,1.6,true)
		var sign_:=1. if f.stroke<84. else -1.
		var at:=knot+Vector2(0,sign_*(18+sin(f.clock*4)*2))
		var barb:=PackedVector2Array([at+Vector2(-5,0),at+Vector2(0,5*sign_),at+Vector2(5,0)])
		v.draw_polyline(barb,Quay.NIGHT,4,true)
		v.draw_polyline(barb,gold,2,true)
	Ink.drop(v,knot,Color("#6b241c"),6.2)
	Ink.drop(v,knot,Color("#ed6837"),4.)
