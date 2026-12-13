extends RefCounted

# The near end of the fork lifts in the eddy. A splash can turn it, but
# getting the lamp itself still takes a pole or two people on the net.
const STEP := Vector2(299, 347)
const FORK := Vector2(412, 277)
const REACH := 246.
const RADIUS := 41.
const WATER := Color("#b7ffef")
const GOLD := Color("#ffe5a2")
var aiming := false
var waiting := false
var press := Vector2.INF
var keyboard := false
var elapsed := 0.
var end := STEP
var flight := 1.
var struck := false

func reset() -> void:
	waiting = false
	press = Vector2.INF
	aiming = false
	keyboard = false
	elapsed = 0
	end = STEP
	flight = 1
	struck = false

func available(g) -> bool:
	return g.landing.method == "look" and not g.world.get("landing_branch_free",false) and flight >= 1

func begin(g, by_key: bool) -> void:
	reset()
	aiming = true
	keyboard = by_key
	g.landing.pick = 0
	g.landing.hint = 0
	g.landing.words = ""

func grab(g,at:Vector2)->void:
	begin(g,false)
	press=at

# A tap anywhere in the ripple keeps the water cupped. Only a second
# press or a continuous drag chooses where to throw it.
func point(g,at:Vector2,down:bool)->void:
	if down:
		if not waiting:return
		if at.distance_to(STEP)<46:
			reset()
			return
		waiting=false
		press=Vector2.INF
		aim(at)
	elif not waiting:
		if at.distance_to(press)<13 and at.distance_to(STEP)<46:
			waiting=true
			end=STEP
		else:
			aim(at)
			cast(g)

func aim(at: Vector2) -> void:
	end = STEP + (at - STEP).limit_length(REACH)

func on_fork() -> bool:
	return end.distance_squared_to(FORK) <= RADIUS * RADIUS

func cast(g) -> void:
	if not aiming: return
	aiming = false
	keyboard = false
	if end.distance_to(STEP) < 19:
		g.landing.words = "从桩边的水圈往枝叉划，水珠落在叉口时松手。"
		return
	flight = 0
	struck = on_fork()
	g.play_foley(g.landing.SPLASH)

func tick(g, dt: float) -> void:
	if aiming and keyboard:
		elapsed += minf(dt, .1)
		aim(STEP + STEP.direction_to(FORK) * pingpong(elapsed * 186., REACH))
	if flight >= 1: return
	flight = minf(1, flight + dt / .42)
	if flight < 1: return
	var lamp = g.landing
	if struck:
		lamp.free_twig(g)
		lamp.pick = 2
		lamp.movement = "branch"
		lamp.progress = 0
		lamp.words = "枝梢一抬，回水把它卷到了岸边。木托还差半臂。"
	else:
		lamp.words = "水花只碰到了枝梢前头的水。再远一点。" if end.distance_to(STEP) < STEP.distance_to(FORK) - RADIUS else "水花落偏了。对着浮枝靠岸的叉口再试试。"

func arc(t: float) -> Vector2:
	return STEP.lerp(end,t) - Vector2(0, sin(PI*t)*36.)

func draw(v, g) -> void:
	if not available(g) and flight >= 1: return
	if flight < 1:
		for i in 11:
			var t := maxf(0,flight-i*.026)
			v.draw_circle(arc(t)+Vector2(0,sin(i*2.4)*i*.8),4.6-i*.29,Color(WATER,1.-i*.07),true,-1,true)
		return
	var color := GOLD if aiming and on_fork() else WATER
	v.draw_set_transform(STEP, 0, Vector2(1,.39))
	for i in 2:
		var phase := fmod(g.age*.68 + i*.5,1.)
		v.draw_arc(Vector2.ZERO,15+phase*32,.2,TAU-.31,40,Color(color,1.-phase),2.5,true)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_circle(STEP,5,color,true,-1,true)
	if not aiming:
		var at := STEP + Vector2(21,-13)
		v.draw_polyline(PackedVector2Array([at-Vector2(9,0),at,at+Vector2(-5,8)]),color,2,true)
	if not aiming: return
	for i in range(1,10):
		v.draw_circle(arc(i*.10),2,Color(color,.88),true,-1,true)
	v.draw_arc(FORK,RADIUS,-.63,1.92,28,color,2,true)
	v.draw_arc(FORK,RADIUS,PI-.63,PI+1.92,28,color,2,true)
	v.draw_circle(end,8,Color("#133539"),true,-1,true)
	v.draw_circle(end,6,color,true,-1,true)
