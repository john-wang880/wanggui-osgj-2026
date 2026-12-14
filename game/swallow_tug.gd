extends RefCounted

# Angle about the knot, separate from the heavy wooden leaf and the wedge.
const Ink:=preload("res://glance_ink.gd")
const LIMIT:=.88
const STOP:=1.65
const STRIKE:=.16
var age:=STOP
var swing:=0.
var grasp:=0.
var side:=0
const NONE:=2
var pending:=NONE
var duet:=preload("res://ring_answer.gd").new()

func reset()->void:
	stop()
	duet.reset()

func stop()->void:
	pending=NONE
	age=STOP
	swing=0.

func tilting()->bool:
	return age<STOP

func tilt(d)->float:
	var rest:float=-d.angle*.27
	if d.hand=="tail":return rest+swing
	if not tilting():return rest
	# Damped pendulum released from rest. Match hand position at t=0.
	return rest+swing*exp(-2.9*age)*(cos(11.*age)+.264*sin(11.*age))

func knot(d)->Vector2:
	return d.ring()+Vector2(0,19)

func hint(d)->Rect2:
	return Rect2(knot(d)+Vector2(-60,74),Vector2(120,33))

func start(d,p:Vector2)->bool:
	if not d.hand.is_empty():return false
	var angle:=tilt(d)
	var local:Vector2=(p-knot(d)).rotated(-angle)
	if not Rect2(-44,16,88,40).has_point(local) and not Rect2(-18,56,36,22).has_point(local):
		return false
	if age<STRIKE:return true
	age=STOP
	swing=angle+d.angle*.27
	grasp=Vector2.DOWN.angle_to(p-knot(d))-swing
	side=signi(int(local.x))
	d.hand="tail"
	return true

func pull(d,p:Vector2)->void:
	var delta:=p-knot(d)
	if delta.length_squared()<20.:return
	swing=clampf(angle_difference(grasp,Vector2.DOWN.angle_to(delta)),-LIMIT,LIMIT)

func release_tail(g,d)->void:
	if age<STRIKE:return
	pending=side if d.hand=="tail" else 0
	if d.hand!="tail" or absf(swing)<.18:
		swing=-.44*(pending if pending!=0 else duet.gold(g))
	d.hand=""
	age=0.

func tick(g,dt:float)->void:
	var old:=age
	age=minf(age+minf(.20,dt),STOP)
	if old<STRIKE and age>=STRIKE:
		# Only a real strike answers Ma. Losing focus, closing the door
		# view or untying the birds before they swing back cancels it.
		if pending!=NONE:duet.answer(g,g.door_wedge,pending)
		pending=NONE
		g.skipping.bells.chime(.76 if duet.stage==1 and not duet.wrong else .96,-17.+absf(swing)*9.)
		g.play_foley(g.door_wedge.TAP)
	if age==STOP:stop()

func draw(v,g,d,silk)->void:
	var pivot:=knot(d)
	if d.hand=="tail" or tilting():
		var power:float=1. if d.hand=="tail" else maxf(0.,1.-age/.88)
		if power>0.:
			Ink.Light.wash(v,pivot,Vector2(81,77),0,Color(silk.GOLD,.29*power))
		if tilting() and age>=STRIKE:
			var t:float=(age-STRIKE)/.5
			if t<1.:
				for side in [0.,PI]:
					v.draw_arc(d.ring(),31.+27.*t,side-.46,side+.46,18,Color(silk.PALE,1.-t),1.7,true)
	silk.tag(v,g,pivot,1.,tilt(d))
	duet.draw(v,g,d,self)
	if d.hand.is_empty() and not d.wind and not d.shoulder:
		var action:=hint(d)
		Ink.wash(v,action.get_center(),Vector2(87,26),.86)
		Ink.action(v,action,"C","牵燕尾",false,silk.PALE)
