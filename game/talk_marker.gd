extends RefCounted

const Resident := preload("res://resident.gd")
const SAFE := Rect2(10,48,940,405)
const MAP := Rect2(763,3,192,116)
const DOT := Vector2(26,26)

# Read the interpolated feet in the live scene. The walking partner's
# logical spot is one physics tick ahead of the painted figure.
static func faces(g)->Array[Rect2]:
	var result:Array[Rect2]=[]
	for who in g.scene_view.crowd.get_children():
		if not who is Resident or not who.visible or who.is_queued_for_deletion():continue
		var unit:float=who.size_factor*g.zoom_factor*who.scale.y
		var foot:Vector2=(who.position-g.cam)*g.zoom_factor
		var top:=foot-Vector2(0,33. if who.kind=="douzi" else 50.)*unit
		var mask:=Rect2(top-Vector2(13,1)*unit,Vector2(26,23)*unit)
		if SAFE.intersects(mask):result.append(mask)
	return result

static func free_box(rect:Rect2,g,heads:Array[Rect2])->bool:
	if not SAFE.encloses(rect) or (g.show_minimap and MAP.intersects(rect)):return false
	for head in heads:
		if head.intersects(rect):return false
	return true

# Keep the familiar position when it is clear. If someone is walking just
# ahead of the speaker, put the bubble by a shoulder instead. In a tightly
# packed group omit the extra dot; the named action is always on the HUD.
static func dot(g,at:Vector2,heads:Array[Rect2])->Vector2:
	for shift in [Vector2.ZERO,Vector2(-43,33),Vector2(43,33),Vector2(-50,-3),Vector2(50,-3)]:
		var point:Vector2=at+shift
		if free_box(Rect2(point-DOT*.5,DOT),g,heads):return point
	return Vector2.INF

static func label(g,anchor:Vector2,width:float)->Vector2:
	var heads:=faces(g)
	var size:=Vector2(width,30)
	var x:=anchor.x
	for off in [-33.,10.,-77.,-118.,56.]:
		for start in [x+28.,x-width-28.,x-.5*width]:
			var pos:=Vector2(clampf(start,12,948-width),clampf(anchor.y+off,52,421))
			if free_box(Rect2(pos,size).grow(2),g,heads):return pos
	return Vector2(clampf(x-width*.5,12,746-width),55)

static func paint(v,g,at:Vector2)->void:
	var pos:=dot(g,at,faces(g))
	if not pos.is_finite():return
	if pos!=at:
		var toward:=Vector2(at.x,pos.y+13.)
		var delta:=pos.direction_to(toward)
		v.draw_line(pos+delta*8,pos+delta*21,v.Hud.GOLD,1.4,true)
	v.prompt_icon(pos,true)
