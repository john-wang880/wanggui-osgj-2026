extends "res://wayside_secret.gd"

const Paint := preload("res://tea_moon_art.gd")
const NOTE := "moon_hare"
const SIEVE := Rect2(572,97,95,100)
const FOOT := Vector2(611,440)
const HUB := Vector2(610,258)
const TAKE := Rect2(350,408,260,52)
const RADII := [69.,131.,193.]
# Positions of the three gaps, measured clockwise from the bottom.
const GAPS := [-1.13,1.42,-.62]
const DROP_TIME := .39
const BALL := 14.
const TURN_RATE := 1.87
var stage := 0
var rotation := 0.
var swing := 0.
var speed := 0.
var dropping := 0.
var rest := 0.
var direction := 0
var dragging := false
var last := 0.

func _init() -> void:
	super("east","tea",SIEVE,FOOT,NOTE)

func begin(g) -> void:
	var data:Dictionary=g.wayslip.state(g)
	stage=clampi(int(data.get("bamboo",0)),0,2)
	rotation=wrapf(float(data.get("angle",0.)),-PI,PI)
	release()
	dropping=0.
	g.screen="tea_moon"

func hint(g) -> void:
	if g.room!="tea":g.alert("过桥进铺，往生火的那一头看。")
	else:g.alert("炉子上头挂着什么？走近瞧瞧。")

func keep(g) -> void:
	var data:Dictionary=g.wayslip.state(g).duplicate()
	data["bamboo"]=stage
	data["angle"]=rotation
	g.world["wayside_slips"]=data
	g.persist()

func release() -> void:
	dragging=false
	direction=0
	speed=0.
	swing=0.
	rest=0.

func leave(g) -> void:
	release()
	if not found(g):keep(g)
	g.screen="walk"
	g.focus=0

func offset() -> float:
	return wrapf(rotation+GAPS[stage],-PI,PI)

func space(i:int) -> float:
	return asin(35./RADII[i])

func aligned() -> bool:
	return absf(offset())<=space(stage)-asin((BALL+1.)/RADII[stage])

func touch(g,change:float) -> void:
	if dropping>0. or found(g):return
	rotation=wrapf(rotation+change,-PI,PI)
	swing=clampf(swing+change*.34,-.42,.42)
	rest=0.
	g.renderer.queue_redraw()

func roll(g,d:float) -> void:
	if dropping>0.:
		dropping=minf(DROP_TIME,dropping+d)
		if dropping>=DROP_TIME:
			dropping=0.
			stage+=1
			if stage==GAPS.size():
				g.fact(NOTE)
				if g.folded_note.is_empty():g.folded_note=NOTE
				g.play_foley(preload("res://assets/little_bell.wav"))
			else:g.play_foley(TAP)
			keep(g)
		return
	if direction!=0:touch(g,direction*d*TURN_RATE)
	# The pearl is carried slightly by the moving bamboo, then swings
	# back under gravity. Wait for it to settle before it can pass.
	speed-=swing*95.*d
	speed*=exp(-10.*d)
	swing+=speed*d
	if absf(swing)<.001 and absf(speed)<.01:
		speed=0.
		swing=0.
	if direction!=0 or not aligned() or absf(swing)>.044:
		rest=0.
		return
	rest+=d
	if rest>=.13:
		release()
		rotation=-GAPS[stage]
		dropping=.001
		g.play_foley(preload("res://assets/tea_lid_answer.wav"))

func tick(g,dt:float) -> void:
	if found(g):return
	if not direction and not dropping and not swing and not speed and not aligned():return
	var left:=minf(.2,dt)
	while left>0. and stage<GAPS.size():
		var d:=minf(1./90.,left)
		roll(g,d)
		left-=d
	g.renderer.queue_redraw()

func pearl() -> Vector2:
	var start:float=RADII[stage]-BALL-6.
	var end:float=RADII[stage+1]-BALL-6. if stage<2 else 240.
	var t:=dropping/DROP_TIME
	return HUB+Vector2.DOWN.rotated(swing)*lerpf(start,end,t*t)

func drag(g,p:Vector2) -> void:
	if p.distance_to(HUB)<45.:
		last=INF
		return
	var a:=HUB.angle_to_point(p)
	if is_finite(last):
		var delta:=angle_difference(last,a)
		if absf(delta)<1.6:touch(g,delta)
	last=a

func control(g,e:InputEvent) -> void:
	var done:=found(g)
	if e is InputEventKey and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_ESCAPE,KEY_Q] and e.pressed:leave(g)
		elif done:
			if e.pressed and k in [KEY_E,KEY_ENTER,KEY_TAB,KEY_SPACE]:open_note(g)
		elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D] and not dropping:
			var sign_:=-1 if k in [KEY_LEFT,KEY_A] else 1
			if e.pressed:
				dragging=false
				direction=sign_
				touch(g,sign_*.076)
			elif direction==sign_:direction=0
	elif e is InputEventMouse:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e is InputEventMouseButton:
			if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:leave(g)
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if not e.pressed:
					if dragging:drag(g,p)
					dragging=false
				elif BACK.has_point(p):leave(g)
				elif done:
					if TAKE.has_point(p):open_note(g)
				elif not dropping and p.distance_to(HUB)<=241.:
					direction=0
					dragging=true
					last=HUB.angle_to_point(p) if p.distance_to(HUB)>45. else INF
		elif e is InputEventMouseMotion and dragging:drag(g,p)
