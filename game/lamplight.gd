extends RefCounted

# The copper ring is on the right of the painted board. Only the ring
# needs to reach the pile. A slow tow leaves the wake behind the board.
const POST := Vector2(755,427)
const BERTH := POST-Vector2(65,-7)
const WINDOW := Vector2(778,132)
const INVITE := Rect2(526,472,321,57)
const Ink := preload("res://glance_ink.gd")
var dragging := false
var pulling := false
var hold := Vector2.ZERO
var target := Vector2.ZERO
var position := Vector2.ZERO
var speed := Vector2.ZERO
var settled := false
var answering := -1.
var hovering := false
var fresh := false
var elapsed := 0.

func release() -> void:
	dragging=false
	pulling=false
	hovering=false

func reset() -> void:
	release()
	position=Vector2.ZERO
	speed=Vector2.ZERO
	settled=false
	answering=-1.
	elapsed=0.

func open(g) -> void:
	# A title gesture may never replace an existing save or claim a sighting.
	reset()
	if not g.known_save.is_empty():
		g.begin(false)
		return
	g.begin(true,true)
	g.home_window.open(g)
	g.home_window.words="笃、笃。刚才碰到木桩的，是什么？"

func on_lamp(lamp,p:Vector2) -> bool:
	return ((p-lamp.float_at()+Vector2(0,26))/Vector2(79,47)).length_squared()<1.

# The hand can put either the ring or the lamp itself against the post.
# Use the same reach for preview and release, even before the wake catches up.
func reaches(board:Vector2) -> bool:
	return board.distance_to(BERTH)<34. or (board-hold).distance_to(POST)<40.

func aligned() -> bool:
	return dragging and reaches(target)

func control(g,lamp,event:InputEvent) -> bool:
	if event is InputEventKey:
		if event.keycode!=KEY_L:return false
		if not event.pressed:pulling=false
		elif not event.echo and not dragging:
			if answering>.65:open(g)
			elif not settled:
				lamp.splash(g,lamp.float_at())
				pulling=true
				target=BERTH
		return true
	if not event is InputEventMouse:return false
	var p:Vector2=g.renderer.make_input_local(event).position
	if event is InputEventMouseMotion:
		hovering=on_lamp(lamp,p)
		if dragging:target=p+hold
		return dragging
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return false
	if not event.pressed:
		if not dragging:return false
		dragging=false
		if reaches(p+hold):
			settled=true
		return true
	if settled:
		if answering>.65 and (p.distance_to(WINDOW)<43. or INVITE.has_point(p) or on_lamp(lamp,p)):
			open(g)
			return true
	elif on_lamp(lamp,p):
		pulling=false
		dragging=true
		target=lamp.float_at()
		hold=target-p
		lamp.splash(g,lamp.float_at())
		return true
	return false

func tick(g,lamp,dt:float) -> void:
	elapsed+=dt
	fresh=g.known_save.is_empty()
	if answering>=0.:
		var previous:=answering
		answering+=dt
		if previous<.39 and answering>=.39:
			g.play_foley(preload("res://assets/knock.wav"))
			lamp.ripple=0.
		return
	if not dragging and not pulling and not settled and position==Vector2.ZERO:return
	var home:Vector2=lamp.idle_at()
	if position==Vector2.ZERO:position=home
	var dest:=BERTH if settled or pulling or aligned() else (target.clamp(Vector2(474,279),Vector2(BERTH.x,451)) if dragging else home)
	var rate:=13. if dragging or settled else 4.6
	# Critically damped movement, independent of the browser's frame rate.
	var gap:=position-dest
	var change:=speed+rate*gap
	var decay:=exp(-rate*dt)
	position=dest+(gap+dt*change)*decay
	speed=(speed-rate*dt*change)*decay
	if pulling and position.distance_to(BERTH)<12.:settled=true
	if settled and position.distance_to(BERTH)<3.:
		position=BERTH
		speed=Vector2.ZERO
		answering=0.
		release()
		g.play_foley(preload("res://assets/knock.wav"))
		lamp.touch=POST
		lamp.ripple=0.
	elif not dragging and not pulling and not settled and position.distance_to(home)<3.:
		position=Vector2.ZERO
		speed=Vector2.ZERO

func draw(lamp) -> void:
	var active:=dragging or pulling or hovering or settled
	if not active and elapsed<2.8:return
	var alpha:=1. if active else smoothstep(2.8,4.,elapsed)*.84
	var tint:=Ink.HONEY if active else Color("#d5e9db")
	var caption:="拖灯靠桩　·　或按住 L"
	if answering>=0.:
		var glow:=smoothstep(.35,1.25,answering)
		lamp.halo(lamp,WINDOW,Vector2(150,162),glow*(.53+.10*sin(answering*2.)))
		lamp.halo(lamp,WINDOW,Vector2(36,60),glow*.75)
		for i in 12:
			var p:=Vector2(WINDOW.x+sin(i*4.3+lamp.age)*7.,225+i*7)
			var span:=Vector2(3.+cos(i*6.7+lamp.age*2.3)*2.5,0.)
			lamp.draw_line(p-span,p+span,Color(Ink.HONEY,glow*(.48-i*.025)),1.4,true)
		if answering<.65:caption="笃。" if answering<.39 else "笃、笃。"
		else:caption="L　推开后窗" if fresh else "L　续上次的脚步"
	elif aligned() or settled:
		var breath:=.5+.5*cos(elapsed*4.)
		lamp.halo(lamp,POST,Vector2(85,66),.66+.19*breath)
		lamp.ring(POST,13.,.96,Ink.HONEY)
		lamp.ring(POST,22.+4.*breath,.58,Ink.HONEY)
		caption="松手，听一听。" if dragging else "……"
	elif active:
		lamp.ring(POST,12.+15.*fposmod(elapsed,1.),.76,Ink.HONEY)
		lamp.halo(lamp,POST,Vector2(46,32),.76)
		caption="把铜环搭在发亮的桩边" if not pulling else "再靠近一点……"
	var at:=INVITE.get_center()
	Ink.wash(lamp,at,Vector2(179,39),alpha*.90)
	lamp.draw_string(lamp.get_parent().SERIF,at+Vector2(-160,6),caption,HORIZONTAL_ALIGNMENT_CENTER,320,17,Color(tint,alpha))
