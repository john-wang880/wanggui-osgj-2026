extends RefCounted

const PICTURE := Rect2(726,170,194,103)
var pressed := false
var dragging := false
var start := Vector2.ZERO
var finger := Vector2.ZERO

static func invitation(g) -> bool:
	return g.screen=="talk" and g.room=="home" and g.source=="mother" and g.speaker=="阿芸" \
			and g.last_action=="asktime" and g.lines.size()==1 and g.lines[0].begins_with("门") \
			and not g.world.get("rescued",false) and g.wayslip.stage(g,"west")<3

func cancel() -> void:
	pressed=false
	dragging=false

func begin(s,g,at:Vector2) -> void:
	s.compare(g)
	pressed=true
	dragging=false
	start=at
	finger=at

func control(s,g,e: InputEvent) -> bool:
	if not pressed: return false
	if g.screen!="wayside_look":
		cancel()
		return false
	if e is InputEventKey and e.pressed:
		cancel()
		return false
	if not e is InputEventMouse: return false
	finger=g.renderer.make_input_local(e).position
	if e is InputEventMouseMotion:
		if finger.distance_to(start)>7: dragging=true
		if dragging: s.selected=s.hit(g,finger)
		return true
	if not e is InputEventMouseButton: return true
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
		cancel()
		g.screen="walk"
	elif not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var dropped := dragging or finger.distance_to(start)>7.
		cancel()
		if dropped: drop(s,g,s.hit(g,finger))
	return true

func drop(s,g,id:int) -> void:
	g.screen="walk"
	if id<0 or not Rect2(0,0,960,540).has_point(finger):
		g.alert("再找找画上那一处。",1.6)
		return
	if id!=s.current(g):
		g.alert("这是"+s.NAMES[id]+"，跟画里不一样。",2.)
		return
	approach(s,g,id)

# All three inputs (drag, tap and key) must cover the same last stretch.
func approach(s,g,id:int,revisit:=false)->void:
	g.screen="walk"
	var foot:Vector2=s.GROUND[id]
	if g.hero.distance_to(foot)<=s.REACH:
		if revisit:g.alert("就在这儿。"+s.NAMES[id]+"。",1.8)
		else:s.identify(g,id)
		return
	# A doorway or a stove can be behind a counter. Route to a real patch
	# of ground on this bank, and recheck distance on arrival.
	var near:=foot.direction_to(g.hero)
	for radius in [38.,65.,91.]:
		for n in [0,1,-1,2,-2,3,-3,4]:
			var aim:Vector2=foot+near.rotated(n*PI*.25)*radius
			if not g.can_stand(aim):continue
			g.scene_walk.stop()
			g.scene_walk.slip_site=id
			g.scene_walk.slip_return=revisit
			g.scene_walk.route_to(g,aim)
			return
	g.alert("隔着水，再换个地方看。",2.)

static func reaching(g,walk) -> bool:
	var id: int=walk.slip_site
	var s=g.wayslip
	if id<0: return false
	var returning:bool=walk.slip_return
	var valid:bool=s.prints.earned(g,id) if returning else s.current(g)==id
	if not s.available(g) or not s.opened(g) or not valid or g.room!=s.ROOMS[id]:
		walk.stop()
		return true
	if g.hero.distance_to(s.GROUND[id])>s.REACH:return false
	walk.stop()
	walk.turn_towards(g,s.LOOK[id].get_center()-g.hero)
	if returning:g.alert("走回了"+s.NAMES[id]+"。",2.)
	else:s.identify(g,id)
	return true
