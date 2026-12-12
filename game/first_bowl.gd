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
	return Rect2(point+Vector2(35,-31),Vector2(152,42))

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

# The shortcut travels with the bowl. The entire inscription, including
# the keycap, can be picked up and dragged to the empty place at the table.
static func inscription(v,box:Rect2,start:Vector2,hot:bool) -> void:
	var at:=box.get_center()
	var tint:=Color("#ffdfa3") if hot else WARM
	Ink.wash(v,at+Vector2(-2,1),Vector2(109,36),.97)
	var pin:=start+Vector2(10,-8)
	var tip:=box.position+Vector2(5,21)
	var angle:=(tip-pin).angle()
	Ink.Light.wash(v,pin,Vector2(21,12),angle,Color("#ffcc666b") if hot else Color("#ffd77740"))
	v.draw_line(pin,tip,Color("#313027ab"),2.6,true)
	v.draw_line(pin,tip,Hint,1.1,true)
	Ink.drop(v,pin,Color("#fffbd8"),5. if hot else 3.5)
	var key:=box.position+Vector2(31,21)
	var shell:=PackedVector2Array()
	for offset in [Vector2(-22,-7),Vector2(-17,-12),Vector2(17,-12),Vector2(22,-7),Vector2(22,7),Vector2(17,12),Vector2(-17,12),Vector2(-22,7)]:
		shell.append(key+offset)
	if hot:v.draw_colored_polygon(shell,Hint)
	shell.append(shell[0])
	v.draw_polyline(shell,Hint,1.15,true)
	v.center(key+Vector2(0,5),"点按" if hot else "空格",14,Color("#153636") if hot else Hint,true)
	v.center(at+Vector2(27,6),"或拖到筷旁" if hot else "给爹留饭",17,tint,true)
	Ink.drop(v,at+Vector2(80,0),Hint,3.5)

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
		inscription(v,box,start,hot)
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
	v.Hud.tag(v,Rect2(label-Vector2(74,19),Vector2(148,38)),ready)
	v.center(label+Vector2(0,6),"松手，端到桌前" if ready else "放到筷子旁",17,Hint,true)
