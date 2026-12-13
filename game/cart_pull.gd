extends RefCounted

# Pull the red loop along the L-shaped marks that the wheels have left.
# While the hand is down the last secured stop is still the save point.
const Ink:=preload("res://glance_ink.gd")
const Cart:=preload("res://measure_cart_art.gd")
const ID:="measure_cart"
const HANDLE:=Cart.GRIP+Vector2(0,24)
var held:=false
var rolling_back:=false
var moved:=false
var seated:=false
var origin:=Vector2.ZERO
var goal:=Vector2.ZERO
var elbow:=Vector2.ZERO
var grasp:=Vector2.ZERO
var time_at_turn:=0.
var down_at:=Vector2.ZERO
var aim_time:=0.

static func grip(g)->Vector2:
	return g.Loft.cart(g.world).get_center()+HANDLE

static func hit(g,p:Vector2)->bool:
	var center:Vector2=g.Loft.cart(g.world).get_center()
	return Rect2(center-Vector2(98,54),Vector2(196,70)).has_point(p)

func take(g,p:Vector2)->void:
	g.chosen_spot=ID
	g.Loft.move_cart(g)
	if g.screen!="roll_cart":return
	held=true
	moved=false
	seated=false
	grasp=p
	down_at=(p-g.cam)*g.zoom_factor
	aim_time=0.
	var parked:bool=g.world.get("measure_parked",false)
	origin=grip(g)
	goal=(g.Loft.ACROSS if parked else g.Loft.PARKED).get_center()+HANDLE
	elbow=Vector2(g.Loft.ACROSS.get_center().x,g.Loft.PARKED.get_center().y)+HANDLE
	time_at_turn=1.-g.Loft.TURN if parked else g.Loft.TURN

func follow(g,screen:Vector2)->void:
	if not moved and screen.distance_to(down_at)<6.:return
	var p:Vector2=g.cam+screen/g.zoom_factor
	moved=true
	var hand:=origin+(p-grasp)
	var along:=Geometry2D.get_closest_point_to_segment(hand,origin,elbow)
	var across:=Geometry2D.get_closest_point_to_segment(hand,elbow,goal)
	var t:float
	if across.distance_squared_to(hand)<along.distance_squared_to(hand):
		t=lerpf(time_at_turn,1.,elbow.distance_to(across)/elbow.distance_to(goal))
	else:
		t=time_at_turn*origin.distance_to(along)/origin.distance_to(elbow)
	seated=hand.distance_to(goal)<29. or p.distance_to(goal)<29.
	aim_time=g.Loft.SECONDS*(1. if seated else t)

func guide(g,dt:float)->void:
	# Leave enough room for the wheels AND the player's feet at both ends.
	# A stationary finger is a tap even while the frame is settling.
	var middle:float=(origin.y+goal.y)*.5-270./g.zoom_factor-26.
	var y:float=lerpf(g.cam.y,middle,1.-exp(-dt*12))
	if absf(y-middle)<.08:y=middle
	if y!=g.cam.y:
		g.cam.y=y
		g.renderer.queue_redraw()
	g.roll_time=move_toward(g.roll_time,aim_time,dt*4.2)
	g.Loft.follow_wheels(g)

func let_go(g,abort:bool)->void:
	if not held:return
	held=false
	rolling_back=abort or (moved and not seated)
	if not rolling_back and seated:g.Loft.advance(g,0.)
	g.renderer.queue_redraw()

func rewind(g,dt:float)->void:
	g.roll_time=move_toward(g.roll_time,0.,dt*2.6)
	g.Loft.follow_wheels(g)
	if g.roll_time==0:
		rolling_back=false
		g.screen="walk"
		if moved:g.alert("木轮滑回原来的浅槽里。",1.7)

func control(g,e:InputEvent)->bool:
	if not held:return false
	if e is InputEventKey and e.pressed:
		let_go(g,true)
		return true
	if not e is InputEventMouse:return false
	follow(g,g.renderer.make_input_local(e).position)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:let_go(g,true)
		elif e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:let_go(g,false)
	return true

func draw(v,g)->void:
	var a:Vector2=(origin-g.cam)*g.zoom_factor
	var b:Vector2=(elbow-g.cam)*g.zoom_factor
	var c:Vector2=(goal-g.cam)*g.zoom_factor
	var tint:=Ink.GREEN if seated else Ink.HONEY
	Ink.trail(v,a,b,seated)
	Ink.trail(v,b,c,seated)
	v.draw_arc(b,6,0,TAU,24,Ink.SHADOW,4,true)
	v.draw_arc(b,6,0,TAU,24,tint,2,true)
	v.draw_arc(c,17,0,TAU,32,Ink.SHADOW,4,true)
	v.draw_arc(c,17,0,TAU,32,tint,2,true)
	var words:="往右，再往上" if origin.x<goal.x else "往下，再往左"
	var tip:=(c+Vector2(-110,-44) if c.x>280 else c+Vector2(108,-55)).clamp(Vector2(120,34),Vector2(841,505))
	Ink.wash(v,tip,Vector2(117,29))
	v.center(tip+Vector2(0,6),"松手落槽" if seated else words,17,tint,true)
