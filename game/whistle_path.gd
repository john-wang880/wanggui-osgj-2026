extends RefCounted

# She walks to where the call ended. Moving after playing the second
# note never drags the destination along behind the player.
const STOP := 39.
var target := Vector2.INF
var steps := PackedVector2Array()

func waiting(g) -> bool:
	var trip = g.mother_walk
	return trip.mode == "waiting" and trip.location == g.room and trip.eligible(g) \
		and g.local_spots.has("mother") and not g.hoop.volley.active(g)

func cancel() -> void:
	target = Vector2.INF
	steps.clear()

func start(g, at: Vector2) -> void:
	if not at.is_finite() or not waiting(g) or not g.Map.on_floor(g.room,at,g.world): return
	cancel()
	if g.mother_walk.foot.distance_to(at) <= STOP:
		g.persist()
		return
	target = at
	g.alert("娘回了两声，往我吹哨的地方走来了。", 2.5)
	g.persist()

func finish(g, arrived: bool) -> void:
	cancel()
	if arrived:
		if g.hero.distance_to(g.mother_walk.foot) < 75:
			g.alert("娘把手伸过来。按 U 牵住她。",2.6)
		else: g.alert("娘停在我刚才吹哨的地方。",2.2)
	else: g.alert("娘过不来。找个能走到的地方再吹。",2.4)
	g.renderer.queue_redraw()
	g.persist()

func step(g, dt: float) -> void:
	var trip = g.mother_walk
	var nav = trip.hand.home_route
	nav.configure(g,"mother")
	if not nav.built:
		steps.clear()
	var gap: float = trip.foot.distance_to(target)
	if gap <= STOP and nav.clear_line(g,trip.foot,target):
		finish(g,true)
		return
	if steps.is_empty():
		if nav.clear_line(g,trip.foot,target):
			steps.append(target)
		else:
			if not nav.built:
				nav.fill_slice(g)
				return
			steps = nav.find_path(g,{"id":g.Mark.ID,"p":target},trip.foot)
			if steps.is_empty():
				finish(g,false)
				return
	var next: Vector2 = trip.foot.move_toward(steps[0], dt*108.)
	if not nav.clear_line(g,trip.foot,next):
		finish(g,false)
		return
	trip.move_foot(g,next)
	if trip.foot==steps[0]: steps.remove_at(0)
	g.renderer.queue_redraw()

func mark(v,g) -> void:
	if not target.is_finite(): return
	var at: Vector2 = (target-g.cam)*g.zoom_factor
	if not Rect2(0,0,960,540).has_point(at): return
	v.draw_set_transform(at,0,Vector2(1.,.36))
	v.draw_arc(Vector2.ZERO,24,0,TAU,32,Color("#172e32c5"),5.,true)
	v.draw_arc(Vector2.ZERO,24,0,TAU,32,Color("#ffdb91"),2.,true)
	v.draw_arc(Vector2.ZERO,31,.4,2.8,16,Color("#ffedbd"),2.,true)
	v.draw_set_transform(Vector2.ZERO)
