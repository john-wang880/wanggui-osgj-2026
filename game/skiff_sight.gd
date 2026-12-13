extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Chart:=preload("res://town_chart_art.gd")
const POST:=Vector2(233,334)
const ROOF:=Vector2(825,82)
const POINT:=Vector2(466,133)
const PLUMB:=Vector2(466,392)
const DIAL:=Rect2(16,6,187,64)
const SEAL:=Rect2(765,474,166,46)
const EXIT:=Rect2(807,14,132,40)
const DARK:=Color("#0a2425")
const GOLD:=Color("#ffdc88")
const JADE:=Color("#b3ffef")
const CREAM:=Color("#fff2d1")
const RIDDLE:="红桩牵草顶，洲尖垂一线。两线交叠处，水底半轮月。"
var reveal:=0.
var reading:=false
var grip:=-1
var tips:=[Vector2(825,222),Vector2(346,392)]
var words:=""

func reset()->void:
	reveal=0.
	reading=false;grip=-1;words=""
	tips=[Vector2(825,222),Vector2(346,392)]

func solved(g)->bool:
	return g.world.get("moon_cross",false)==true

func crosspoint()->Vector2:
	return Geometry2D.segment_intersects_segment(POST,ROOF,POINT,PLUMB)

func close_by(b)->bool:
	return b.pos.distance_squared_to(crosspoint())<30.*30.

func can_read(g,b)->bool:
	return not b.inside_reach and not g.notes.has("moon_cup") and not b.fetching_shen

func chart(g,b)->void:
	if not can_read(g,b) or b.deck.grip!=0 or b.sail.dragging or b.course.tracing or b.post.dragging or b.post.pulling:return
	b.brake(g)
	if b.deck.close:b.deck.switch(g)
	b.deck.scale_factor=1.
	b.words=""
	if solved(g):
		if close_by(b):
			g.fact("moon_cup")
			reveal=2.5
			g.play_foley(preload("res://assets/lamp_glass.wav"))
			b.words="不是月亮，是一只缺了半边的青瓷盏。盏底还画着颗星。"
			b.keep(g)
		else:
			b.head_for(crosspoint())
		return
	reading=true;grip=-1;words=""

func pin(g,b)->void:
	if tips[0]!=ROOF:
		words="红桩的线要搭在听鸟棚的屋顶上。"
	elif tips[1]!=PLUMB:
		words="洲尖往下，像铅坠一样直直垂下去。"
	else:
		reading=false;grip=-1
		g.world["moon_cross"]=true
		g.play_foley(preload("res://assets/board_settle.wav"))
		b.words="水里有点青光。划到那儿，探手捞一捞。"
		b.keep(g)

func move(index:int,at:Vector2)->void:
	words=""
	if index==0:
		tips[0]=ROOF if absf(at.y-ROOF.y)<=15. else Vector2(ROOF.x,clampf(at.y,62.,336.))
	else:
		tips[1]=PLUMB if absf(at.x-PLUMB.x)<=15. else Vector2(clampf(at.x,258.,719.),PLUMB.y)

