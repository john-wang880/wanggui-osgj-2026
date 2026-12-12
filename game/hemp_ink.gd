extends RefCounted
const Ink := preload("res://glance_ink.gd")
const Chart := preload("res://town_chart_art.gd")
const Light := preload("res://room_light.gd")
const SHADE := Color("#0b2222")
const RICE := Color("#fff2d2")
const GRIP := Vector2(279,237)
const TOUCH := Vector2(662,234)
const TURN := Rect2(196,126,164,84)
const ARROW := Rect2(548,302,226,60)
const FLIP := Rect2(32,475,198,52)
const LOOSE := Rect2(547,475,184,52)
const SMOOTH := Rect2(737,475,188,52)

const COLUMNS:=62
const ROWS:=19
static var indices:=PackedInt32Array()

static func prepare_grid() -> void:
	if not indices.is_empty():return
	for i in range(1,ROWS):
		for j in range(1,COLUMNS):
			var k:=i*COLUMNS+j
			indices.append_array(PackedInt32Array([k-COLUMNS-1,k-COLUMNS,k-1,k-COLUMNS,k,k-1]))

# Each illustration spans half the circumference of the rope. Project the
# visible arc onto the page. Separate faces meet at a moving edge, so the
# table never shines through two translucent copies of the same strands.
static func surface(v, texture:Texture2D, box:Rect2, rotation:float, back:bool) -> void:
	var points:=PackedVector2Array()
	var coords:=PackedVector2Array()
	var colors:=PackedColorArray()
	var seam:=rotation-PI*.5
	var low:float=-PI*.5 if back else seam
	var high:float=seam if back else PI*.5
	# The rope is about 54px thick. Its texture also contains the loose
	# fibres above and below it, which are outside this cylinder.
	var radius:=19.+4.*sin(rotation)
	var angle:=rotation-PI if back else rotation
	var edge:=box.get_center().y+5.*cos(rotation)
	var row:=.5+(.021 if back else .055)
	var spread:=maxf(0.,cos(angle))
	var fur:=clampf(spread*spread,0.,1.)
	# Follow the twist along the axis instead of drawing a horizontal
	# boundary through the middle of a rounded strand.
	var ridges:=PackedVector2Array()
	for j in COLUMNS:
		var x:=float(j)/(COLUMNS-1)
		var phase:=x*TAU*10.-rotation*2.
		ridges.append(Vector2(sin(phase)*sin(rotation),cos(phase)*sin(rotation)))
	for i in ROWS:
		var t:=clampf((i-1)/16.,0.,1.)
		var a:=lerpf(low,high,t)
		var y:=edge+radius*sin(a)
		var uv_y:=row+(.093+.018*absf(cos(rotation)))*sin(a-angle)
		var shade:float=1.-.24*pow(absf(sin(a)),3.)
		# Loose strands outside the silhouette turn edge-on, then belong
		# to the other side. Do not stretch the core into the empty margin.
		if i==0 or i==ROWS-1:
			var extra:=box.size.y*(uv_y if i==0 else 1.-uv_y)
			y+=extra*fur*(-1. if i==0 else 1.)
			uv_y=0. if i==0 else 1.
			shade=1.
		var free_edge:=absf(sin(a))
		var edge_light:=1.-.34*free_edge*free_edge*sin(rotation)
		var rim:=clampf(1.-absf(a-seam)/.9,0.,1.)*sin(rotation)
		var tint:=shade*edge_light*(1.+(.14 if back else -.27)*rim)
		var alpha:=smoothstep(0.,.15,fur) if (i==1 and back) or (i==ROWS-2 and not back) else 1.
		for j in COLUMNS:
			var x:=float(j)/(COLUMNS-1)
			var ridge:=ridges[j]
			var rise:=ridge.x*(2.+6.*rim) + ridge.y*2.*sin(a)
			points.append(Vector2(box.position.x+box.size.x*x,y+rise*edge_light))
			coords.append(Vector2(x,uv_y))
			colors.append(Color(tint,tint,tint,alpha))
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),indices,points,colors,coords,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())

