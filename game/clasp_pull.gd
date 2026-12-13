extends RefCounted

const Ink := preload("res://glance_ink.gd")
const RING := Vector2(983,685)
const CATCH := Vector2(1008,624)
const FOOT := Vector2(949,729)
var walking := false
var pulling := false
var fraction := 0.0
var fixed := false

func cancel()->void:
	walking=false
	pulling=false
	fraction=0.
	fixed=false

static func raised(w:Dictionary)->bool:
	return not w.get("span",true) or w.get("clipped",false)

static func centre(w:Dictionary)->Vector2:
	return CATCH if w.get("clipped",false) else RING

static func hit(w:Dictionary,where:Vector2)->bool:
	return raised(w) and where.distance_to(centre(w))<15.

static func iron(v,p:Vector2,locked:bool)->void:
	v.draw_arc(p,7.,0.,TAU,26,Ink.SHADOW,5.6,true)
	v.draw_arc(p,7.,0.,TAU,26,Ink.HONEY if locked else Color("#b2a48a"),2.8,true)
	v.draw_arc(p,7.,PI,1.78*PI,14,Color("#fff2c1"),1.3,true)

static func hardware(v,w:Dictionary)->void:
	if not raised(w):return
	if w.get("crew",false):
		for side in [-1.,1.]:
			var x:=CATCH+Vector2(side*7.,-1)
			v.draw_line(x-Vector2(0,9),x+Vector2(0,8),Ink.SHADOW,6.,true)
			v.draw_line(x-Vector2(0,8),x+Vector2(0,7),Color("#b49e70"),3.,true)
	if not v.g.scene_walk.clasp.pulling:iron(v,centre(w),w.get("clipped",false))

func can_pull(g)->bool:
	return g.room=="mill" and g.screen=="walk" and g.active=="hook" and g.world.hook and g.world.get("crew",false) and not g.world.get("clipped",false) and not g.world.get("span",true) and not g.world.get("slope",true) and g.Mill.PLATFORM.has_point(g.hero)

func take(g)->void:
	g.scene_walk.stop()
	g.chosen_spot=""
	if can_pull(g):
		pulling=true
	elif g.world.get("clipped",false):
		g.scene_walk.visit(g,"adu" if g.local_spots.has("adu") else "clasp")
	elif g.world.get("slope",true) or not g.world.get("crew",false):
		g.source="clasp"
		g.Mill.act(g,"clip")
	else:
		walking=true
		g.scene_walk.route_to(g,FOOT)

func arrive(g)->bool:
	if g.hero.distance_squared_to(FOOT)>5.*5.:return false
	g.scene_walk.stop()
	g.scene_walk.turn_towards(g,RING-g.hero)
	g.chosen_spot="clasp"
	g.alert("用长钩把环往阿渡手边带。" if can_pull(g) else "站稳了。按 Q 拿出长钩，再把环递给阿渡。",3.)
	return true

func control(g,e:InputEvent)->bool:
	if not pulling:return false
	if not can_pull(g) or e is InputEventKey and e.pressed:
		cancel()
		g.renderer.queue_redraw()
		return e is InputEventKey and KEY_ESCAPE in [e.keycode,e.physical_keycode]
	if not e is InputEventMouse:return false
	var p:Vector2=g.cam+g.renderer.make_input_local(e).position/g.zoom_factor
	fixed=p.distance_to(CATCH)<19.
	fraction=1. if fixed else clampf((p-RING).dot(CATCH-RING)/RING.distance_squared_to(CATCH),0.,.87)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:cancel()
		elif e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			var latch:=fixed
			cancel()
			if latch:
				g.source="clasp"
				g.Story.run(g,"mill:clip")
			else:g.alert("把铁环带到阿渡的夹具里，再松手。",2.)
	return true

func draw(v,g)->void:
	if not can_pull(g) or g.minimap.expanded:return
	var ring:Vector2=(RING-g.cam)*g.zoom_factor
	var jaws:Vector2=(CATCH-g.cam)*g.zoom_factor
	var grip:Vector2=(g.drawn_hero+Vector2(9,-36)-g.cam)*g.zoom_factor
	var end:=ring.lerp(jaws,fraction)
	g.bank_hook.paint(v,grip-(end-grip).normalized()*18.,end)
	if not pulling:
		v.draw_arc(ring,12,0.,TAU,36,Ink.HONEY,1.5,true)
		return
	Ink.trail(v,ring,jaws,fixed)
	v.draw_arc(jaws,16.,0.,TAU,32,Ink.GREEN if fixed else Ink.HONEY,2.,true)
	iron(v,end,fixed)
	var tip:=jaws+Vector2(107,-24)
	Ink.wash(v,tip,Vector2(121,32))
	v.center(tip+Vector2(0,6),"松手 · 扣紧" if fixed else "往阿渡手边带",16,Ink.GREEN if fixed else Ink.HONEY,true)
