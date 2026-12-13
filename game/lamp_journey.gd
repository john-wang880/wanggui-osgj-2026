extends RefCounted

# The drag is a request to walk. The rack and the step are separate
# destinations, so stopping halfway leaves the hook in the right place.
enum Leg { NONE, RACK, STEP }
const TABLE := Rect2(430,598,60,46)
const HANDLE := Vector2(431,631)
const TIP := Vector2(479,606)
const LOW := Vector2(506,716)
var leg := Leg.NONE
var origin := Vector2.INF
var pointer := Vector2.ZERO
var lifted := false

func reset() -> void:
	leg = Leg.NONE
	origin = Vector2.INF
	lifted = false

func offered(g) -> bool:
	return not g.world.hook and can_land(g)

func can_land(g) -> bool:
	return g.room == "street" and not g.world.lamp and not g.world.get("landing_in_net",false) and g.glance.available(g) and not g.egret_run.active() and not g.greeting.reply.opened and not g.pocket.edge.opened()

func over_tray(g, at: Vector2) -> bool:
	var world: Vector2 = g.cam+at/g.zoom_factor
	return not g.minimap.fold.covers(g.minimap,at-g.minimap.position) and g.landing.float_box(g).grow(14).has_point(world)

func press(g, e: InputEventMouseButton, at: Vector2) -> bool:
	if e.button_index != MOUSE_BUTTON_LEFT or not e.pressed or not offered(g): return false
	var place: Vector2 = g.cam+at/g.zoom_factor
	if not TABLE.has_point(place) or g.duck_course.at_duck(g,place): return false
	if g.minimap.fold.covers(g.minimap,at-g.minimap.position) or g.scene_walk.target_at(g,place) != "rack": return false
	g.scene_walk.stop()
	g.scene_walk.hover_id = ""
	origin = at
	pointer = at
	return true

# Capture release even if the pointer has crossed the map or the bag.
func drag(g, e: InputEvent) -> bool:
	if not origin.is_finite(): return false
	if not offered(g) or e is InputEventKey and e.pressed:
		reset()
		g.renderer.queue_redraw()
		return e is InputEventKey and KEY_ESCAPE in [e.keycode,e.physical_keycode]
	if not e is InputEventMouse: return false
	pointer = g.renderer.make_input_local(e).position
	if origin.distance_to(pointer) >= 6: lifted = true
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			reset()
		elif e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			if not lifted: g.scene_walk.visit(g,"rack")
			elif over_tray(g,pointer): begin(g)
			else: reset()
	return true

func begin(g) -> void:
	g.scene_walk.stop()
	g.greeting.clear()
	g.chosen_spot = ""
	# Playing with the wooden duck can put the long hook in hand first.
	if g.world.hook:
		g.active = "hook"
		if g.bank_hook.available(g):
			g.bank_hook.enter(g)
		else:
			leg = Leg.STEP
			g.scene_walk.route_to(g,LOW)
		return
	leg = Leg.RACK
	g.scene_walk.spot_id = "rack"
	g.scene_walk.route_to(g,g.local_spots.rack.p)

func arrive(g, walk) -> bool:
	if g.room != "street" or g.world.lamp or g.world.get("landing_in_net",false):
		walk.stop()
		return true
	if leg == Leg.RACK:
		var gap: Vector2 = g.local_spots.rack.p-g.hero
		if gap.length_squared() >= g.REACH_SQUARED: return false
		walk.turn_towards(g,gap)
		g.Story.take_hook(g)
		g.play_foley(g.landing.WOOD)
		g.persist()
		leg = Leg.STEP
		walk.spot_id = ""
		walk.route_to(g,LOW)
		return true
	if g.hero.distance_to(LOW) > 5: return false
	if g.bank_hook.available(g): g.bank_hook.enter(g)
	else: walk.stop()
	return true

func draw(v, g, walk) -> bool:
	var armed := origin.is_finite()
	if not armed and leg == Leg.NONE:
		if walk.hover_id != "rack" or walk.hover_duck or walk.destination.is_finite() or not offered(g): return false
	var rack: Vector2 = g.bank_hook.canvas(g,TIP)
	var lamp: Vector2 = g.bank_hook.canvas(g,g.landing.float_box(g).get_center())
	var ready := lifted and over_tray(g,pointer)
	var visible := Rect2(12,15,936,499).has_point(lamp)
	var gold: Color = v.Hud.GOLD
	if visible:
		var ink: Color = v.Hud.REED if ready else gold
		v.Hud.Light.wash(v,lamp,Vector2(61,34),0,Color(ink,.24))
		v.draw_set_transform(lamp,0,Vector2(1,.61))
		for angle in [0.,PI]:
			v.draw_arc(Vector2.ZERO,30 if ready else 35,angle-.83,angle+.83,21,Color("#182420bd"),4.6,true)
			v.draw_arc(Vector2.ZERO,30 if ready else 35,angle-.83,angle+.83,21,ink,2.,true)
		v.draw_set_transform(Vector2.ZERO)
		if not ready and leg != Leg.STEP:
			for i in range(2,7):
				var t := i/9.
				var p := rack.lerp(lamp,t)+Vector2(14,-18)*sin(PI*t)
				v.Hud.Ink.drop(v,p,Color("#172d2bab"),3.2)
				v.Hud.Ink.drop(v,p,gold,2.1)
	if leg == Leg.STEP:
		if not g.bank_hook.available(g): g.bank_hook.rod(v,g,g.bank_hook.rest(g))
		return true
	v.Hud.Light.wash(v,rack,Vector2(30,24),0,Color("#ffd47565"))
	if lifted: g.bank_hook.paint(v,pointer-Vector2(78,38),pointer)
	if leg == Leg.RACK: return true
	var words := "松手，下木阶" if ready else ("拖向水里的旧灯" if visible else "长钩 · 借用台")
	var box := Rect2(clampf(rack.x+15,15.,801.),clampf(rack.y-40,14.,468.),144,31)
	v.Hud.tag(v,box,ready)
	v.center(box.get_center()+Vector2.DOWN*5,words,15,v.Hud.REED if ready else v.Hud.RICE,true)
	return true
