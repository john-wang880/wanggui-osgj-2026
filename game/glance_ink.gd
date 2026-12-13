extends RefCounted

const Light := preload("res://room_light.gd")
const HONEY := Color("#ffdfa0")
const GREEN := Color("#a2e8dd")
const SHADOW := Color("#081d21ed")
const Dialogue := preload("res://river_dialogue.gd")
static var shade: GradientTexture2D

static func wash(v, at: Vector2, span: Vector2, opacity := 1.0) -> void:
	if not shade:
		shade = GradientTexture2D.new()
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.,.54,.72,.87,1.])
		ramp.colors = PackedColorArray([Color("#081e20fe"), Color("#0b2225fa"), Color("#11292edc"), Color("#0c202567"), Color("#081d2100")])
		shade.gradient = ramp
		shade.width = 256
		shade.height = 128
		shade.fill = GradientTexture2D.FILL_RADIAL
		shade.fill_from = Vector2(.5,.5)
		shade.fill_to = Vector2(1.,.5)
	v.draw_texture_rect(shade, Rect2(at-span,span*2.), false,Color(1,1,1,opacity))

static func drop(v, at: Vector2, tint: Color, size: float) -> void:
	var tip := Vector2(0,size)
	var rib := Vector2(size*.53,0)
	v.draw_colored_polygon(PackedVector2Array([at-tip,at+rib,at+tip,at-rib]),tint)

static func trail(v, a: Vector2, b: Vector2, found: bool, flowers:=false) -> void:
	var distance := a.distance_to(b)
	if distance < 35: return
	var curve := PackedVector2Array()
	var bend := minf(distance*.15,48.) * (-1. if a.y + b.y > 540. else 1.)
	var n := clampi(ceili(distance/13),8,48)
	for i in range(n+1):
		var t := lerpf(14./distance,1.-14./distance,float(i)/n)
		curve.append(a.lerp(b,t)+Vector2(0,4*t*(1.-t)*bend))
	v.draw_polyline(curve, Color("#0d201f88"),3.0,true)
	v.draw_polyline(curve, HONEY if found else Color("#dff4dbba"),1.25,true)
	if flowers:
		var dip=v.g.wayslip.prints.pear
		for j in 3:
			var at:=curve[roundi(n*(.25+.25*j))]
			dip.glow(v,at,Vector2(23,23),.93)
			dip.flower(v,dip.SHEET,at,23.+j*2.,j*.5,.89)
		return
	var mid := curve[n/2]
	Light.wash(v,mid,Vector2(18,18),0,Color("#ffb75677"))
	drop(v,mid,HONEY,5.)

static func ring(v, at: Vector2, tint: Color) -> void:
	Light.wash(v,at,Vector2(23,23),0,Color(tint,.23))
	for angle in [0.,PI]:
		v.draw_arc(at,13,angle+.2,angle+PI-.2,18,SHADOW,3.6,true)
		v.draw_arc(at,13,angle+.2,angle+PI-.2,18,tint,1.6,true)
	for dx in [-16,16]:
		drop(v,at+Vector2(dx,0),SHADOW,5.)
		drop(v,at+Vector2(dx,0),tint,3.4)

static func heading(v, title: String, at: Vector2, tint: Color) -> void:
	v.center(at,title,23,tint,true)
	var width: float = v.SERIF.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
	for side in [-1,1]:
		var p := at+Vector2(side*(width*.5+14),-8)
		drop(v,p,tint,4)
		v.draw_line(p+Vector2(5*side,0),p+Vector2(39*side,0),Color(tint,.63),1,true)
		v.draw_arc(p+Vector2(11*side,-6),6,0.3,PI-0.3,12,tint,1,true)

static func action(v, box: Rect2, key: String, title: String, hot: bool, tint: Color) -> void:
	var at := box.position + Vector2(20,17)
	if hot:
		Light.wash(v,box.get_center(),Vector2(110,33),0,Color(tint,.2))
		tint = Color("#fff5dc")
	if key.length()==1:
		v.draw_circle(at,12,SHADOW,true,-1,true)
		v.draw_arc(at,12,0,TAU,32,tint,1.2,true)
	else:
		at.x += 7
		v.draw_rect(Rect2(at-Vector2(21,11),Vector2(42,23)),tint,false,1,true)
	v.center(at+Vector2(0,5),key,14,tint,true)
	v.label_text(at+Vector2(19 if key.length()==1 else 30,6),title,16,tint,true)

static func panel(v,lens) -> void:
	var thread = lens.thread
	var link: bool = thread.origin >= 0
	var tracing: bool = link and not thread.found
	var active: int = thread.origin if tracing else lens.inspected
	var point: Dictionary = lens.points[active]
	var box: Rect2 = lens.reading_card()
	var center := box.get_center()
	var pointer: Vector2 = lens.pointer_at
	var words: String = point.words
	var name: String = point.title
	if link:
		var pair: Dictionary = thread.links[thread.origin]
		words = pair.hint if tracing else pair.line
		if thread.net(lens):words=thread.HAUL
		if tracing and thread.missed: words = "再找找。"+words
		if tracing and point.id=="mother": name = "娘的目光"
		if tracing and point.id=="chair": name = "空着的位置"
	wash(v,center,Vector2(328,122))
	heading(v,name,center-Vector2(0,34),GREEN if tracing else HONEY)
	if not lens.text_rows.has(words):
		lens.text_rows[words] = Dialogue.spoken_rows(v,words,"",377.,16)
	var rows: PackedStringArray = lens.text_rows[words]
	var y := 2. if rows.size()==1 else -9.
	for line in rows:
		v.center(center+Vector2(0,y),line,16,v.CREAM)
		y += 22
	var first: Rect2 = lens.walk_button()
	var second: Rect2 = lens.link_button()
	var verb := "对一对" if tracing else ("前往" if point.way else "走近")
	if thread.landing(lens):verb="一起下网" if thread.net(lens) else "下阶捞灯"
	action(v,first,"E",verb,first.has_point(pointer),HONEY)
	if link or thread.links.has(active):
		var caption := "放下" if tracing else ("再看看" if link else "顺着看")
		if thread.found and thread.links.has(active) and not thread.landing(lens): caption = "接着找"
		action(v,second,"空格",caption,second.has_point(pointer),GREEN)
	else:
		action(v,second,"F","换一处",second.has_point(pointer),GREEN)
