extends RefCounted

const WOOD:=preload("res://assets/netting_needle.webp")
const HOME:=Vector2(816,572)
const NET:=Rect2(161,572,177,136)
const PEG:=Vector2(322,621)
const REACH:=72.0
const LIFT_SPEED:=50.0

static func state(g)->String:return g.world.get("net_needle","water")

static func position(g)->Vector2:
	var p:Vector2=g.world.get("needle_pool",HOME)
	return p+Vector2(6*sin(g.age*.44),2.6*cos(g.age*.61))

static func within_reach(g)->bool:
	return state(g)=="water" and g.punt.aboard(g) and g.hero.distance_squared_to(position(g))<REACH*REACH

static func hit(g,p:Vector2)->bool:
	return state(g)=="water" and Rect2(position(g)-Vector2(37,18),Vector2(74,36)).has_point(p)

static func try_lift(g)->void:
	if not within_reach(g):return
	if g.punt.velocity.length()>LIFT_SPEED:
		var prev:=position(g)
		var dir:Vector2=g.punt.velocity.normalized()
		var next:Vector2=(prev+dir*87).clamp(Vector2(484,545),Vector2(1040,600))
		if next.distance_to(prev)<43:next.x=clampf(prev.x+(-77 if prev.x>750 else 77),484,1040)
		g.world["needle_pool"]=next
		g.punt.touch_message="排头的浪把它推开了。离近一点，把篙插稳再伸手。"
		g.play_foley(g.punt.SPLASH)
	else:
		g.world["net_needle"]="carried";g.world.erase("needle_pool")
		g.punt.touch_message="是把朱线网梭。先搁进行囊，南堤有张晒开的网。"
		g.play_foley(g.punt.TIE)
	g.punt.message_time=4.2;g.scene_view.effects.queue_redraw();g.persist()

static func hang_up(g)->void:
	if state(g)!="carried":return
	g.world["net_needle"]="returned"
	if g.active=="shuttle":g.active="hands"
	g.fact("needle_home");g.play_foley(g.punt.TIE);g.notice_time=0
	g.say("阿澄","网架这根木钉磨得发亮。把梭子挂在这儿，晒网的人伸手就摸得到。")
	g.scene_view.effects.queue_redraw();g.persist()

static func draw(v,g)->void:
	if g.notes.has("mended_net"):
		var stitch:=PackedVector2Array([Vector2(257,637),Vector2(264,649),Vector2(271,636)])
		v.draw_polyline(stitch,Color("#a64330"),2.8,true)
	var status:=state(g)
	if status=="carried":return
	var at:=PEG if status=="returned" else position(g)
	var angle:=-.27+sin(g.age*.6)*.065 if status=="water" else 1.13
	v.draw_set_transform(at,angle,Vector2.ONE)
	var box:=Rect2(-25,-5,50,10)
	if status=="water":
		v.draw_arc(Vector2(1,3),26,1.02,2.13,13,Color("#b8d4c150"),1.3,true)
		v.draw_texture_rect(WOOD,Rect2(box.position+Vector2(0,3),box.size),false,Color("#53695770"))
	v.draw_texture_rect(WOOD,box,false)
	v.draw_set_transform(Vector2.ZERO)
