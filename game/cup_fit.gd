extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Chart:=preload("res://town_chart_art.gd")
const TURN:=Rect2(622,473,156,45)
const BACK:=Rect2(797,473,150,45)
const START:=Vector2(256,280)
const CENTER:=Vector2(520,280)
const ZOOM:=3.08
const BLUE:=Color("#174b75")
const GOLD:=Color("#ffe29a")
const MILK:=Color("#fff1cd")
const SHADOW:=Color("#101f21")
const NOTE:="cup_together"
const LEAVES:=["cup_mate","moon_cup"]
var opened:=false
var piece:=START
var turns:=-1
var held:=false
var offset:=Vector2.ZERO
var origin:=Vector2.ZERO
var hover:=Vector2.ZERO
var edge:=PackedVector2Array()
var wet:=PackedVector2Array()
var dry:=PackedVector2Array()

func _init()->void:
	# The two fragments share one zigzag, including the two exact points on the rim.
	edge.append(Vector2.from_angle(PI+.31)*50.)
	for p in [Vector2(-34,-16),Vector2(-23,-11),Vector2(-12,-20),Vector2(0,-15),Vector2(17,-21),Vector2(28,-10),Vector2(36,-14)]:
		edge.append(p*Vector2(1.,1.47))
	edge.append(Vector2.from_angle(-.31)*50.)
	for i in 89:
		wet.append(Vector2.from_angle(lerpf(-.31,PI+.31,i/88.))*50.)
		dry.append(Vector2.from_angle(lerpf(TAU-.31,PI+.31,i/88.))*50.)
	for i in range(1,edge.size()-1):
		wet.append(edge[i]);dry.append(edge[i])

func available(g)->bool:
	return g.current_note() in LEAVES and g.notes.has("cup_mate") and g.notes.has("moon_cup")

func open(g)->void:
	opened=true
	held=false
	hover=Vector2.ZERO
	piece=CENTER if g.notes.has(NOTE) else START
	turns=0 if g.notes.has(NOTE) else -1

func fits()->bool:
	return turns==0 and piece.distance_squared_to(CENTER)<=28.*28.

func settle(g)->void:
	if not fits():return
	piece=CENTER;held=false
	var page:String=g.current_note()
	g.fact(NOTE)
	# Keep the comparison open on the same leaf even as a new entry is appended.
	g.note_scroll=g.notes.size()-1-g.notes.find(page)
	g.play_foley(preload("res://assets/lamp_glass.wav"))
	g.persist()

func turn(g,step:=1)->void:
	turns=posmod(turns+step,4)
	held=false
	g.play_foley(preload("res://assets/tea_wood_tap.wav"))
	settle(g)

func shift(delta:Vector2)->void:
	piece=(piece+delta).clamp(Vector2(152,166),Vector2(808,303))

func on_piece(p:Vector2)->bool:
	return Geometry2D.is_point_in_polygon((p-piece).rotated(-turns*PI/2.)/ZOOM,wet)

func close()->void:
	held=false
	opened=false

func hover_zone(g,p:Vector2)->int:
	if BACK.has_point(p):return 1
	if g.notes.has(NOTE):return 0
	if TURN.has_point(p):return 2
	return 3 if on_piece(p) else 0

func input_changed(g,e:InputEvent)->bool:
	if e is InputEventMouseMotion and not held:
		var previous:=hover_zone(g,hover)
		hover=g.renderer.make_input_local(e).position
		return previous!=hover_zone(g,hover)
	if e is InputEventKey and not e.pressed:return false
	control(g,e)
	return true

