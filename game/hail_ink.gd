extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")

# Keep the pilot's voice over the bow as it glides past. Lettering is
# painted after the lifted sleeve, including at a far overhead reach.
static func answer(v,boat:Rect2)->void:
	var at:=Vector2(boat.position.x+boat.size.x*.48,104.)
	at.x=clampf(at.x,92.,868.)
	Ink.wash(v,at,Vector2(109,34),.96)
	v.center(at+Vector2(0,6),"哪一级？",19,Quay.PAPER,true)
	Ink.drop(v,at-Vector2(52,0),Quay.GOLD,4.)
	Ink.drop(v,at+Vector2(52,0),Quay.GOLD,4.)

static func draw(v,g,f,boat:Rect2)->void:
	var trip=g.mother_walk
	var line:=""
	var how:="拖动红巾　·　或按住空格，用方向键挥巾"
	var pilot:="阿婆" if trip.kind()==0 else "船工"
	match trip.mode:
		"watch":
			if not f.visible_to_pilot(g):
				line="还远呢。等船过来。" if fposmod(float(trip.age),trip.PERIOD)<trip.PERIOD*.5 else "那条船已经过去了。再等一条吧。"
			else:
				line=pilot+"看得见了。把手巾举高，左右招一招。"
		"listens":
			answer(v,boat)
			line=pilot+"横住了桨，等我指岸。"
			how="从高处往左下方挥，把红巾带到石阶上"
		"coming":
			line="桨叶一沉，船头朝石阶转过来了。"
			how="等船靠稳，再问问"+pilot
		"tied":
			line="船头挨着石阶了。"
			how="点船上的"+pilot+"，问问爹的下落"
	var to:Vector2=f.towards(g)
	if to.is_finite():
		var shore:bool=f.STAIR.has_point(to)
		if shore:
			Ink.ring(v,to,Quay.GOLD)
			how="把手巾往左下方带，指给"+pilot+"看"
		else:
			if trip.mode=="listens":how="往右上方举高些，再指向左下方的石阶"
			elif f.tip.y>f.HIGH:how="往上举，让红手巾高过石沿"
			elif f.swing_dir!=0:how="再往回挥一下"
			else:how="向左或向右挥出去"
		if f.tip.distance_to(to)>30:
			Ink.trail(v,f.tip,to,true)
			var dir:Vector2=f.tip.direction_to(to)
			var at:=to-dir*(20. if shore else 0.)
			var chevron:=PackedVector2Array([at-dir.rotated(.55)*11.,at,at-dir.rotated(-.55)*11.])
			v.draw_polyline(chevron,Ink.SHADOW,4.,true)
			v.draw_polyline(chevron,Quay.GOLD,2.,true)
	Quay.heading(v,"低阶招船",f.LEAVE,"放低手",Vector2.INF)
	Quay.mist(v)
	Quay.caption(v,line,how,Quay.PAPER,Quay.GOLD,665.)
	if trip.mode=="tied":Ink.action(v,f.TALK,"E","问问"+pilot,false,Quay.GOLD)
