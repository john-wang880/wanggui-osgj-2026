extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const VISIT:=Rect2(206,493,144,41)
var start:=Vector2.INF
var moved:=false

func available(g,f)->bool:
	return f.phase==f.Phase.READY and not f.resting and not f.print_page.active and g.room=="street" and g.local_spots.has(g.fish_pen.ID) and g.world.get("quay_carp_basket",false)

func clear()->void:
	start=Vector2.INF
	moved=false

func visit(g,f)->void:
	clear()
	if not available(g,f):return
	g.screen="walk"
	g.scene_walk.visit(g,g.fish_pen.ID)

func follow(at:Vector2)->void:
	if start.is_finite() and at.distance_to(start)>12.:moved=true

func release(g,f,at:Vector2)->void:
	if not start.is_finite():return
	follow(at)
	var pen:bool=f.WATER.has_point(at)
	var home:bool=not moved and f.LID_AREA.has_point(at) and f.can_cook(g)
	clear()
	if pen:visit(g,f)
	elif home:f.bring_home(g)
	else:f.words="鱼还在篓里。把篓子拖向水面，就去旁边的鱼围。"

func draw(v,g,f)->void:
	if not available(g,f):return
	if moved:
		var in_water:bool=f.WATER.has_point(f.hover)
		var point:Vector2=f.hover+Vector2(0,26)
		if in_water:
			f.rings(v,point+Vector2(0,21),43.+4.*sin(f.elapsed*5.),.9)
		else:
			for i in 3:
				var light:=Vector2(616.-i*20.,310.+sin(f.elapsed*5.+i)*4.)
				Ink.drop(v,light,Quay.CREAM,3.+i*.95)
		v.draw_texture_rect(g.pocket.icon(g.fish_pen.CREEL),Rect2(point-Vector2(38,36),Vector2(76,72)),false)
		Quay.caption(v,"松手，提到竹网边去。" if in_water else "往水面这边提。","进了鱼围，再挑一处水深的地方放鱼。",Quay.CREAM,Quay.BLUE)
		return
	if not f.can_cook(g):
		var grip:Vector2=f.CREEL.get_center()-Vector2(0,44)
		if f.LID_AREA.has_point(f.hover):Ink.ring(v,grip,Quay.CREAM)
		Ink.drop(v,grip,Quay.NIGHT,7.)
		Ink.drop(v,grip,Quay.GOLD,5.)
	Ink.action(v,VISIT,"V","去鱼围",VISIT.has_point(f.hover),Quay.BLUE)
