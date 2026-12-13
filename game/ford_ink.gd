extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const JUMP:=Rect2(797,482,148,40)
const JADE:=Color("#98ffe1")
const CORAL:=Color("#ffad82")

static func spot(v,f)->void:
	var held:bool=f.charge>=0.
	var mark:Vector2=f.footprint()
	var result:int=f.touch(mark,f.age+f.FLIGHT)
	var ready:bool=held and result==f.Touch.DRY
	var washed:bool=f.swamped(f.target,f.age+f.FLIGHT)
	var tint:=JADE if ready else (CORAL if washed else Quay.GOLD)
	var to:Vector2=f.stone(f.target,f.age)
	var r:float=f.WIDTH[f.target]*.51
	var peak:=to-Vector2(0,r*.58+11.+sin(f.age*4.)*2.)
	Light.wash(v,to,Vector2(1.7*r,r),0.,Color(tint,.28 if ready else .14))
	f.ring(v,to,r+1.2,Color("#081d21cc"))
	f.ring(v,to,r,tint)
	if ready:f.ring(v,to,r+4.,Color(JADE,.83))
	Ink.drop(v,peak,Quay.NIGHT,7.)
	Ink.drop(v,peak,tint,5.)
	if not held:return
	if ready:tint=Quay.PAPER
	Light.wash(v,mark,Vector2(17,12),0.,Color(tint,.7))
	f.ring(v,mark,7.9,Color("#112929ec"))
	f.ring(v,mark,6.5,tint)
	v.draw_circle(mark,2.4,tint,true,-1.,true)

static func bank(v,f)->void:
	Quay.heading(v,"西渡 · 桥下汀步",f.PAUSE,"收脚" if f.charge>=0. else "歇脚",Vector2.INF)
	var what:String=f.note
	var how:="按住石面，松手跳　·　左右选方向，上下选岔路"
	var tint:=Quay.PAPER
	var key:="起跳"
	if f.flight>=0.:
		if not f.returning:return
		how="站稳再来"
	elif f.charge>=0.:
		var result:int=f.touch(f.footprint(),f.age+f.FLIGHT)
		how="按着滑到另一块石上　·　滑回脚下收脚" if f.source==f.POINTER else "水纹相合就松手　·　Esc 收脚"
		match result:
			f.Touch.DRY:
				tint=JADE;key="松手"
				what="正好，松手！";how="水纹合拢了"
			f.Touch.WAVE:
				tint=CORAL;what="落脚时，浪会漫过石面。";how="等浪退，或换一块石头"
			f.Touch.LONG:
				tint=CORAL;what="过头了。";how="滑回脚下或点右键收脚" if f.source==f.POINTER else "按 Esc 收脚，再试一次"
			f.Touch.SHORT:
				if f.charge>=.67:
					what="还隔着水。";how="等竹排靠近些"
				else:what="还差一点。"
	elif what=="":
		what="低石让浪盖住了。高些的青苔石还露着。" if f.swamped(f.target,f.age+f.FLIGHT) else "下一脚 · "+str(f.NAMES[f.target])
	Quay.mist(v)
	Quay.caption(v,what,how,tint,Quay.GOLD)
	if f.flight<0.:Ink.action(v,JUMP,"空格",key,false,tint)
