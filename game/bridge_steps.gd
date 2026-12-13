extends RefCounted

const Heel:=preload("res://heel_trail.gd")
const Light:=preload("res://room_light.gd")
const Ink:=preload("res://glance_ink.gd")
const KEY:="steps_with_ma"
const NOTE:="four_slabs"
const EAST:=[Vector2(739,502),Vector2(792,532),Vector2(838,502),Vector2(890,532)]
const WEST:=[Vector2(789,502),Vector2(740,532),Vector2(690,502),Vector2(638,532)]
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
	g.world[KEY].count=n+1
	g.steps.play()
	g.step_distance=0.
	if n+1==EAST.size():
		g.fact(NOTE)
		g.greeting.hand_words(g,"四。以前数到这儿，你就肯松手了。")
	g.renderer.queue_redraw()
	g.persist()

static func draw(v,g)->void:
	if not available(g):return
	var stones:=trail(g)
	var direction:=1. if stones==EAST else -1.
	var n:=number(g)
	for i in range(n+1):
		var p:Vector2=(stones[i]-g.cam)*g.zoom_factor
		if i<n:
			if minf(stones[i].distance_to(g.hero),stones[i].distance_to(g.mother_walk.foot))>31.:
				Heel.ink(v,p,direction*1.54,false,Vector2(12,23),Color("#99d4d4d0"))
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
