extends RefCounted

# A paper-channel course can be pinned at one bend. Use the same bank
# sampling as a continuous right-button stroke, plus exact edge checks.
const Course := preload("res://skiff_course.gd")
const Ink := preload("res://glance_ink.gd")
const TIDE := Color("#a8f3d5")
const CLAY := Color("#ffab77")
const SURFACE := Rect2(0,55,960,396)
const KEYS := {KEY_UP:Vector2.UP, KEY_DOWN:Vector2.DOWN, KEY_LEFT:Vector2.LEFT, KEY_RIGHT:Vector2.RIGHT,
	KEY_W:Vector2.UP, KEY_S:Vector2.DOWN, KEY_A:Vector2.LEFT, KEY_D:Vector2.RIGHT}

static var dots:Dictionary={}
var trial := Course.new()
var point := Vector2.INF
var dragging := false
var clear_path := false

func reset() -> void:
	point = Vector2.INF
	dragging = false
	clear_path = false
	trial.clear()

# A very narrow tip of the shoal can fit between two sampled points.
func crosses(bank:PackedVector2Array,a:Vector2,z:Vector2) -> bool:
	var prev := bank[-1]
	for next in bank:
		if Geometry2D.segment_intersects_segment(a,z,prev,next)!=null:return true
		prev = next
	return false

func adjust(b,goal:Vector2,p:Vector2) -> void:
	point = p.clamp(SURFACE.position+Vector2(13,12),SURFACE.end-Vector2(13,13))
	trial.clear()
	trial.trace(b,point,true)
	trial.trace(b,goal,true)
	clear_path = not trial.stopped_at_bank and trial.marks.size()==2 and trial.marks.back().is_equal_approx(goal)
	if clear_path:
		for bank in [b.Reach.shoal,b.Reach.banks]:
			if crosses(bank,b.pos,point) or crosses(bank,point,goal):
				clear_path = false
				break

func start(b) -> void:
	if not clear_path: return
	b.course.clear()
	b.course.marks.assign(trial.marks)
	b.course.pinned = true
	b.aim = b.course.marks.front()
	b.anchored = false
	b.held.clear()
	b.words = ""
	b.atlas.clear()

# Row against the cross-current. Keep the downstream component, check
# the final stroke and hold the hull while turning at the chosen point.
func row(g,b,dt:float) -> void:
	var leg:Vector2 = b.aim-b.pos
	var tangent := leg.normalized()
	var flow:Vector2 = b.Reach.flow(b.pos)
	var cross_flow := flow-tangent*flow.dot(tangent)
	var heading := (tangent*92.-cross_flow).angle()+PI*.5
	b.bearing = rotate_toward(b.bearing,heading,dt*2.8)
	if absf(angle_difference(b.bearing,heading))>.12:return
	if b.oar_time<=0:b.stroke(g,64.)
	elif b.velocity.is_zero_approx():return
	var pace := clampf((b.velocity+flow).dot(tangent),12.,minf(136.,12.+leg.length()*3.))
	var step:Vector2 = b.pos.move_toward(b.aim,pace*dt)
	if not b.Reach.water(step):
		b.brake(g)
		b.words="擦着浅滩了。把水线画得远一些。"
		return
	b.pos = step
	if step==b.aim:
		b.aim = b.course.advance()
		b.velocity = Vector2.ZERO
		b.anchored = not b.aim.is_finite()
	else:
		b.velocity = tangent*maxf(0.,pace-flow.dot(tangent))*exp(-1.32*dt)-cross_flow

func shift(b,k:Key) -> bool:
	if not KEYS.has(k):return false
	if not dragging:
		var origin:Vector2 = point if point.is_finite() else b.atlas.shoal
		adjust(b,b.atlas.target(b,b.atlas.focus),origin+KEYS[k]*24.)
	return true

func pointer(b,e:InputEventMouse,p:Vector2) -> bool:
	if not b.atlas.shoal.is_finite() or b.deck.scale_factor!=1.:return false
	var goal:Vector2 = b.atlas.target(b,b.atlas.focus)
	if e is InputEventMouseMotion and dragging:
		adjust(b,goal,p)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if not e.pressed:
		if not dragging:return false
		dragging = false
		if SURFACE.has_point(p):
			adjust(b,goal,p)
			start(b)
		else:reset()
		return true
	if b.LAND.has_point(p) and clear_path:
		start(b)
		return true
	if not SURFACE.has_point(p):return false
	for i in b.atlas.sites(b):
		if b.atlas.tag(b,i).has_point(p):return false
	dragging = true
	adjust(b,goal,p)
	return true

func trace(v,a:Vector2,z:Vector2,tint:Color) -> void:
	if not dots.has(tint):dots[tint]=Course.stamp(tint,Ink.SHADOW)
	var dot:Texture2D=dots[tint]
	for d in range(14,int(a.distance_to(z))-8,11):
		var p := a.move_toward(z,d)
		v.draw_texture_rect(dot,Rect2(p-Vector2(4,4),Vector2(8,8)),false)

func draw(v,b,goal:Vector2) -> void:
	var hand:Vector2 = point if point.is_finite() else b.atlas.shoal
	var tint := TIDE if clear_path else CLAY
	trace(v,b.pos,hand,tint)
	trace(v,hand,goal,tint)
	Ink.Light.wash(v,hand,Vector2(33,29),0.,Ink.SHADOW)
	v.draw_arc(hand,16. if dragging else 13.,0.,TAU,34,tint,1.6,true)
	if clear_path: Ink.drop(v,hand,tint,7.)
	else:
		for side in [-1.,1.]:
			var cross:=Vector2(5,side*5)
			v.draw_line(hand-cross,hand+cross,tint,2.2,true)
	if trial.stopped_at_bank and not trial.marks.is_empty():
		var last: Vector2=trial.marks.back()
		if last.distance_to(hand)>20: Ink.ring(v,last,CLAY)

func hint() -> String:
	if clear_path: return "水路通了。松手，沿着这道弯划过去。" if dragging else "水路通了。按 E 出发。"
	if not point.is_finite(): return "直走会搁浅。把水上的小圈拖到深水里，绕过心滩。"
	return "这条线还擦着浅滩。把转弯的地方再挪远一点。"
