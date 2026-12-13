extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const ID:="shed_net"
var net:Node2D
var start:=Vector2.ZERO
var from_knot:=Vector2.ZERO
var destination:=Vector2.ZERO
var raised:=false
var moved:=false
var caught:=false

func cancel()->void:
	if is_instance_valid(net):net.place(raised,false)
	net=null
	moved=false
	caught=false

func take(g,p:Vector2)->void:
	net=g.scene_view.shed_net
	raised=g.world.get("shed_net_up",false)
	start=p
	from_knot=net.tie(raised)
	destination=net.tie(not raised)
	g.chosen_spot=ID
	net.set_process(false)

func follow(p:Vector2)->void:
	if p.distance_to(start)>6.:moved=true
	if not moved:return
	var reach:=destination-from_knot
	var t:=clampf((p-start).dot(reach)/reach.length_squared(),0.,1.)
	caught=p.distance_to(destination)<27. or (p-start).distance_to(reach)<29.
	if caught:t=1.
	net.raised_amount=1.-t if raised else t
	net.queue_redraw()

func control(g,e:InputEvent)->bool:
	if not net:return false
	if g.screen!="walk" or g.room!="shed" or e is InputEventKey and e.pressed:
		cancel()
		return e is InputEventKey and KEY_ESCAPE in [e.keycode,e.physical_keycode]
	if not e is InputEventMouse:return false
	var p:Vector2=g.cam+g.renderer.make_input_local(e).position/g.zoom_factor
	follow(p)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:cancel()
		elif e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			var release:=caught or not moved
			cancel()
			if release:
				g.scene_walk.turn_towards(g,g.local_spots[ID].p-g.hero)
				g.Map.Shed.toggle(g)
			else:g.alert("把红结送回木板尽头。" if raised else "把红结挽到池边的桩上。",2.)
	return true

func draw(v,g)->void:
	var end:Vector2=(destination-g.cam)*g.zoom_factor
	var at:Vector2=(from_knot-g.cam)*g.zoom_factor
	var color:Color=Ink.GREEN if caught else Ink.HONEY
	Ink.trail(v,at,end,caught)
	v.draw_arc(end,16,0,TAU,36,Ink.SHADOW,4,true)
	v.draw_arc(end,16,0,TAU,36,color,2,true)
	var tip:=end+Vector2(-112,0) if raised else end+Vector2(112,0)
	tip=tip.clamp(Vector2(110,34),Vector2(850,506))
	Ink.wash(v,tip,Vector2(119,30))
	var cue:="拉回木板尽头" if raised else "把红结挂上桩"
	if caught:cue="松手放网" if raised else "松手挽网"
	v.center(tip+Vector2(0,6),cue,17,color,true)
