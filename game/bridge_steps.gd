extends Node2D

const Heel:=preload("res://heel_trail.gd")
const Light:=preload("res://room_light.gd")
const Ink:=preload("res://glance_ink.gd")
const KEY:="steps_with_ma"
const FOURTH:="四。以前数到这儿，你就肯松手了。"
const NOTE:="four_slabs"
const EAST:=[Vector2(739,502),Vector2(792,532),Vector2(838,502),Vector2(890,532)]
const WEST:=[Vector2(789,502),Vector2(740,532),Vector2(690,502),Vector2(638,532)]
const RETURN_LINES:=[
	"第一块，咱俩一起迈。",
	"才走了一块。第二块，你领着娘。",
	"数到二了。来，第三块。",
	"还差第四块。手给娘。"
]
const CUES:=["牵着娘，照着脚印数桥板。","一。","一、二。","一、二、三……"]

static func on_bridge(g)->bool:
	return g.room=="street" and Rect2(541,461,435,114).has_point(g.hero)

static func available(g)->bool:
	return on_bridge(g) and g.screen=="walk" and g.mother_walk.hand.joined(g) \
		and g.notes.has("hand_bridge") and not g.notes.has(NOTE) and not g.minimap.expanded \
		and not g.hold

static func begin(g)->void:
	if not g.world.has(KEY):
		g.world[KEY]={"west":g.hero.x>755.,"count":0}

static func number(g)->int:
	return clampi(int(g.world.get(KEY,{}).get("count",0)),0,3)

static func trail(g)->Array:
	return WEST if g.world.get(KEY,{}).get("west",g.hero.x>755.) else EAST

static func can_pace(g)->bool:
	if not available(g) or g.kite.held(g) or not g.scene_walk.pin_id.is_empty():return false
	if g.greeting.reply.opened or g.pocket.edge.opened() or g.handoff.dragging:return false
	if g.StoneSong.cue(g)!=g.StoneSong.OFF or g.testimony.Walk.ready(g,g.closest().get("id","")):return false
	return g.handoff.suggestion(g).is_empty()

static func together(g)->bool:
	return on_bridge(g) and g.notes.has(NOTE) and g.mother_walk.hand.joined(g) \
		and g.local_spots.has("mother") and g.local_spots.has("bridge")

static func lead(g)->bool:
	return g.chosen_spot.is_empty() and g.guide_target.is_empty() and can_pace(g)

static func counter(v,g,hot:bool)->void:
	var n:=number(g)
	var gold:=Ink.HONEY
	var ink:=Color("#153231")
	# Four small soles sit on the curve of the bridge. Only the next one
	# catches light, so the count stays legible against the silver paving.
	for i in 4:
		var p:=Vector2(161+i*31,506+absf(i-1.5)*4.)
		var tint:=gold if i<=n else Color("#b6e5d784")
		if i==n:
			Light.wash(v,p,Vector2(28,21),0.,Color("#ffc864bd" if hot else "#ffc86474"))
			v.draw_circle(p,12.,gold if hot else ink,true,-1,true)
			v.draw_arc(p,12.,.15,TAU-.15,30,gold,1.35,true)
			Ink.drop(v,p-Vector2(0,17),gold,3.5)
		if i<=n:
			var color:=ink if hot and i==n else gold
			v.draw_set_transform(p,-.42 if i%2==0 else -.1,Vector2.ONE)
			v.draw_colored_polygon(PackedVector2Array([Vector2(-1,-3),Vector2(4,-4),Vector2(7,-3),Vector2(8,0),Vector2(7,3),Vector2(4,4),Vector2(-1,2)]),color)
			v.draw_colored_polygon(PackedVector2Array([Vector2(-3,-3),Vector2(-3,2),Vector2(-6,3),Vector2(-8,2),Vector2(-8,-2),Vector2(-6,-3)]),color)
			v.draw_set_transform(Vector2.ZERO)
		else:Ink.drop(v,p,tint,4.)
		if i<3:
			var rest:=Vector2(p.x+31,506+absf(i-.5)*4.)
			v.draw_line(p.lerp(rest,.42),p.lerp(rest,.58),tint,1.3,true)

static func cue(g)->String:
	var line:String=CUES[number(g)]
	if g.kite.held(g):return line+"　点鞋印迈步"
	return line+"　空格 · 迈一步" if can_pace(g) else line

static func pace(g)->void:
	if not can_pace(g):return
	g.scene_walk.route_to(g,trail(g)[number(g)])

static func target(g,where:Vector2)->Vector2:
	if not available(g):return Vector2.INF
	var next:Vector2=trail(g)[number(g)]
	return next if ((where-next)/Vector2(27,20)).length_squared()<=1. else Vector2.INF

static func step(g)->void:
	if not available(g):return
	begin(g)
	var n:=number(g)
	var at:Vector2=trail(g)[n]
	if ((g.hero-at)/Vector2(19,13)).length_squared()>1.:return
	if g.mother_walk.foot.distance_to(g.hero)>59.:return
	if g.greeting.by_hand and g.greeting.words in RETURN_LINES:g.greeting.clear()
	g.world[KEY].count=n+1
	g.steps.play()
	g.step_distance=0.
	if n+1==EAST.size():
		g.fact(NOTE)
		g.greeting.hand_words(g,FOURTH)
		g.greeting.left=6.
	g.renderer.queue_redraw()
	g.persist()

# These prints share the bridge's coordinates, below both walkers. The
# camera moves their parent. Rebuild the ink only on a new footfall.
var signed_step:=0

func sync(g)->void:
	var pose:=0
	if available(g):pose=(number(g)+1)*(-1 if trail(g)==WEST else 1)
	if pose==signed_step:return
	signed_step=pose
	visible=pose!=0
	if visible:queue_redraw()

func _draw()->void:
	if signed_step==0:return
	var v:=self
	var stones:=EAST if signed_step>0 else WEST
	var direction:=signf(signed_step)
	var n:=absi(signed_step)-1
	for i in range(n+1):
		var p:Vector2=stones[i]
		if i<n:
			Heel.ink(v,p,direction*1.54,false,Vector2(14,25),Color("#a1cccad0"))
			continue
		Light.wash(v,p,Vector2(35,22),0.,Color("#ffdc8bdc"))
		for side in [-1.,1.]:
			v.draw_set_transform(p,0,Vector2(1.,.57))
			var a:float=side*PI*.5
			v.draw_arc(Vector2.ZERO,22.,a-1.14,a+1.14,20,Color("#173733cc"),3.1,true)
			v.draw_arc(Vector2.ZERO,22.,a-1.14,a+1.14,20,Ink.HONEY,1.6,true)
			v.draw_set_transform(Vector2.ZERO)
			Ink.drop(v,p+Vector2(side*23.,0),Color("#fff9c9"),4.)
		Heel.ink(v,p,direction*1.57+(-.17 if i%2==0 else .17),true,Vector2(17,30),Color("#49433e"))
