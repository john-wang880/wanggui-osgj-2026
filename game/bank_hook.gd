extends RefCounted

const Water := preload("res://low_water.gd")
const CENTRE := Vector2(549,696)
const MAGNIFICATION := 8.
const ROD := preload("res://assets/roll_hook.webp")
const GRIP := Vector2(16,343)
const POINT := Vector2(313,36)
const TWIG := Vector2(545,705)
const LEVER := Vector2(-12,-23)
const SHORE := Vector2(539,715)
const BACK := Rect2(22,20,109,32)
var relay:=preload("res://pole_relay.gd").new()
var tap:=preload("res://water_tap.gd").new()
var tip := Vector2.ZERO
var latch := ""
var held := false
var pull := 0.
var sliding := ""
var message := ""

func available(g)->bool:
	return g.screen=="walk" and g.room=="street" and g.Map.WEST_STEPS.has_point(g.hero) and g.world.hook and g.active=="hook" and not g.world.lamp and not g.world.get("landing_in_net",false) and not g.minimap.expanded and not g.handoff.dragging

func hand(g)->Vector2:
	if g.screen=="bank_hook":return Vector2(506,711)
	return g.hero+Vector2(1,-32)

func rest(g)->Vector2:
	return hand(g)+(Vector2(20,-17) if g.screen=="bank_hook" else Vector2(34,-12))

func ring(g)->Vector2:
	var box:Rect2=g.landing.float_box(g)
	return box.position+box.size*Vector2(.932,.73)

func twig(g)->Vector2:
	if g.world.get("landing_branch_free",false):return TWIG+LEVER
	return TWIG+LEVER*pull if latch=="twig" or sliding=="twig" else TWIG

func tray_shift(g)->Vector2:
	if latch=="ring" or sliding=="ring":return (SHORE-ring(g))*pull
	return Vector2.ZERO

func enter(g)->void:
	tap.reset()
	relay.reset()
	g.scene_walk.stop();g.greeting.clear();g.moving=false;g.facing=2
	latch="";sliding="";held=false;pull=0.;message=""
	g.screen="bank_hook"
	g.zoom_factor=MAGNIFICATION
	g.cam=g.camera_target()
	tip=rest(g)

func leave(g)->void:
	tap.reset()
	relay.reset()
	latch="";sliding="";held=false;pull=0.;message=""
	g.screen="walk";g.zoom_factor=.94;g.cam=g.camera_target()
	g.renderer.queue_redraw()

func loosen(g)->void:
	tap.reset()
	relay.reset()
	if latch!="":
		sliding=latch if pull>0. else ""
		message="枝梢弹回去了。" if latch=="twig" else "木托又随水漂开了。"
	latch="";held=false;tip=rest(g)

func tick(g,dt:float)->void:
	if tap.elapsed>=0.:
		tap.tick(g,self,dt)
		return
	if latch=="ring":
		# The point of contact follows the swell even with a still pointer.
		tip=ring(g).lerp(SHORE,pull)
	if sliding!="":
		pull=move_toward(pull,0.,dt*1.9)
		if pull<=0.:sliding=""

func reach(g,point:Vector2)->void:
	var grip:=hand(g)
	var camera: Vector2 = g.cam
	point=point.clamp(camera+Vector2(16,16)/MAGNIFICATION,camera+Vector2(944,472)/MAGNIFICATION)
	tip=grip+(point-grip).limit_length(121)
	if sliding!="":return
	if latch=="":
		if not g.world.get("landing_branch_free",false) and tip.distance_to(TWIG)<5.8:
			latch="twig";tip=TWIG;message="挂住了，往左上拨。"
			g.play_foley(g.landing.WOOD)
		elif tip.distance_to(ring(g))<5.:
			if g.world.get("landing_branch_free",false):
				latch="ring";tip=ring(g);message="钩住了，向左拉回木阶。";g.play_foley(g.landing.METAL)
			else:message="木托动不了。左边的枝叉还卡着。"
		elif tip.distance_to(g.landing.float_box(g).get_center())<7. and message!="碰着玻璃了。侧面还有一只铁环。":
			message="碰着玻璃了。侧面还有一只铁环。";g.play_foley(g.landing.GLASS)
		return
	var from:=TWIG if latch=="twig" else ring(g)
	var span:=LEVER if latch=="twig" else SHORE-from
	pull=clampf((point-from).dot(span)/span.length_squared(),0.,1.)
	tip=from+span*pull
	if pull<.90:return
	if latch=="twig":
		g.landing.free_twig(g);latch="";pull=0.;held=false;tip=rest(g)
		message="枝子松了。再钩住右边的铁环。"
	else:
		if relay.active:g.fact("pole_relay")
		leave(g);g.landing.method="hook";g.landing.land(g)
		g.landing.movement="";g.choices("lamp_detail")