func control(g,e:InputEvent)->void:
	var whole:bool=g.notes.has(NOTE)
	if e is InputEventKey and e.pressed:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_ESCAPE,KEY_R,KEY_V,KEY_TAB] or (whole and k in [KEY_E,KEY_ENTER]):
			if not e.echo:close()
			return
		if whole:return
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:
			if not e.echo:turn(g)
			return
		var move:Vector2
		match k:
			KEY_W,KEY_UP:move=Vector2.UP
			KEY_S,KEY_DOWN:move=Vector2.DOWN
			KEY_A,KEY_LEFT:move=Vector2.LEFT
			KEY_D,KEY_RIGHT:move=Vector2.RIGHT
			_:return
		held=false;shift(move*24.);settle(g)
		return
	if not e is InputEventMouse:return
	var at:Vector2=g.renderer.make_input_local(e).position
	hover=at
	if e is InputEventMouseMotion:
		if held:shift(at+offset-piece)
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:close();return
	if e.button_index==MOUSE_BUTTON_LEFT and e.pressed and BACK.has_point(at):close();return
	if whole:return
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
		turn(g,1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
		return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if TURN.has_point(at):turn(g)
		elif on_piece(at):
			held=true;origin=piece;offset=piece-at
	elif held:
		held=false;shift(at+offset-piece)
		if origin.distance_squared_to(piece)<25.:
			piece=origin;turn(g)
		else:settle(g)

# Cut every band of cobalt and glaze on the same chipped line, once. No
# offscreen viewport, texture copies or polygon boolean work while dragging.
var paint:=[[],[]]

func decorate()->void:
	for i in 2:
		var shape:PackedVector2Array=wet if i==0 else dry
		var sea:=Color("#66aea3") if i==0 else Color("#b3c9a4")
		var white:=Color("#e8f8df") if i==0 else Color("#fff6cd")
		var pigment:=BLUE if i==0 else Color("#356079")
		for band in [[49.4,.78],[47.,.93],[45.,.57],[43.,.22],[41.,.05],[39.,.13],[37.,.20],[34.,.38],[32.,.51],[30.,.58],[28.,.61]]:
			var ring:=PackedVector2Array()
			for j in 112:ring.append(Vector2.from_angle(j*TAU/112.)*band[0])
			for poly in Geometry2D.intersect_polygons(ring,shape):
				var tint:=PackedColorArray()
				for p in poly:
					tint.append(sea.lerp(white,clampf(band[1]-.005*p.x-.004*p.y,.0,1.)))
				paint[i].append([poly,tint,0.])
		for b in [[46.,.55],[44.5,.86],[39.5,1.12],[38.,.46],[27.,.5],[26.,.3]]:
			var arc:=PackedVector2Array()
			for j in 121:arc.append(Vector2.from_angle(j*TAU/120.)*b[0])
			for line in Geometry2D.intersect_polyline_with_polygon(arc,shape):
				paint[i].append([line,pigment,b[1]])

func flower(v,p:Vector2,a:float,ink:Color)->void:
	for k in 5:
		var at:=p+Vector2.from_angle(a+k*TAU/5.)*1.25
		v.draw_circle(at,.94,ink)
	v.draw_circle(p,.78,MILK)

func star(v)->void:
	var radial:=PackedVector2Array()
	for i in 16:
		var r:=18. if i%4==0 else (10. if i%2==0 else 5.)
		radial.append(Vector2.UP.rotated(i*PI/8.)*r+Vector2(0,3))
	v.draw_colored_polygon(radial,BLUE)
	radial.append(radial[0]);v.draw_polyline(radial,BLUE,.57,true)
	for side in [-1.,1.]:
		for n in 3:
			var crest:=Vector2(14.5*side,-10.+n*2.2)
			var line:=PackedVector2Array()
			for j in 18:
				var t:=float(j)/17.
				line.append(crest+Vector2((t-.5)*(11.-n*2.),sin(t*TAU)*.65))
			v.draw_polyline(line,Color("#296389"),.53,true)
	for i in 4:
		var p:=Vector2.UP.rotated(i*PI/2)
		v.draw_line(Vector2(0,3)+p*3.,Vector2(0,3)+p*12.,Color("#b9d7c3"),.65,true)
	v.draw_circle(Vector2(0,3),2.95,MILK)
	v.draw_circle(Vector2(0,3),1.42,Color("#bd6337"))

func swallow(v)->void:
	var ink:=Color("#103d61")
	var bird:=PackedVector2Array([Vector2(-12,-33),Vector2(-5,-33),Vector2(-2,-31),Vector2(2,-37),Vector2(11,-38),Vector2(6,-35),Vector2(4,-31),Vector2(13,-30),Vector2(20,-34),Vector2(13,-30),Vector2(17,-27),Vector2(5,-28),Vector2(-2,-28),Vector2(-7,-30)])
	v.draw_colored_polygon(bird,ink)
	bird.append(bird[0]);v.draw_polyline(bird,ink,.56,true)
	v.draw_circle(Vector2(-6,-31.8),.68,MILK)
	v.draw_arc(Vector2(-7,-35),5.4,.52,1.78,22,Color("#ae5326"),1.35,true)

func shard(v,index:int,at:Vector2,rot:float,scale_:float,hot:=false,solid:=false,aspect:=1.)->void:
	if paint[index].is_empty():decorate()
	var shape:PackedVector2Array=wet if index==0 else dry
	var stretch:=Vector2(1.,aspect)*scale_
	var blue:=BLUE if index==0 else Color("#365e6f")
	for offset_ in [4.8,3.,1.35]:
		v.draw_set_transform(at+Vector2(1.,offset_)*scale_,rot,stretch)
		v.draw_colored_polygon(shape,Color("#3c190e56") if offset_>2. else Color("#6e613b"))
	v.draw_set_transform(at,rot,stretch)
	v.draw_colored_polygon(shape,Color("#f9eece"))
	for stroke in paint[index]:
		if stroke[2]==0.:v.draw_polygon(stroke[0],stroke[1])
		else:v.draw_polyline(stroke[0],stroke[1],stroke[2],true)
	for j in 24:
		var a:=TAU*j/24.
		var p:=Vector2.from_angle(a)*33.
		if index==1 and j in range(16,21):continue
		if p.y<(-18.) and index==0:continue
		if p.y>=(-22.) and index==1:continue
		if j%2==0:flower(v,p,a,blue)
		else:
			for k in [-1.,0.,1.]:
				v.draw_circle(p.rotated(k*.068),.74 if k else 1.04,blue)
	if index==0:
		star(v)
		v.draw_arc(Vector2.ZERO,48.,1.59,2.60,48,Color("#fffdf2bd"),.82,true)
		v.draw_arc(Vector2.ZERO,45.5,.27,.67,18,Color("#fef6d995"),.9,true)
	else:swallow(v)
	v.draw_polyline(edge,GOLD if hot else Color("#fff5d8"),1.32 if hot else .72,true)
	if index==0:
		v.draw_arc(Vector2.ZERO,33.2,.49,.98,21,Color("#ffffe13e"),3.6,true)
		v.draw_arc(Vector2.ZERO,31.7,.56,.95,21,Color("#ffffda99"),.83,true)
		v.draw_arc(Vector2.ZERO,47.8,2.8,3.15,22,Color("#ffffebce"),1.13,true)
	else:
		v.draw_arc(Vector2.ZERO,46.8,3.78,4.21,24,Color("#ffffedd4"),1.42,true)
	if hot and not solid:
		v.draw_arc(Vector2.ZERO,49.85,-.31,PI+.31,90,GOLD,.91,true)
	v.draw_set_transform(Vector2.ZERO)

func both(v,at:Vector2,zoom:float)->void:
	shard(v,1,at,0.,zoom)
	shard(v,0,at,0.,zoom,false,true)
	v.draw_set_transform(at,0.,Vector2.ONE*zoom)
	v.draw_polyline(edge,Color("#88562e"),1.,true)
	v.draw_polyline(edge,MILK,.42,true)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	var whole:bool=g.notes.has(NOTE)
	var table:Texture2D=g.stub.DESK
	v.draw_texture_rect(table,Rect2(0,0,960,540),false,Color("#fff3d6"))
	Chart.mist(v,Rect2(0,0,960,128),Color(SHADOW,.82),Color(SHADOW,0.))
	Chart.mist(v,Rect2(0,386,960,154),Color(SHADOW,0.),SHADOW)
	Ink.heading(v,"一盏星河" if whole else "合盏",Vector2(480,49),MILK)
	if whole:
		both(v,CENTER,ZOOM)
		g.cup_mend.show_pins(v,g,CENTER,ZOOM)
		var words:="断口合上了。把「一盏星河」带去问茶伯，看看能不能锔好。"
		if g.notes.has(g.cup_mend.NOTE):words="燕子在盏沿飞，星星落在盏心。"
		v.label_text(Vector2(54,497),words,19,MILK,true)
	else:
		shard(v,1,CENTER,0.,ZOOM,fits())
		shard(v,0,piece,turns*PI/2.,ZOOM,held or on_piece(hover))
		var tip:="把画着星的半盏，挨到燕子身边。" if turns==0 else "转一转手里的青瓷，找出吻合的断口。"
		if fits():tip="松开手，试试合不合。"
		v.label_text(Vector2(39,471),tip,19,MILK,true)
		v.label_text(Vector2(40,508),"拖动或用方向键挪动　　轻点瓷片转向",15,GOLD,true)
		Ink.action(v,TURN,"E","转半盏",TURN.has_point(hover),GOLD)
	Ink.action(v,BACK,"Esc","回手记",BACK.has_point(hover),MILK)
