extends RefCounted

# A second opportunity to take mother's sketch after choosing the wedge
# instead of asking for paper. Her other route and any folded copy win.
const Ink:=preload("res://glance_ink.gd")
const AT:=Vector2(169,304)
const PAPER:=Rect2(-110,-57,220,114)
const TAKE:=Rect2(89,367,175,38)
const DURATION:=.76
var age:=DURATION

func offered(g,d)->bool:
	return d.seated and g.screen=="door_wedge" and g.room=="home" and g.notes.has("departure") \
		and not g.wayslip.has_paper(g) and not g.wayslip.state(g).has("west") \
		and not g.world.get("rescued",false) and not g.world.get("father_home",false) \
		and g.local_spots.has("mother") and g.mother_walk.location==""

func pose()->Transform2D:
	var t:=1.-age/DURATION
	return Transform2D(-.103+.35*t,AT+Vector2(-291.*t*t,40.*t-28.*sin(t*PI)))

func moving(d)->bool:
	return age<DURATION and d.seated and not d.paused

func animate(dt:float)->void:
	age=minf(DURATION,age+minf(.12,dt))

func take(g,d,at:=Vector2.INF)->bool:
	if not offered(g,d):return false
	if at.is_finite() and not PAPER.has_point(pose().affine_inverse()*at) and not (age>=DURATION and TAKE.has_point(at)):
		return false
	d.leave(g)
	g.wayslip.take(g,"west")
	return true

func draw(v,g,d)->void:
	if not offered(g,d):return
	var s=g.wayslip
	var frame:=pose()
	v.draw_set_transform_matrix(frame)
	v.draw_texture_rect(s.PAPER,Rect2(PAPER.position+Vector2(3,8),PAPER.size),false,Color("#2a1710ad"))
	v.draw_texture_rect(s.PAPER,PAPER,false)
	v.draw_texture_rect_region(s.INK,Rect2(-84,-31,111,66),Rect2(0,0,256,152))
	v.label_text(Vector2(32,-2),"西 渡",17,s.PEN,true)
	v.draw_line(Vector2(30,6),Vector2(78,6),Color("#8b6349a9"),1.,true)
	v.label_text(Vector2(45,23),"阿芸",12,s.RUST,true)
	v.draw_set_transform(Vector2.ZERO)
	if age>=DURATION:
		Ink.wash(v,TAKE.get_center(),Vector2(127,38),.91)
		Ink.action(v,TAKE,"P","接过娘的路笺",false,Ink.HONEY)
