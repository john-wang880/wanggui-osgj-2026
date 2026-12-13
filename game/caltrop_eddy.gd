extends RefCounted

# The tray floats. The ring and leaves move with it on the street layer,
# keeping the speech and reply canvas still even when the water is moving.
const Light:=preload("res://room_light.gd")
const RIM:=Color("#fff1ad")
const GOLD:=Color("#ffdc77")

static func visible(g)->bool:
	return g.screen=="walk" and g.greeting.words==g.greeting.reply.LEAF_LINE and g.greeting.speaker=="boatwoman" and not g.greeting.reply.actions(g).is_empty()

static func ring(box:Rect2)->Vector2:
	return box.position+box.size*Vector2(.92,.674)

static func leaf(at:Vector2,age:float)->Vector2:
	return at+Vector2(18.+cos(age*2.)*14.,sin(age*2.)*7.)

static func touched(g,p:Vector2)->bool:
	if not visible(g):return false
	var point:Vector2=g.cam+p/g.zoom_factor
	var box:Rect2=g.landing.float_box(g)
	return box.grow(6).has_point(point) or point.distance_to(leaf(ring(box),g.age))<=19.

static func draw(v,box:Rect2,age:float)->void:
	var at:=ring(box)
	var turn:=age*2.
	var p:=leaf(at,age)
	Light.wash(v,at,Vector2(45,28),0.,Color("#ffcf5c7a"))
	var arc:=PackedVector2Array()
	for i in 17:
		var a:=turn-.46-i*.21
		arc.append(at+Vector2(18.+cos(a)*15.,sin(a)*7.5))
	v.draw_polyline(arc,Color("#144948e6"),3.2,true)
	v.draw_polyline(arc,Color("#def8d8cf"),1.2,true)
	v.draw_circle(p+Vector2(0,2),9,Color("#022d2da6"),true,-1,true)
	for i in 3:
		var stem:=Vector2.from_angle(turn*.6+2.1*i)*10.
		stem.y*=.78
		var mid:=p+stem*.64
		var rib:=stem.orthogonal()*.47
		var fan:=PackedVector2Array([p,mid-rib,p+stem,mid+rib])
		v.draw_colored_polygon(fan,[Color("#75b67d"),Color("#b2cc65"),Color("#60b896")][i])
		v.draw_polyline(PackedVector2Array([mid-rib,p+stem,mid+rib]),RIM,1.,true)
		v.draw_line(p,p+stem*.78,Color("#315e3d"),1.,true)
	v.draw_circle(p,2.,GOLD,true,-1,true)
	v.draw_arc(at,5.+sin(turn),0.,TAU,18,GOLD,1.7,true)
