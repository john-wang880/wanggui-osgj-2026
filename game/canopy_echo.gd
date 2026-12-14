extends RefCounted

# Father's two knocks are remembered in the boat seal. Beside the skiff
# they can be played back without opening a second screen.
const Ink:=preload("res://glance_ink.gd")
const ROOF:=Vector2(596,786)
const BOAT:=Rect2(549,752,94,89)
const TAPS:=[preload("res://assets/tea_wood_tap.wav"),preload("res://assets/knock.wav")]
const WORDS:=["敲船篷","再敲一下","听…","借钩下木阶"]
var beat:=0
var age:=0.

func reset()->void:
	beat=0
	age=0.

func available(g,s)->bool:
	if g.room!="street" or g.hero.distance_squared_to(s.GROUND[2])>s.REACH*s.REACH:return false
	# The two knocks can be learned either from the seal or by answering Ma.
	# An unfolded paper, including a riddle on its reverse, retains priority.
	var heard:bool=s.prints.earned(g,2) if s.opened(g) else g.notes.has("ring_answer")
	return heard \
		and not g.mother_walk.afloat() and not g.scene_walk.destination.is_finite() and not g.scene_walk.lamp_trip.origin.is_finite() \
		and g.scene_walk.lamp_trip.can_land(g)

func tag(g)->Rect2:
	var p:Vector2=g.bank_hook.canvas(g,ROOF)+Vector2(47,-20)
	return Rect2(p.clamp(Vector2(12,86),Vector2(791,391)),Vector2(151,40))

func input(g,s,e:InputEvent)->bool:
	var key:bool=e is InputEventKey and e.pressed and not e.echo and KEY_C in [e.keycode,e.physical_keycode]
	var click:bool=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	if not (key or click) or not available(g,s):return false
	if click:
		var at:Vector2=g.renderer.make_input_local(e).position
		if s.opened(g) and s.CARD.has_point(at-s.paper_offset(g)):return false
		if not tag(g).has_point(at) and not BOAT.has_point(g.cam+at/g.zoom_factor):return false
	if beat==3:
		reset()
		g.scene_walk.lamp_trip.begin(g)
	elif beat<2:
		g.play_foley(TAPS[beat])
		beat+=1
		age=0.
	return true

func tick(g,s,dt:float)->void:
	if not available(g,s):reset()
	elif beat==3 or (beat==1 and age>=.84):return
	else:
		age+=minf(.16,dt)
		if beat==2 and age>=.72:
			g.play_foley(g.landing.GLASS)
			beat=3
			age=0.
	g.renderer.queue_redraw()

func draw(v,g)->void:
	var at:Vector2=g.bank_hook.canvas(g,ROOF)
	var lamp:Vector2=g.bank_hook.canvas(g,g.landing.float_box(g).get_center())
	var tint:=Ink.GREEN if beat==3 else Ink.HONEY
	if beat==1 or beat==2:
		var t:=clampf(age/.72,0.,1.)
		for i in 2:
			var r:=t-.21*i
			if r<=0. or r>=1.:continue
			var p:Vector2=at.lerp(lamp,r) if beat==2 else at
			v.draw_set_transform(p,0.,Vector2(1,.62))
			v.draw_arc(Vector2.ZERO,9.+r*33.,0.,TAU,36,Color(Ink.HONEY,1.-r),2.,true)
			v.draw_set_transform(Vector2.ZERO)
			Ink.Light.wash(v,p,Vector2(40,25),0.,Color(Ink.HONEY,.43*(1.-r)))
	if beat==3:
		Ink.ring(v,lamp,tint)
		if not g.world.hook:Ink.Light.wash(v,g.bank_hook.canvas(g,g.scene_walk.lamp_trip.TIP),Vector2(28,24),0.,Color("#ffcd706e"))
	else:
		for i in 2:
			var p:=at+Vector2(14*i-7,0)
			v.draw_circle(p,5.,Color("#112927c6"),true,-1,true)
			Ink.drop(v,p,Ink.GREEN if i<beat else Ink.HONEY,5.)
	var center:=tag(g).get_center()
	Ink.wash(v,center,Vector2(89,29),.92)
	v.draw_arc(center-Vector2(51,0),11,0.,TAU,24,tint,1.2,true)
	v.center(center+Vector2(-51,5),"C",14,tint,true)
	v.center(center+Vector2(13,6),"提钩下木阶" if beat==3 and g.world.hook else WORDS[beat],16,Color("#fff2d5"),true)
