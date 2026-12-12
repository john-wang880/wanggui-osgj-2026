extends RefCounted
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Chart:=preload("res://town_chart_art.gd")
const CENTER:=Vector2(480,226)
const HALF:=Vector2(224,134)
const DARK:=Color("#0a2224")
const CORNERS:=[Vector2(-224,-134),Vector2(224,-134),Vector2(224,134),Vector2(-224,134)]
const GILL:=[Vector2(-75,-26),Vector2(-65,-13),Vector2(-62,3),Vector2(-67,20),Vector2(-76,30)]
const FIN:=[Vector2(-40,-41),Vector2(-20,-59),Vector2(8,-67),Vector2(27,-66),Vector2(16,-50),Vector2(15,-41)]
const TAIL:=[Vector2(64,1),Vector2(81,-15),Vector2(108,-34),Vector2(135,-43),Vector2(124,-21),Vector2(108,0),Vector2(132,38),Vector2(108,32),Vector2(88,22),Vector2(65,6)]
const BELLY:=[Vector2(-123,2),Vector2(-108,18),Vector2(-85,31),Vector2(-54,41),Vector2(-19,43),Vector2(12,37),Vector2(37,25),Vector2(64,6)]
const BACK:=[Vector2(-123,2),Vector2(-107,-18),Vector2(-86,-31),Vector2(-54,-40),Vector2(-21,-44),Vector2(11,-42),Vector2(37,-28),Vector2(64,1)]
const WING:=[Vector2(-54,12),Vector2(-40,31),Vector2(-19,52),Vector2(-8,56),Vector2(-12,41),Vector2(-26,22),Vector2(-48,13)]

static func surface(p:Vector2,t:float)->Vector2:
	# Hinge along the grain. Project the curled edge before applying the
	# wrist angle. Highlights, fibres and touch outline share the projection.
	var x:=p.x/HALF.x
	var depth:=1.+t*x*.145
	var q:=Vector2(p.x*cos(.78*t),p.y+13.*t*(x*x-.5))
	return CENTER+(q/depth).rotated(.118*t)

static func outline(t:float)->PackedVector2Array:
	var rim:=PackedVector2Array()
	for i in 4:
		for j in 8:rim.append(surface(CORNERS[i].lerp(CORNERS[(i+1)%4],j/8.),t))
	return rim

static func sheet(v,g,t:float)->void:
	var rim:=outline(t)
	var colors:=PackedColorArray()
	var uv:=PackedVector2Array()
	for i in 4:
		for j in 8:
			var p:Vector2=CORNERS[i].lerp(CORNERS[(i+1)%4],j/8.)
			uv.append((p/HALF+Vector2.ONE)*.5)
			var light:=clampf(.47+.53*t*p.x/HALF.x,0.,1.)
			colors.append(Color("#a78a64ed").lerp(Color(1.12,1.08,.99,.77),light))
	v.draw_polygon(rim,colors,uv,g.vat.PAPER)
	Light.wash(v,surface(Vector2(50*t,0),t),Vector2(139,115),0,Color(1.,.94,.65,.55*absf(t)))
	var grain:=PackedVector2Array()
	for i in 22:
		var x:= -206.+19.5*i
		grain.append(surface(Vector2(x,-129),t))
		grain.append(surface(Vector2(x,125),t))
	v.draw_multiline(grain,Color("#75492818"),.9,true)

# Light crosses the deckle from the raised side. Only the fibres in
# that part of the sheet glint, even while the wrist changes direction.
static func exposed(t:float,x:float)->float:
	var front:float=340.-absf(t)*512.
	return smoothstep(front-69.,front+69.,x*signf(t))

static func line(v,path:Array,t:float,col:Color,width:float=1.8)->void:
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	for i in path.size():
		var p:Vector2=path[i]
		var ends:bool=i==0 or i+1==path.size()
		var a:=p if ends else p.lerp(path[i-1],.29)
		var b:=p if ends else p.lerp(path[i+1],.29)
		for j in (1 if ends else 3):
			var q:=a.lerp(p,j*.5).lerp(p.lerp(b,j*.5),j*.5)
			points.append(surface(q,t))
			colors.append(Color(col,col.a*exposed(t,q.x)))
	v.draw_polyline_colors(points,colors,width,true)

static func fish(v,t:float)->void:
	var strength:=smoothstep(.26,.69,absf(t))
	if strength<=0.:return
	var ink:=Color(.33,.22,.13,strength*.86)
	var shine:=Color(1.,.99,.79,strength*.9)
	for path in [FIN,BACK,BELLY,GILL,TAIL,WING]:
		v.draw_set_transform(Vector2(0,-2))
		line(v,path,t,shine,2.7)
		v.draw_set_transform(Vector2.ZERO)
		line(v,path,t,ink,2.3)
	for i in 4:
		var start:=Vector2(71+i*2,2)
		line(v,[start,Vector2(122-i*4,31-i*8)],t,Color(ink,ink.a*.71),1.3)
		line(v,[start,Vector2(122-i*4,-34+i*8)],t,Color(ink,ink.a*.71),1.3)
	for y in range(-2,3):
		for x in range(5-absi(y)):
			var at:=Vector2(-49+20*x+(absi(y)%2)*9,y*13)
			if at.x< -34 and y>0:continue
			line(v,[at-Vector2(0,7),at+Vector2(6,-4),at+Vector2(7,1),at+Vector2(5,5),at+Vector2(0,7)],t,Color(ink,ink.a*.6),1.3)
	var eye:=surface(Vector2(-92,-6),t)
	ink.a*=exposed(t,-92)
	shine.a*=exposed(t,-92)
	v.draw_arc(eye,7,0,TAU,20,ink,1.65,true)
	v.draw_circle(eye,4,ink,true,-1,true)
	v.draw_circle(eye-Vector2(1,2),1.6,shine,true,-1,true)
	for side in [-1,1]:
		for i in 2:
			var p:=Vector2(-94,side*(55+i*13))
			line(v,[p-Vector2(27,-2),p,p+Vector2(29,3),p+Vector2(51,1)],t,Color(ink,ink.a*.65))

static func draw(v,g,d)->void:
	v.draw_texture_rect(g.ticket_light.WINDOW,Rect2(0,0,960,540),false)
	var t:float=d.slant
	sheet(v,g,t)
	fish(v,t)
	Chart.mist(v,Rect2(0,0,960,91),Color(DARK,.9),Color(DARK,0))
	Chart.mist(v,Rect2(0,352,960,121),Color(DARK,0),Color(DARK,.99))
	v.draw_rect(Rect2(0,473,960,67),DARK)
	Ink.heading(v,"纸帘里的光",Vector2(152,48),v.CREAM)
	Ink.action(v,d.LEAVE,"Esc","放下",false,v.CREAM)
	if absf(t)<.87:
		for s in [-1,1]:
			var mid:=surface(Vector2(s*210,0),t)
			Ink.drop(v,mid,Color("#75492c"),4.7)
			v.draw_polyline(PackedVector2Array([mid+Vector2(-s*15,-9),mid-Vector2(s*7,0),mid+Vector2(-s*15,9)]),Color("#75492c"),1.6,true)
	v.label_text(Vector2(41,447),d.hint(g),21,v.CREAM,true)
	v.label_text(Vector2(41,505),"左右拖动薄纸，或点纸边   /   A  D",16,v.MINT)
	if d.can_keep(g):Ink.action(v,d.KEEP,"E","收进袖口",false,Ink.GREEN)
	if d.visit(g):Ink.action(v,d.VISIT,"O","带去给豆子看",false,Ink.HONEY)
