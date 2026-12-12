extends RefCounted

# The two courses share the actual stone flags. The bird cuts across the
# water, while the child must find the bridge or round the corner on foot.
const Paint := preload("res://egret_run_art.gd")
const BELL := preload("res://assets/little_bell.wav")
const SWISH := preload("res://assets/paper_rustle.wav")
const STONES := {
	"乌篷": Vector2(504,751), "花瓮": Vector2(483,665),
	"柳桥": Vector2(741,516), "茶铺": Vector2(1234,453), "家门": Vector2(317,441)
}
const COURSES := {
	"west":["乌篷","花瓮","柳桥","茶铺","柳桥","家门"],
	"east":["茶铺","柳桥","花瓮","乌篷","家门"]
}
const FLIGHT := {"west": 10.2, "east": 7.3}
const ACTION := Rect2(312,465,336,52)
const EXIT := Rect2(20,469,109,44)
const Letter := preload("res://egret_letter.gd")
const AGAIN := Letter.AGAIN
const LEAVE := Letter.LEAVE
enum { IDLE, APPROACH, READY, RUN, SCORE }
var mode := IDLE
var course := ""
var goal := 0
var time := 0.
var tailwind := 0.
var boosted := -1
var breathing := 0.
var frozen := false
var record := false
const HOLD_TIME := .12
var held_code := 0
var held_for := 0.
var pressed_goal := -1
var shadow:=preload("res://egret_shadow.gd").new()
var lengths := PackedFloat32Array()

func grip(code:int) -> void:
	held_code=code
	held_for=0.
	pressed_goal=goal

func drop_hold() -> void:
	held_code=0
	held_for=0.

func following() -> bool:
	return held_code!=0 and held_for>=HOLD_TIME

func active() -> bool: return mode!=IDLE
func stops() -> Array: return COURSES[course]
func place(i:int) -> Vector2: return STONES[stops()[i]]
func limit() -> float: return FLIGHT[course]
func best(g) -> float: return float(g.world.get("egret_run_"+course,0.))
func rising(g) -> bool:
	return mode==RUN and breathing<=0. and boosted!=goal and g.hero.distance_to(place(goal))<=164.

func open(g) -> void:
	var slip=g.wayslip
	var way:String=slip.route(g)
	if g.room!="street" or not slip.available(g) or not slip.opened(g) or slip.stage(g,way)<3:return
	if g.mother_walk.hand.joined(g) or g.hoop.volley.active(g) or g.kite.held(g) or g.chestnuts.carrying(g):
		g.alert("先腾出手，再来跟白鹭跑。",2.)
		return
	g.pocket.edge.close()
	g.scene_walk.hover_id=""
	g.greeting.clear()
	g.minimap.cancel_map_key()
	course=way
	lengths=PackedFloat32Array([0.])
	for i in range(1,stops().size()):
		lengths.append(lengths[-1]+place(i).distance_to(place(i-1)))
	again(g)

func again(g) -> void:
	drop_hold()
	frozen=false
	record=false
	mode=APPROACH
	time=0.
	goal=0
	tailwind=0.
	breathing=0.
	boosted=-1
	g.running=false
	g.scene_walk.stop()
	g.notice_time=0
	g.play_foley(SWISH)
	if g.hero.distance_to(place(0))<=22.:ready(g)
	else:aim(g)
	g.renderer.queue_redraw()

func ready(g) -> void:
	mode=READY
	shadow.start(g,self)
	goal=1
	g.scene_walk.stop()
	g.moving=false
	g.scene_walk.turn_towards(g,place(1)-g.hero)
	g.play_foley(BELL)

func close(g) -> void:
	drop_hold()
	mode=IDLE
	g.running=false
	g.scene_walk.stop()
	g.moving=false
	g.renderer.queue_redraw()

func finish(g) -> void:
	drop_hold()
	mode=SCORE
	g.scene_walk.stop()
	g.moving=false
	record=best(g)<=0. or time<best(g)
	if record:g.world["egret_run_"+course]=time
	shadow.finish(g,self)
	if time<=limit():g.fact(Letter.NOTE)
	g.play_foley(BELL)
	g.persist()

