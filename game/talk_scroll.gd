extends RefCounted

const GOLD := Color("#ffe8a6")
const REED := Color("#c3b47f")
const SHADE := Color("#152d2c")
const Halo := preload("res://room_light.gd")
var dragging := false
var grab := 0.
var hover := false

func cancel() -> void:
	dragging=false
	hover=false

func track(g,panel:Rect2) -> Rect2:
	var talk=g.Conversation
	return Rect2(panel.end.x-28,panel.position.y+117,28,talk.ROWS*talk.PITCH)

func bead(g,rail:Rect2) -> Vector2:
	var last:int=g.talk_lists[g.talk_group].size()-g.Conversation.ROWS
	var place:=float(g.talk_first)/maxi(1,last)
	return Vector2(rail.get_center().x,lerpf(rail.position.y+36.,rail.end.y-36.,place))

func scroll_to(g,first:int) -> void:
	var ids:Array=g.talk_lists[g.talk_group]
	var inside:int=ids.find(g.focus)-g.talk_first
	g.talk_first=clampi(first,0,ids.size()-g.Conversation.ROWS)
	g.focus=ids[g.talk_first+clampi(inside,0,g.Conversation.ROWS-1)]

func slide(g,rail:Rect2,y:float) -> void:
	var fraction:=inverse_lerp(rail.position.y+36.,rail.end.y-36.,y-grab)
	var last:int=g.talk_lists[g.talk_group].size()-g.Conversation.ROWS
	scroll_to(g,roundi(fraction*last))

func control(g,e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed:cancel()
	if not e is InputEventMouse or g.talk_lists.is_empty():return false
	var person:Dictionary=g.Conversation.partner(g)
	if person.is_empty() or g.talk_lists[g.talk_group].size()<=g.Conversation.ROWS:
		cancel()
		return false
	var panel:Rect2=g.Conversation.box(g,person)
	var rail:=track(g,panel)
	var p:Vector2=g.renderer.make_input_local(e).position
	var over:=rail.has_point(p)
	if hover!=over:
		hover=over
		g.renderer.queue_redraw()
	if e is InputEventMouseMotion:
		if dragging:slide(g,rail,p.y)
		return dragging or over
	if not e is InputEventMouseButton:return false
	if e.button_index!=MOUSE_BUTTON_LEFT:return dragging
	if not e.pressed:
		if not dragging:return false
		slide(g,rail,p.y)
		dragging=false
		return true
	if not over:return false
	if p.y<rail.position.y+22:scroll_to(g,g.talk_first-1)
	elif p.y>rail.end.y-22:scroll_to(g,g.talk_first+1)
	else:
		dragging=true
		grab=p.y-bead(g,rail).y
		if absf(grab)>17.:
			grab=0.
			slide(g,rail,p.y)
	return true

func paint(v,g,panel:Rect2) -> void:
	var rail:=track(g,panel)
	var at:=bead(g,rail)
	var x:=at.x
	var a:=Vector2(x,rail.position.y+23)
	var b:=Vector2(x,rail.end.y-23)
	var active:=dragging or hover
	var color:=GOLD if active else REED
	v.draw_line(a,b,Color("#bcbea575"),1,true)
	v.draw_line(a,at,Color("#ebc383bc"),1.4,true)
	for i in 2:
		var side:=1. if i==0 else -1.
		var tip:Vector2=(a if i==0 else b)-Vector2(0,side*15)
		var enable:bool=g.talk_first>0 if i==0 else g.talk_first+g.Conversation.ROWS<g.talk_lists[g.talk_group].size()
		var ink:=color if enable else Color("#829c9159")
		v.draw_polyline(PackedVector2Array([tip+Vector2(-6,side*6),tip,tip+Vector2(6,side*6)]),ink,1.6,true)
		v.draw_circle(tip+Vector2(0,side*8),1.6,ink,true,-1,true)
	Halo.wash(v,at,Vector2(19,34),0.,Color("#ffcb634a" if active else "#ffcb6327"))
	# A tapered willow blade, its centre vein follows the stem.
	var blade:=PackedVector2Array([at+Vector2(2,-16),at+Vector2(5,-7),at+Vector2(5,1),at+Vector2(2,8),at+Vector2(-3,16),at+Vector2(-5,6),at+Vector2(-5,-2),at+Vector2(-3,-9)])
	v.draw_colored_polygon(blade,color)
	v.draw_polyline(PackedVector2Array([at+Vector2(2,-12),at+Vector2(0,1),at+Vector2(-3,13)]),SHADE,1.35,true)
