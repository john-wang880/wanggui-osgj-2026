extends RefCounted

# The strip of paving between the railings. Do not announce the bridge
# to a boat passing below it, or to someone running a timed race.
const STONES:=Rect2(573,457,347,111)
const SEEN:="crossed_willow_arch"
const Ink:=preload("res://glance_ink.gd")
const Brush:=preload("res://assets/wg-brush.ttf")
const END:=2.85
var elapsed:=-1.

func showing()->bool:return elapsed>=0.

func clear_frame(g)->bool:
	return g.screen=="walk" and g.room=="street" and STONES.has_point(g.hero) and not g.minimap.expanded and not g.minimap.map_key_down \
		and not g.punt.aboard(g) and not g.egret_run.active() and not g.knocking.listening and not g.handoff.dragging \
		and not g.wayslip.matching.dragging and g.greeting.words.is_empty() and g.scene_walk.pin_id.is_empty()

func tick(g,dt:float)->void:
	if not showing():
		if g.world.has(SEEN) or not clear_frame(g):return
		elapsed=0.
		g.world[SEEN]=true
	elif not clear_frame(g):elapsed=-1.
	else:
		elapsed+=minf(.13,dt)
		if elapsed>=END:elapsed=-1.
		elif elapsed>1. and elapsed<1.89:return
	g.renderer.queue_redraw()

func write(v,at:Vector2,text:String,size:int,amount:float)->void:
	v.draw_string(Brush,at+Vector2(1,3),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("#071b1c",amount*.74))
	v.draw_string(Brush,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("#fff3d3",amount))

func draw(v)->void:
	var a:=smoothstep(0.,.45,elapsed)*(1.-smoothstep(1.92,END,elapsed))
	if a<=0.:return
	var mid:=Vector2(480,80)
	Ink.wash(v,mid,Vector2(221,97),a*.83)
	var bloom:=smoothstep(.15,.91,elapsed)
	for j in 2:
		var t:=smoothstep(.07+.14*j,.62+.14*j,elapsed)
		write(v,mid+Vector2(-68+61*j,18+6*j+9*(1.-t)),"柳桥"[j],61,a*t)
	if bloom>0.:
		v.draw_set_transform(mid+Vector2(63,7),.042)
		v.draw_rect(Rect2(-9,-16,18,33),Color("#ac392c",a*bloom))
		v.draw_rect(Rect2(-7.3,-14.5,14.6,30),Color("#ffd196",a*bloom),false,.82,true)
		for i in 2:v.draw_string(Brush,Vector2(-7,-2+i*14),"雨歇"[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#ffefc0",a*bloom))
		v.draw_set_transform(Vector2.ZERO)
	var gold:=Color("#f5cc86",a*bloom)
	for side in [-1.,1.]:
		v.draw_set_transform(mid+Vector2(0,1),0,Vector2(side,1))
		var branch:=PackedVector2Array([Vector2(85,3),Vector2(98,0),Vector2(113,2),Vector2(135,2),Vector2(154,0)])
		v.draw_polyline(branch,gold,1.2,true)
		for i in 3:
			var p:=branch[i+1]
			var dy:float=5. if i==1 else -4.
			v.draw_colored_polygon(PackedVector2Array([p,p+Vector2(7,dy),p+Vector2(16,dy*.8),p+Vector2(9,dy*.4)]),gold)
		Ink.drop(v,Vector2(163,-1),gold,3.)
		v.draw_set_transform(Vector2.ZERO)
