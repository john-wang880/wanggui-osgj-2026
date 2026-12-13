extends Node2D

# Follow the same polyline as the walker, a few strides ahead. Wings
# are tied to distance walked, so a pause needs no animation tick.
const LEAD:=105.
const INK:=Color("#142637")
const WAX:=Color("#fff3cb")
const SILK:=Color("#7fbad3")
const VERMILION:=Color("#e87637")
var facing:=1.
var wing:=-1
var pair:=false
var perch:=Vector2.ZERO

func sync(g)->void:
	var walk=g.scene_walk
	if not g.swatch.thread.made(g) or walk.pin_id=="" or walk.next>=walk.points.size() or not g.guide_note.is_empty() or not (g.guide_target=="home" or g.guide_target==g.world.get("thread_bank","")):
		visible=false
		return
	var at:Vector2=g.drawn_hero
	var left:=LEAD
	var remaining:=0.
	for i in range(walk.next,walk.points.size()):
		var end:Vector2=walk.points[i]
		var length:=at.distance_to(end)
		remaining+=length
		if left>0.:perch=at.move_toward(end,left)
		left-=length
		at=end
	var next_wing:=floori(remaining/6.)%6
	var paired:bool=g.notes.has("paired_thread")
	if wing!=next_wing or pair!=paired:
		wing=next_wing
		pair=paired
		queue_redraw()
	var axis:=perch-Vector2(g.drawn_hero)
	# The pennant hovers above the footprints, even on the last step.
	if absf(axis.x)>3. or not visible:facing=-1 if axis.x<0. else 1
	var tilt:=axis.normalized().y*.35*facing
	transform=Transform2D(tilt,Vector2(facing,1.),0.,perch-Vector2(0,32.))
	visible=true

func _draw()->void:
	if pair:
		# A shorter, offset wing beat keeps the two silhouettes apart.
		draw_set_transform(Vector2(-26,-21),.13,Vector2(.78,.78))
		bird_at((wing+2)%6,Color("#ef715b"))
		draw_set_transform(Vector2.ZERO)
	bird_at(wing,SILK)

func bird_at(phase:int,lining:Color)->void:
	var rise:float=[-18.,-11.,5.,14.,7.,-10.][phase]
	var high:float=[-11.,-14.,-16.,-18.,-14.,-10.][phase]
	var bird:=PackedVector2Array([Vector2(-19,-5),Vector2(-3,-2),Vector2(-11,high),Vector2(0,high*.7),Vector2(5,-4),Vector2(10,-4),Vector2(15,-1),Vector2(10,0),Vector2(5,3),Vector2(-3,3),Vector2(-17,11),Vector2(-9,2),Vector2(-9,0),Vector2(-19,-5)])
	var near:=PackedVector2Array([Vector2(-4,0),Vector2(-10,rise),Vector2(0,rise*.78),Vector2(4,rise*.35),Vector2(5,0),Vector2(-4,0)])
	draw_circle(Vector2.ZERO,16.,Color("#ffd46a",.1),true,-1,true)
	draw_polyline(bird,INK,3.,true)
	draw_colored_polygon(bird.slice(0,-1),WAX)
	draw_polyline(near,INK,2.,true)
	draw_colored_polygon(near.slice(0,-1),lining)
	draw_line(near[1],near[2],WAX,1.6,true)
	draw_line(near[2],near[3],WAX,1.6,true)
	draw_circle(Vector2(8,-2),1.1,INK,true,-1,true)
	draw_circle(Vector2(6,2),2.,VERMILION,true,-1,true)
