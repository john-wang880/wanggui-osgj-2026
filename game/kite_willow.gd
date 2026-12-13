extends RefCounted

# A windfall belongs to the flight. Only a leaf wound all the way back
# to the child goes into the book. An ordinary ascent still counts on its own.
const NOTE:="kite_willow"
const WORDS:="红尾巴捎回一片柳叶。我把它夹进了手记。"
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
var elapsed:=-1.
var ribbon:=0
var previous:=Vector2.INF

func clear()->void:
	elapsed=-1.
	ribbon=0
	previous=Vector2.INF

func drifting(t:float)->Vector2:
	return Vector2(895.-130.*t+9.*sin(t*7.),307.+81.*t+5.*cos(t*9.))

func step(g,dt:float)->void:
	var k=g.kite
	if g.notes.has(NOTE):return
	if not k.DECK.has_point(g.hero):
		clear()
		return
	if ribbon!=0:
		if k.knot()<=22:
			clear()
			g.fact(NOTE)
			g.play_foley(preload("res://assets/paper_rustle.wav"))
			g.alert(WORDS,3.4);g.persist()
		return
	if elapsed<0.:
		if k.height<59. or k.pull<.52:return
		elapsed=0.
	elapsed+=dt
	if elapsed>2.25:
		clear()
		return
	var p:=drifting(elapsed)
	# Compare in physical space, independent of the interpolated sprite
	# and of camera zoom. The path crosses both tails in a gust.
	var at:Vector2=k.center_of(g)+g.hero-g.drawn_hero
	if g.notes.has("kite_span") and k.height>85.:
		for side in [-1,1]:
			var tip:Vector2=k.ribbon_tip(at,side)
			var near:=Geometry2D.get_closest_point_to_segment(tip,previous,p) if previous.is_finite() else p
			if tip.distance_squared_to(near)<21.*21.:
				ribbon=side
				return
	previous=p

static func blade(v,p:Vector2,angle:float,scale_:float)->void:
	v.draw_set_transform(p,angle,Vector2.ONE*scale_)
	var edge:=PackedVector2Array([Vector2(-16,5),Vector2(-11,-1),Vector2(-4,-4),Vector2(5,-4),Vector2(15,1),Vector2(4,4),Vector2(-7,4),Vector2(-16,5)])
	v.draw_colored_polygon(edge.slice(0,-1),Color("#e1b842"))
	v.draw_colored_polygon(PackedVector2Array([edge[0],edge[1],edge[2],edge[3],edge[4],Vector2(0,-1)]),Color("#ffe99b"))
	v.draw_polyline(edge,Color("#76421d"),1.15,true)
	v.draw_polyline(PackedVector2Array([edge[0],Vector2(-5,0),Vector2(3,-1),Vector2(19,2)]),Color("#906025"),1.1,true)
	v.draw_set_transform(Vector2.ZERO)

static func pressed(v,card:Rect2)->void:
	var span:=card.size.x
	var mid:=card.get_center()
	var thread:=PackedVector2Array()
	for i in 32:
		var t:=i/31.
		thread.append(mid+Vector2((t-.5)*span*.79,sin(t*6.-.65)*-span*.085))
	v.draw_polyline(thread,Color("#92351c"),3.5,true)
	v.draw_polyline(thread,Color("#d86d47"),1.55,true)
	# Broadest near the stem. Fine veins rise from the curved centre.
	v.draw_set_transform(mid,-.29,Vector2.ONE*(span*.00365))
	var near:=PackedVector2Array()
	var far:=PackedVector2Array()
	var vein:=PackedVector2Array()
	for i in 39:
		var t:=i/38.
		var c:=Vector2(82.-t*177.,sin(t*TAU-.48)*4.)
		var w:=pow(maxf(0.,sin(t*PI)),.87)*(26.-t*16.)
		near.append(c-Vector2(0,w))
		far.append(c+Vector2(0,w*.92))
		vein.append(c)
	far.reverse()
	var outline:=near+far.slice(1,-1)
	v.draw_colored_polygon(outline,Color("#c08a32"))
	var spine:=vein.duplicate()
	spine.reverse()
	v.draw_colored_polygon(near+spine.slice(1,-1),Color("#edbf56"))
	v.draw_polyline(outline,Color("#774724"),1.35,true)
	far.reverse()
	for i in range(3,30,4):
		v.draw_line(vein[i],near[i+5],Color("#f6da84"),.97,true)
		v.draw_line(vein[i],far[i+5],Color("#f5c772"),.92,true)
	vein.insert(0,Vector2(104,-7))
	v.draw_polyline(vein,Color("#794717"),2.3,true)
	v.draw_polyline(vein,Color("#ffeaa9"),1.3,true)
	v.draw_set_transform(Vector2.ZERO)

func pinched(g,point:Vector2)->bool:
	if ribbon==0 or not g.kite.can_take(g):return false
	var tip:Vector2=g.kite.ribbon_tip(g.kite.center_of(g),ribbon)
	return point.distance_squared_to((tip-g.cam)*g.zoom_factor)<=22.*22.

func paint(v,g,at:Vector2)->void:
	if elapsed<0.:return
	var k=g.kite
	var p:Vector2=drifting(elapsed) if ribbon==0 else k.ribbon_tip(at,ribbon)
	var t:float=k.phase
	if ribbon==0:
		var wake:=PackedVector2Array()
		for i in 9:wake.append(drifting(maxf(0.,elapsed-.035*i)))
		v.draw_polyline(wake,Color("#fff0acb5"),1.4,true)
	Light.wash(v,p,Vector2(30,23),0.,Color("#ffcb5899"))
	blade(v,p,.45*sin(elapsed*8.) if ribbon==0 else -.62+sin(t*2.)*.21,1.)
	Ink.drop(v,p+Vector2(4,-10),Color("#fff5bd"),3.+sin(t*5.))
	if ribbon==0 or k.tending() or g.moving or not k.can_take(g):return
	var words:=p-Vector2(112,42)
	var cue:=PackedVector2Array([words+Vector2(48,5),p-Vector2(42,32),p-Vector2(28,14),p-Vector2(17,8)])
	v.draw_polyline(cue,Color("#12302fda"),3.4,true)
	v.draw_polyline(cue,Ink.HONEY,1.4,true)
	Ink.wash(v,words,Vector2(91,30),.97)
	v.center(words+Vector2(0,5),"按住柳叶收线",15,v.CREAM,true)