func aim(g) -> void:
	var at:=place(goal)
	g.scene_walk.stop()
	if not g.can_stand(at):
		# A companion can be standing on the paint.
		for i in 8:
			var beside:=at+Vector2.RIGHT.rotated(i*PI*.25)*24.
			if g.can_stand(beside):
				at=beside
				break
	g.scene_walk.route_to(g,at)

func action(g) -> void:
	if rising(g):
		boosted=goal
		tailwind=.94
		g.play_foley(SWISH)
	elif mode==RUN and boosted!=goal and g.scene_walk.destination==place(goal):
		breathing=.55
	if Input.get_vector("walk_w","walk_e","walk_n","walk_s").is_zero_approx() and g.scene_walk.destination!=place(goal):
		aim(g)

func control(g,e:InputEvent) -> void:
	var click:bool=e is InputEventMouseButton
	var key:bool=e is InputEventKey and not e.echo
	if not key and not click:return
	var k:Key=(e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode) if key else KEY_NONE
	var code:int=-e.button_index if click else k
	if not e.pressed:
		if code==held_code:
			var gust:=following() and not frozen and rising(g)
			drop_hold()
			if gust:action(g)
		return
	var p:Vector2=g.renderer.make_input_local(e).position if click else Vector2.INF
	if click and e.button_index!=MOUSE_BUTTON_LEFT and e.button_index!=MOUSE_BUTTON_RIGHT:return
	if k==KEY_ESCAPE or (click and (e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(p))):
		close(g)
		return
	if frozen:
		frozen=false
		return
	if mode==SCORE:
		if k==KEY_TAB or Letter.READ.has_point(p):Letter.turn(g,self)
		elif k==KEY_R or AGAIN.has_point(p):again(g)
		elif k in [KEY_E,KEY_ENTER] or LEAVE.has_point(p):close(g)
		return
	if mode!=APPROACH and shadow.available() and (k==KEY_G or shadow.SWITCH.has_point(p)):
		shadow.toggle(g)
		return
	if k in [KEY_SPACE,KEY_ENTER] or ACTION.has_point(p):
		grip(code)
		action(g)
	elif click:
		var marker:=Paint.marker(g,self)
		var foot:Vector2=g.cam+p/g.zoom_factor
		if p.distance_to(marker)<58 or foot.distance_to(place(goal))<65 or Paint.name_box(g,self).has_point(p):
			grip(code)
			if rising(g):action(g)
			else:aim(g)
		elif g.can_stand(foot):
			drop_hold()
			g.scene_walk.stop()
			g.scene_walk.route_to(g,foot)
	elif k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_LEFT,KEY_RIGHT,KEY_DOWN]:
		drop_hold()

# Advance on the same fixed ticks that move the child. A slow browser,
# an unfocused tab or a pause before the first step cannot spend the race.
func tick(g,dt:float) -> void:
	if frozen or mode==SCORE:return
	if held_code!=0:
		var continuing:=following()
		held_for+=dt
		# On a retry the first flag can be closer than a single long press.
		# Follow the new flag only when the tap becomes a hold.
		if not continuing and following() and goal!=pressed_goal:aim(g)
	if mode==APPROACH:
		if g.hero.distance_to(place(0))<=26.:
			ready(g)
			if following():aim(g)
		return
	if mode==READY:
		if not g.moving:return
		mode=RUN
	time+=dt
	shadow.sample(g,time,dt)
	breathing=maxf(0.,breathing-dt)
	tailwind=maxf(0.,tailwind-dt)
	if g.hero.distance_to(place(goal))>43.:return
	goal+=1
	breathing=0.
	if goal==stops().size():
		finish(g)
	else:
		g.play_foley(BELL)
		if following():aim(g)

func speed() -> float:
	if mode==APPROACH:return 244.
	return 358. if tailwind>0. else 227.

func draw(v,g) -> void: Paint.draw(v,g,self)
