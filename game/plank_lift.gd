extends RefCounted

const Boards := preload("res://mill_planks.gd")
const Ink := preload("res://glance_ink.gd")
const ACTION := {"support":"支起检修盖","work":"搭上侧台","span":"横搭通路","slope":"接上船头"}
var held := ""
var pending := ""
var start := Vector2.INF
var hand := Vector2.INF
var lifted := false

func cancel()->void:
	held="";pending=""
	lifted=false
	start=Vector2.INF
	hand=Vector2.INF

func take(g,id:String,p:Vector2)->void:
	g.scene_walk.stop()
	g.prompts.reset()
	g.chosen_spot=""
	held=id
	start=(p-g.cam)*g.zoom_factor
	hand=p

func verb(w:Dictionary,id:String)->String:
	if id==Boards.LONG:return "support" if w.get("span",true) else "span"
	return "work" if w.get("slope",true) else "slope"

func fits(g)->bool:
	var rest:=Boards.rest(g.world,held,true)
	return Boards.contains(rest,hand) or Boards.centre(rest).distance_to(hand)<29.

func control(g,e:InputEvent)->bool:
	if held.is_empty():return false
	if g.screen!="walk" or g.room!="mill" or e is InputEventKey and e.pressed:
		cancel()
		g.renderer.queue_redraw()
		return e is InputEventKey and KEY_ESCAPE in [e.keycode,e.physical_keycode]
	if not e is InputEventMouse:return false
	var p:Vector2=g.renderer.make_input_local(e).position
	hand=g.cam+p/g.zoom_factor
	if start.distance_to(p)>=8.:lifted=true
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
			cancel()
		elif e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			var id:=held
			var place:=lifted and fits(g)
			var tap:=not lifted
			cancel()
			if tap:
				g.scene_walk.visit(g,id)
			elif place:
				g.scene_walk.spot_id=id
				pending=verb(g.world,id)
				g.scene_walk.route_to(g,g.local_spots[id].p)
	return true

# A drop is only a plan. Do not move the board, play the impact sound,
# or change collision until the character has walked to the correct side.
func place_at_shore(g,walk)->void:
	var id:String=walk.spot_id
	var action:=pending
	walk.stop()
	if g.room=="mill" and action==verb(g.world,id):
		g.source=id
		g.Story.run(g,"mill:"+action)

func draw(v,g)->void:
	var rest:=Boards.rest(g.world,held,true)
	var a:Vector2=(rest[0]-g.cam)*g.zoom_factor
	var b:Vector2=(rest[1]-g.cam)*g.zoom_factor
	var middle:=a.lerp(b,.5)
	var here:Vector2=(hand-g.cam)*g.zoom_factor
	var ready:=fits(g)
	var ink:=Ink.GREEN if ready else Ink.HONEY
	var axis:=a.direction_to(b)
	var rib:Vector2=axis.orthogonal()*(rest[2]*.5*g.zoom_factor+3)
	v.draw_line(a,b,Color("#14322caa"),rib.length()*2.,true)
	for side in [-1.,1.]:
		var left:Vector2=a+side*rib
		var right:Vector2=b+side*rib
		v.draw_line(left,right,Ink.SHADOW,3.,true)
		v.draw_line(left,right,ink,1.4,true)
		for tip in [left,right]:
			v.draw_line(tip,tip-side*rib.normalized()*8.,ink,2.,true)
	if not ready:
		Ink.trail(v,here,middle,false)
		Ink.drop(v,middle,ink,5.)
	if lifted:
		var from:=Boards.rest(g.world,held)
		var delta:=Boards.centre(from).distance_to(Boards.centre(rest))
		var t:=1. if ready else clampf(1.-middle.distance_to(here)/(delta*g.zoom_factor),0.,1.)
		var src:Vector2=from[1]-from[0]
		var dst:=b-a
		var tilt:=lerp_angle(src.angle(),dst.angle(),t)
		var half:=Vector2.RIGHT.rotated(tilt)*lerpf(src.length()*g.zoom_factor,dst.length(),t)*.5
		var c:=middle if ready else here+Vector2(0,-11.)
		Boards.draw(v,[c-half,c+half,lerpf(from[2],rest[2],t)*g.zoom_factor],true)
	var label:="松手 · " if ready else "拖到金线处 · "
	label+=ACTION[verb(g.world,held)]
	var w:float=v.SANS.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+28
	var at:=Vector2(clampf(middle.x,22+w*.5,938-w*.5),clampf(minf(a.y,b.y)-41,90,402))
	Ink.wash(v,at,Vector2(w*.78,32))
	v.center(at+Vector2(0,6),label,16,ink,true)