static func rope(v,h) -> void:
	var q:=smoothstep(.08,.92,h.turn)
	var box:Rect2=h.BOX
	box.position.y-=8.*sin(q*PI)
	Light.wash(v,Vector2(471,259),Vector2(457,61),0.,Color("#251408de"))
	if q==0. or q==1.:
		var texture:Texture2D=h.ROUGH if q==0. else h.POLISHED
		var shadow:=box
		shadow.position+=Vector2(3,5)
		v.draw_texture_rect(texture,shadow,false,Color("#29171097"))
		v.draw_texture_rect(texture,box,false)
	else:
		prepare_grid()
		if q<.5:
			surface(v,h.POLISHED,box,PI*q,true)
			surface(v,h.ROUGH,box,PI*q,false)
		else:
			surface(v,h.ROUGH,box,PI*q,false)
			surface(v,h.POLISHED,box,PI*q,true)

static func flick(v,p:Vector2,tangent:Vector2,color:Color) -> void:
	var cross:=tangent.orthogonal()*5
	var end:=p-tangent*9.
	var path:=PackedVector2Array([end+cross,p,end-cross])
	v.draw_polyline(path,SHADE,4.5,true)
	v.draw_polyline(path,color,2,true)

static func pointers(v,h) -> void:
	var feel:int=h.side()
	var needs_roll:bool=feel<0 or (h.touched & (1<<maxi(0,feel)))!=0
	if h.touched==3:return
	if h.held!="rub":
		var p:=GRIP
		var tint:=Ink.HONEY if needs_roll else Ink.GREEN
		for side in [-1,1]:
			var d:Vector2=Vector2.DOWN*side
			if side==1 and h.turn<1. or side==-1 and h.turn>0.:
				flick(v,p+d*49,d,tint)
				flick(v,p+d*57,d,tint)
		Ink.wash(v,p-Vector2(0,84),Vector2(88,33),.87)
		v.center(p-Vector2(0,78),"捻过来" if needs_roll else "翻面",18,tint,true)
	if not needs_roll and h.held!="turn":
		var d:=Vector2.LEFT if feel==0 else Vector2.RIGHT
		var from:=TOUCH-d*64+Vector2.DOWN*99
		var to:=from+d*128
		Light.wash(v,TOUCH+Vector2(0,93),Vector2(132,42),0.,Color("#16221cca"))
		v.draw_line(from,to,Color(Ink.HONEY,.65),1.5,true)
		flick(v,to,d,Ink.HONEY)
		Ink.drop(v,from,Ink.HONEY,5)
		if h.held=="rub":
			var t:=clampf((h.finger-h.start).dot(d)/87.,0.,1.)
			v.draw_line(from,from.lerp(to,t),Ink.HONEY,3,true)
			Ink.ring(v,from.lerp(to,t),Ink.HONEY)
		else:
			v.center(TOUCH+Vector2(0,88),"逆着摸" if feel==0 else "顺着捋",18,Ink.HONEY,true)

static func draw(v,g,h) -> void:
	v.draw_texture_rect_region(g.lamp_marks.BACK,Rect2(0,0,960,540),Rect2(362,154,960,540))
	v.draw_rect(Rect2(0,0,960,540),Color("#25302a24"))
	Chart.mist(v,Rect2(0,0,960,173),SHADE,Color(SHADE,0))
	Chart.mist(v,Rect2(0,302,960,162),Color(SHADE,0),SHADE)
	v.draw_rect(Rect2(0,464,960,76),SHADE)
	Ink.heading(v,"木托上的断绳",Vector2(480,51),RICE)
	v.center(h.BACK.get_center()+Vector2(0,6),"Esc   收起",18,Ink.GREEN,true)
	rope(v,h)
	pointers(v,h)
	if h.held=="rub":
		v.draw_texture_rect(h.HAND,Rect2(h.finger-Vector2(4,43),Vector2(449,133)),false)
	elif h.held=="turn":
		v.draw_set_transform(Vector2(339,208+61*h.turn),0,Vector2(-1,1))
		v.draw_texture_rect(h.HAND,Rect2(-4,-43,443,131),false)
		v.draw_set_transform(Vector2.ZERO)
	v.label_text(Vector2(38,450),h.message(),22,RICE,true)
	Ink.action(v,FLIP,"R","翻过来",false,Ink.GREEN)
	for i in 2:
		var area:=LOOSE if i==0 else SMOOTH
		var active:bool=h.side()==i
		var checked:bool=(h.touched&(1<<i))!=0
		if checked:
			Ink.drop(v,area.position+Vector2(16,21),Ink.GREEN,6.)
			v.label_text(area.position+Vector2(34,27),"断丝挂手" if i==0 else "绳面发亮",17,Ink.GREEN,true)
		else:
			Ink.action(v,area,"←" if i==0 else "→","按住往里摸" if i==0 else "按住往外捋",active,Ink.HONEY if active else Color("#81968b"))