func key(g,b,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_X:reading=false;grip=-1
		KEY_E,KEY_ENTER:pin(g,b)
		KEY_W,KEY_UP:move(0,tips[0]-Vector2(0,20))
		KEY_S,KEY_DOWN:move(0,tips[0]+Vector2(0,20))
		KEY_A,KEY_LEFT:move(1,tips[1]-Vector2(20,0))
		KEY_D,KEY_RIGHT:move(1,tips[1]+Vector2(20,0))

func pointer(g,b,e:InputEventMouse,p:Vector2)->void:
	if grip>=0 and e is InputEventMouseMotion:
		move(grip,p)
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:key(g,b,KEY_ESCAPE);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip>=0:move(grip,p)
		grip=-1
		return
	if EXIT.has_point(p):key(g,b,KEY_ESCAPE)
	elif SEAL.has_point(p):pin(g,b)
	elif absf(p.x-ROOF.x)<42. and p.y<376.:grip=0;move(0,p)
	elif absf(p.y-PLUMB.y)<39.:grip=1;move(1,p)

func cord(v,start:Vector2,end:Vector2,tint:Color,locked:bool,vertical:bool)->void:
	var col:=GOLD if locked else tint
	v.draw_line(start,end,Color(DARK,.83),4.,true)
	v.draw_line(start,end,col,1.4,true)
	Ink.drop(v,start,Ink.SHADOW,7.)
	Ink.drop(v,start,col,5.)
	var axis:=Vector2.DOWN if vertical else Vector2.RIGHT
	v.draw_circle(end,11.,DARK,true,-1,true)
	v.draw_arc(end,10.,0.,TAU,28,col,1.6,true)
	Ink.drop(v,end,col,5.)
	if not locked:
		for sign_ in [-1.,1.]:
			var at:Vector2=end+axis*18.*sign_
			v.draw_polyline(PackedVector2Array([at-axis.orthogonal()*5.,at+axis*sign_*4.,at+axis.orthogonal()*5.]),DARK,4.,true)
			v.draw_polyline(PackedVector2Array([at-axis.orthogonal()*5.,at+axis*sign_*4.,at+axis.orthogonal()*5.]),col,1.6,true)

func overlay(v)->void:
	v.draw_rect(Rect2(0,0,960,540),Color(DARK,.24))
	Chart.mist(v,Rect2(0,0,960,92),Color(DARK,.95),Color(DARK,0.))
	Ink.heading(v,"盘背题诗",Vector2(132,41),GOLD)
	Ink.action(v,EXIT,"Esc","收线",false,CREAM)
	Chart.mist(v,Rect2(0,388,960,63),Color(DARK,0.),DARK)
	v.draw_rect(Rect2(0,451,960,89),DARK)
	cord(v,POST,tips[0],CREAM,tips[0]==ROOF,true)
	cord(v,POINT,tips[1],JADE,tips[1]==PLUMB,false)
	var cross_at=Geometry2D.segment_intersects_segment(POST,tips[0],POINT,tips[1])
	if cross_at is Vector2:Ink.ring(v,cross_at,GOLD if tips[0]==ROOF and tips[1]==PLUMB else CREAM)
	v.label_text(Vector2(34,478),RIDDLE if words=="" else words,19,CREAM,true)
	v.label_text(Vector2(34,516),"拖动两个线头　　↑ ↓ 牵红桩的线　　← → 挪洲尖的线",15,JADE)
	Ink.action(v,SEAL,"E","记下此处",tips[0]==ROOF and tips[1]==PLUMB,GOLD)

func badge(v,g,b)->void:
	if not can_read(g,b) or b.atlas.showing:return
	var hot:bool=DIAL.has_point(b.atlas.pointer)
	if not hot and not b.anchored:return
	var label:="X  看盘背"
	if solved(g):label="X  探水" if close_by(b) else "X  找青光"
	v.label_text(Vector2(92,68),label,13,CREAM if hot else GOLD,true)

func glint(v,g,b,frame:Transform2D)->void:
	if not solved(g) or not can_read(g,b):return
	var pos:=crosspoint()
	var glow:=.5+.5*cos(g.age*3.)
	v.draw_set_transform_matrix(frame*Transform2D(.0,Vector2(1,.41),.0,pos))
	for side in [0.,PI]:
		v.draw_arc(Vector2.ZERO,17.+glow*10.,side+.24,side+PI-.26,22,JADE,1.7,true)
	v.draw_set_transform_matrix(frame)
	preload("res://room_light.gd").wash(v,pos,Vector2(39,21),.0,Color(JADE,.52-.28*glow))
	Ink.drop(v,pos,CREAM,5.+glow*2.)

# The same chipped bowl is drawn from the water and kept in the notebook.
func porcelain(v,at:Vector2,size_:float)->void:
	v.draw_set_transform(at,-.16,Vector2.ONE*size_)
	var rim:=PackedVector2Array()
	for i in 43:
		var a:=lerpf(-.31,PI+.31,i/42.)
		rim.append(Vector2(cos(a)*50.,sin(a)*34.))
	var piece:=rim.duplicate()
	piece.append_array(PackedVector2Array([Vector2(-34,-16),Vector2(-23,-11),Vector2(-12,-20),Vector2(0,-15),Vector2(17,-21),Vector2(28,-10),Vector2(36,-14)]))
	var glaze:=PackedColorArray()
	for p in piece:
		glaze.append(Color("#e5f9db").lerp(Color("#53948d"),clampf(.43+.009*p.x-.009*p.y,0.,1.)))
	v.draw_colored_polygon(piece,Color("#082c34c0"))
	v.draw_set_transform(at-Vector2(0,4)*size_,-.16,Vector2.ONE*size_)
	v.draw_polygon(piece,glaze)
	piece.append(piece[0])
	v.draw_polyline(piece,Color("#ffebc1"),1.8,true)
	v.draw_polyline(rim,Color("#ddfcf0"),2.3,true)
	var blue:=Color("#225584")
	for scale_ in [.91,.80,.54]:
		var arc:=PackedVector2Array()
		for p in rim:arc.append(p*scale_)
		v.draw_polyline(arc,blue,1.7 if scale_==.91 else 1.,true)
	for i in 9:
		var angle:=i*PI/8.
		var pos:=Vector2(cos(angle)*33.,sin(angle)*23.)
		v.draw_circle(pos,1.5,blue,true,-1,true)
		v.draw_circle(pos+Vector2(1,-.4),.7,CREAM)
	var star:=PackedVector2Array()
	for i in 16:
		var r:=13. if i%4==0 else (8. if i%2==0 else 4.)
		star.append(Vector2.UP.rotated(i*PI/8.)*r+Vector2(0,1))
	v.draw_colored_polygon(star,blue)
	v.draw_circle(Vector2(0,1),2.7,CREAM,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func page(v,b,card:Rect2)->void:
	var river:Texture2D=b.FORK
	var patch:=Rect2(river.get_size()*Vector2(.53,.67),Vector2(320,125))
	v.draw_texture_rect_region(river,card,patch,Color("#adc9bf"))
	porcelain(v,card.get_center()-Vector2(0,4),1.04)
