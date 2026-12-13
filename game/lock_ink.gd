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
				guide="按住绳结收绳　·　松手歇一歇，闸板不会落下"
				label="按住收闸绳"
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
