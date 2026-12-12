extends RefCounted

static var PLATE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/paper_reach.webp")
const FORK_GATE:=Vector2(648,99)
const MILL_GATE:=Vector2(85,391)
const LADDER:=Vector2(567,185)
const LADDER_ART:=Rect2(543,85,56,83)
const MILL_FOOT:=Vector2(824,645)
const MILL_TIE:=Vector2(834,798)
# Keep a boat's centre in clear water. Either side of the shoal is passable.
static var banks:=PackedVector2Array([
	Vector2(20,252),Vector2(117,208),Vector2(164,185),Vector2(150,154),
	Vector2(263,117),Vector2(331,84),Vector2(391,53),Vector2(390,107),
	Vector2(463,153),Vector2(550,175),Vector2(646,189),Vector2(751,204),
	Vector2(808,224),Vector2(934,238),Vector2(934,258),Vector2(829,299),
	Vector2(723,322),Vector2(639,338),Vector2(595,355),Vector2(735,412),
	Vector2(764,435),Vector2(20,435)
])
static var shoal:=PackedVector2Array([
	Vector2(291,257),Vector2(318,222),Vector2(375,200),Vector2(426,198),
	Vector2(479,215),Vector2(474,240),Vector2(414,266),Vector2(333,275)
])

static func water(p:Vector2)->bool:
	return Geometry2D.is_point_in_polygon(p,banks) and not Geometry2D.is_point_in_polygon(p,shoal)

static func flow(p:Vector2)->Vector2:
	var stream:=1.0-smoothstep(16,97,absf(p.y-(365-p.x*.24)))
	return Vector2(-8-stream*17,3+stream*6)

static func fleck(v,p:Vector2,t:float,size:float)->void:
	v.draw_set_transform(p,sin(t*.79)*.27,Vector2.ONE*size)
	var corners:=PackedVector2Array([Vector2(-5,-2),Vector2(-2,-3),Vector2(6,0),Vector2(4,2),Vector2(-3,1)])
	v.draw_colored_polygon(corners,Color("#b4c3a6"))
	v.draw_line(corners[0],corners[2],Color("#f4e8c3"),1.3,true)
	v.draw_set_transform(Vector2.ZERO)

static func scraps(v,frame:Transform2D,inside:bool,age:float)->void:
	var start:=LADDER+Vector2(-4,13) if inside else FORK_GATE
	var mid:=Vector2(466,300) if inside else Vector2(638,115)
	var end:=MILL_GATE if inside else Vector2(553,190)
	for i in 14 if inside else 8:
		var t:=fposmod(age*.041+i*.1731,1)
		var p:=start.bezier_interpolate(mid,mid.lerp(end,.55),end,t)
		p+=Vector2(sin(i*6.1+t*7)*3,sin(i*7.1+t*9)*5)
		# Flecks trail out of the passage and point back toward the source.
		var screen:=frame*p
		fleck(v,screen,i+t*5,frame.get_scale().x*(.66+.58*t))
	v.draw_set_transform_matrix(frame)

static func ladder_on_bank(v)->void:
	var top:=MILL_FOOT+Vector2(-2,4)
	var foot:=MILL_TIE-Vector2(6,41)
	for dx in [-8,8]:
		v.draw_line(top+Vector2(dx,0),foot+Vector2(dx,0),Color("#5c4532"),4.4,true)
		v.draw_line(top+Vector2(dx-1,0),foot+Vector2(dx-1,0),Color("#c09b68"),1.6,true)
	for i in 7:
		var rung:=top.lerp(foot,(i+.6)/7.0)
		v.draw_line(rung-Vector2(8,0),rung+Vector2(8,-1),Color("#9f7c4d"),3.3,true)
