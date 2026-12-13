extends RefCounted

const TURN:=.55
const SECONDS:=1.55
const FLOOR := Rect2(92,345,1352,412)
const LEFT_RACK := Rect2(186,404,479,201)
const RIGHT_RACK := Rect2(858,404,486,202)
const ACROSS := Rect2(664,487,196,49)
const PARKED := Rect2(515,674,196,49)
const RACKS := [LEFT_RACK,RIGHT_RACK]
const FRONT_STAIR := Vector2(204,340)
const BACK_STAIR := Vector2(140,739)
const WINDOW := Vector2(766,345)

static func cart(world:Dictionary)->Rect2:
	return PARKED if world.get("measure_parked",false) else ACROSS

static func allows(p:Vector2,world:Dictionary)->bool:
	return FLOOR.has_point(p) and not LEFT_RACK.has_point(p) and not RIGHT_RACK.has_point(p) and not cart(world).has_point(p)

static func spots(world:Dictionary)->Array:
	var handle:=cart(world).get_center()
	return [["down_front",112,702,"下坊前梯"],["down_back",1424,688,"下南埠后梯"],
		["measure_cart",handle.x,handle.y,"带轮量布案"],["loft_window",WINDOW.x,WINDOW.y,"推开临街窗"]]

static func move_cart(g)->void:
	var parking:=not bool(g.world.get("measure_parked",false))
	var end:Rect2=PARKED if parking else ACROSS
	if end.grow(4).has_point(g.hero) or (g.walking_with_father() and end.grow(4).has_point(g.follow_foot)):
		g.alert("那头还有人，等让出地方再挪。");return
	g.persist()
	g.roll_offset=g.hero-cart(g.world).get_center()
	g.roll_time=0;g.screen="roll_cart";g.moving=false
	g.play_foley(preload("res://assets/step_wood.wav"))

# The table follows the wear marks. Its length fits the centre aisle before it
# turns left into the front bay. Keep a committed save at the last resting stop.
static func roll_center(g)->Vector2:
	var t:=clampf(g.roll_time/SECONDS,0,1)
	if g.world.get("measure_parked",false):t=1.0-t
	var elbow:=Vector2(ACROSS.get_center().x,PARKED.get_center().y)
	if t<=TURN:return ACROSS.get_center().lerp(elbow,smoothstep(0,TURN,t))
	return elbow.lerp(PARKED.get_center(),smoothstep(TURN,1,t))

static func follow_wheels(g)->void:
	var center:=roll_center(g)
	var foot:Vector2=center+g.roll_offset
	foot.y=clampf(foot.y,FLOOR.position.y+2,FLOOR.end.y-2)
	var delta:Vector2=foot-g.hero
	if delta.length_squared()>.001:
		g.facing=(2 if delta.x>0 else 1) if absf(delta.x)>absf(delta.y) else (0 if delta.y>0 else 3)
		g.walk_time+=delta.length()/135
		g.hero=foot;g.previous_hero=foot;g.follow_step()

static func advance(g,dt:float)->void:
	g.roll_time+=dt
	follow_wheels(g)
	if g.roll_time<SECONDS:return
	var parking:=not bool(g.world.get("measure_parked",false))
	g.world["measure_parked"]=parking
	g.local_spots.measure_cart.p=cart(g.world).get_center()
	if g.walking_with_father() and cart(g.world).has_point(g.follow_foot):g.reset_companion(g.hero)
	g.screen="walk"
	g.alert("木轮落进浅槽。两张布案中间，空出一条直通窗边的路。" if parking else "把案子推回两桌之间。从靠墙的走道也能到窗边。",4)
	g.persist()

static func open_window(g)->void:
	g.screen="loft_window";g.moving=false
	g.loft_pane.choice=0
	g.loft_pane.settle(g,0)
	g.fact("loft_view");g.persist()

static func window_caption(g)->String:
	if g.loft_look==1:return "南埠的石级一直伸到芦湾路口。楼廊另一头的梯子，正落在这段石岸边。"
	var cloth:="两只白燕朝着街心。" if g.world.get("dyeturn",false) else "蓝布朝上的是浅色缝边。"
	match g.Dye.veil(g):
		"side":return cloth+"小满的浅纱垂在布边，风从两块布之间穿过去。"
		"table":return cloth+"前杆空了，样桌上铺着一方浅纱。"
		_:return cloth+"前杆上的浅纱正好遮住中间一截。"
