extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Hint := Color("#ffe2a0")
const Thin := Color("#fff4c69c")
const WARM := Color("#fff5d6")
static var glaze:CanvasTexture

static func offered(g) -> bool:
	return g.show_first_steps and g.guide_target.is_empty() and g.bowl_setting.first_offer(g)

static func tag(g) -> Rect2:
	var point:Vector2=(g.bowl_setting.BENCH_FACE.get_center()-g.cam)*g.zoom_factor
	return Rect2(point+Vector2(35,-38),Vector2(132,38))

static func at_tag(g,p:Vector2) -> bool:
	return offered(g) and tag(g).has_point(p)

static func seat_glow(v,seat:Vector2,close:bool) -> void:
	var color:=WARM if close else Hint
	v.draw_texture_rect(preload("res://assets/ember.tres"),Rect2(seat-Vector2(48,28),Vector2(96,56)),false,Color(1,1,1,.68))
	v.draw_set_transform(seat,0,Vector2(1,.62))
	v.draw_arc(Vector2.ZERO,22,.0,TAU,36,Color("#37241cbb"),4.,true)
	v.draw_arc(Vector2.ZERO,22,.0,TAU,36,color,2.,true)
	v.draw_set_transform(Vector2.ZERO)
	for i in [-1,1]:Ink.drop(v,seat+Vector2(27*i,0),color,3.)

static func thread(v,start:Vector2,seat:Vector2) -> void:
	var delta:=seat-start
	if delta.length()<68:return
	var midway:=start.lerp(seat,.5)+Vector2(43,11)
	var count:=ceili(delta.length()/13.)
	for i in range(1,count):
		var t:=float(i)/count
		var p:=start.lerp(midway,t).lerp(midway.lerp(seat,t),t)
		if minf(p.distance_to(start),p.distance_to(seat))<30:continue
		v.draw_circle(p,2.2,Color("#5135209b"),true,-1,true)
		v.draw_circle(p,1.4,Thin,true,-1,true)

static func paint(v,g,b) -> void:
	var seat:Vector2=(b.PLACE_FACE.get_center()-g.cam)*g.zoom_factor
	var start:Vector2=(b.BENCH_FACE.get_center()-g.cam)*g.zoom_factor
	if not b.dragging_bowl():
		if not offered(g) or g.scene_walk.hover_id not in ["","rice_bench"]:return
		var hot:bool=g.scene_walk.hover_id=="rice_bench" or b.drag_from_room
		var box:=tag(g)
		if hot:
			thread(v,start,seat)
			seat_glow(v,seat,false)
		var point:=box.position+Vector2(9,19)
		v.draw_line(start+Vector2(19,-2),point,Hint,1.4,true)
		v.draw_texture_rect(g.pocket.WASH,box.grow(3),false)
		v.wick_cursor(point+Vector2(8,1))
		v.label_text(box.position+Vector2(34,25),"拖到筷子旁" if hot else "端起青碗",16,Hint if hot else WARM,true)
		return
	var ready:bool=b.PLACE_DROP.has_point(g.cam+b.room_finger/g.zoom_factor)
	var at:Vector2=seat if ready else b.room_finger
	v.draw_rect(Rect2(0,0,960,540),Color("#10272232"))
	if not ready:thread(v,at,seat)
	seat_glow(v,seat,ready)
	v.draw_texture_rect(preload("res://assets/foot_shadow.tres"),Rect2(at-Vector2(26,-3),Vector2(52,20)),false)
	if glaze==null:
		glaze=CanvasTexture.new()
		glaze.diffuse_texture=b.BOWL
		glaze.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	v.draw_texture_rect(glaze,Rect2(at-Vector2(23,16),Vector2(46,31)),false)
	var label:=Vector2(clampf(seat.x,90,870),seat.y-56 if seat.y>82 else seat.y+56)
	v.draw_texture_rect(g.pocket.WASH,Rect2(label-Vector2(88,21),Vector2(176,42)),false)
	v.center(label+Vector2(0,6),"松手，端到桌前" if ready else "放到筷子旁",17,Hint,true)