func canvas(g,world_point:Vector2)->Vector2:
	return (world_point-g.cam)*g.zoom_factor

func butt(g,end:Vector2)->Vector2:
	var direction:=hand(g).direction_to(end)
	if direction.is_zero_approx():direction=Vector2.RIGHT
	return end-direction*(maxf(end.distance_to(hand(g))+20.,65.) if g.screen=="bank_hook" else 68.)

func on_rod(g,at:Vector2)->bool:
	var point:Vector2=at/g.zoom_factor+g.cam
	var end:Vector2=tip if g.screen=="bank_hook" else rest(g)
	return Geometry2D.get_closest_point_to_segment(point,butt(g,end),end).distance_to(point)<(3.5 if g.screen=="bank_hook" else maxf(7.,11./g.zoom_factor))

func control(g,e:InputEvent)->bool:
	if g.screen!="bank_hook" and not available(g):return false
	if g.screen=="bank_hook" and relay.input(g,self,e):return true
	if e is InputEventKey:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if g.screen=="walk":
			if k!=KEY_N or not e.pressed or e.echo:return false
			enter(g);return true
		if not e.pressed:return true
		if k in [KEY_N,KEY_ESCAPE,KEY_Q] and not e.echo:leave(g);return true
		if k==KEY_SPACE and not e.echo:loosen(g);return true
		var dir:Vector2={KEY_A:Vector2.LEFT,KEY_LEFT:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_RIGHT:Vector2.RIGHT,KEY_W:Vector2.UP,KEY_UP:Vector2.UP,KEY_S:Vector2.DOWN,KEY_DOWN:Vector2.DOWN}.get(k,Vector2.ZERO)
		if dir!=Vector2.ZERO:
			if tap.elapsed>=0.:return true
			tap.reset()
			held=true;reach(g,tip+dir*3.0)
		return true
	if not e is InputEventMouse:return g.screen=="bank_hook"
	var at:Vector2=g.renderer.make_input_local(e).position
	if g.screen=="walk":
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and on_rod(g,at):
			enter(g);held=true;return true
		return false
	if e is InputEventMouseMotion and held and tap.drifted(at):reach(g,at/g.zoom_factor+g.cam)
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			if BACK.has_point(at):leave(g)
			elif tap.press(g,self,at):return true
			elif sliding=="":
				held=true
				# Pressing the visible fork or ring reaches it directly.
				# A press along the shaft keeps the old grip for dragging.
				var p:Vector2=at/g.zoom_factor+g.cam
				if p.distance_to(TWIG)<5.8 or p.distance_to(ring(g))<5. or not on_rod(g,at):reach(g,p)
				if latch!="":tap.start=at
		elif held:
			if tap.rest(self,at):return true
			reach(g,at/g.zoom_factor+g.cam)
			if g.screen=="bank_hook" and held:loosen(g)
	return true

func rod(v,g,end:Vector2)->void:
	paint(v,canvas(g,butt(g,end)),canvas(g,end))

func paint(v,a:Vector2,b:Vector2)->void:
	var span:=b-a
	var scale_:float=span.length()/GRIP.distance_to(POINT)
	v.draw_set_transform(a,span.angle()-(POINT-GRIP).angle(),Vector2.ONE*scale_)
	v.draw_texture(ROD,-GRIP)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	if g.screen=="bank_hook":
		Water.draw(v,g,self)
	else:
		rod(v,g,rest(g))
