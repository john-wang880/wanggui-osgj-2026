extends RefCounted

static var HARE: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/moon_hare.svg")
static var WEAVE: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/sieve_lift.webp")
const Light := preload("res://room_light.gd")
const Ink := preload("res://glance_ink.gd")
const WARM := Color("#ffdda0")
const GLASS := Color("#fff8dc")
const LEAF := Color("#a2dfc7")
const DARK := Color("#0f302e")
const TABLE := Rect2(0,0,960,540)
static var disc:=PackedVector2Array()
static var tex:=PackedVector2Array()

static func riddle(v,g,s) -> void:
	var m=s.moon
	if m.found(g):
		v.center(Vector2(823,200),"月亮掉进了兔子怀里。",16,s.PEN,true)
		v.draw_texture_rect(HARE,Rect2(785,203,76,70),false)
	else:
		v.center(Vector2(823,197),"挂在墙上像月亮，",17,s.PEN,true)
		v.center(Vector2(823,224),"底下炉火煮茶香。",17,s.PEN,true)
		v.center(Vector2(823,251),"谁在里头骨碌响？",16,s.RUST,true)
	v.center(Vector2(823,286),"PgUp   翻回正面",14,s.PEN)
	var action:="L  看瓷兔" if m.found(g) else ("L  摘圆筛" if m.near(g) else "L  找找看")
	v.center(s.COMPARE.get_center()+Vector2(0,5),action,15,s.RUST,true)

static func rabbit(v,at:Vector2,width:float) -> void:
	var size:=Vector2(width,width*11./12.)
	var box:=Rect2(at-size*.5,size)
	v.draw_texture_rect(HARE,Rect2(box.position+Vector2(2,4),size),false,Color("#160c09a0"))
	v.draw_texture_rect(HARE,box,false)

static func note_scene(v,g,card:Rect2) -> void:
	var desk:Texture2D=g.window_knock.DESK
	v.draw_texture_rect_region(desk,card,v.photo_crop(Rect2(Vector2.ZERO,desk.get_size()),card),Color("#839e9e"))
	rabbit(v,card.get_center(),minf(119.,card.size.y))

static func prepare_weave() -> void:
	# Crop the woven bowl of the strainer using its own texture coordinates.
	# Rotation only changes the canvas transform.
	if disc.is_empty():
		for i in 96:
			var axis:=Vector2.from_angle(i*TAU/96.)
			disc.append(axis*226.)
			tex.append((Vector2(171,192)+axis*Vector2(131,126))/WEAVE.get_size())

static func sieve(v,m) -> void:
	prepare_weave()
	v.draw_circle(m.HUB+Vector2(5,12),231,Color("#0c1718bd"),true,-1,true)
	v.draw_circle(m.HUB,230,Color("#6e391d"),true,-1,true)
	v.draw_circle(m.HUB,227,Color("#df9c56"),true,-1,true)
	v.draw_set_transform(m.HUB,m.rotation)
	v.draw_polygon(disc,PackedColorArray([Color("#f0d8ae")]),tex,WEAVE)
	v.draw_circle(Vector2.ZERO,208,Color("#3e180c80"),true,-1,true)
	v.draw_arc(Vector2.ZERO,210,0.,TAU,140,Color("#ffce80"),2,true)
	v.draw_arc(Vector2.ZERO,224,0.,TAU,140,Color("#633519"),2,true)
	for i in 12:
		var a:=TAU*i/12.
		var p:=Vector2.from_angle(a)
		var ends:=p.orthogonal()*4.1
		for j in [-1,0,1]:
			var from:Vector2=p*206+ends*j
			var to:Vector2=p*229+ends*j
			v.draw_line(from,to,Color("#66251b"),5,true)
			v.draw_line(from,to,Color("#df6236"),3,true)
			v.draw_line(from,to,Color("#ffb35f"),1,true)
	v.draw_set_transform(Vector2.ZERO)

static func ring(v,m,i:int) -> void:
	var r:float=m.RADII[i]
	var a:float=PI*.5+m.GAPS[i]+m.rotation
	var start:float=a+m.space(i)
	var end:float=a+TAU-m.space(i)
	var active:bool=i==m.stage
	var rim:=WARM if active else Color("#dbab68")
	var joint:=Color("#f7612f") if active else Color("#933423")
	v.draw_arc(m.HUB+Vector2(1,5),r,start,end,108,Color("#2d100ae1"),15,true)
	v.draw_arc(m.HUB,r,start,end,108,Color("#4d2814"),14,true)
	v.draw_arc(m.HUB,r,start,end,108,Color("#ac6935"),11,true)
	v.draw_arc(m.HUB,r-1,start,end,108,rim,7,true)
	v.draw_arc(m.HUB,r-3,start,end,108,Color("#fff3c68e"),1.5,true)
	for angle in [start,end]:
		var p:Vector2=m.HUB+Vector2.from_angle(angle)*r
		if active:Light.wash(v,p,Vector2(27,27),0.,Color("#ffb242ba"))
		v.draw_circle(p,9,Color("#602412"),true,-1,true)
		v.draw_circle(p,7.2,joint,true,-1,true)
		v.draw_circle(p-Vector2(1,2),4.,WARM if active else Color("#bd7b43"),true,-1,true)
		v.draw_circle(p-Vector2(2,3),2.,GLASS,true,-1,true)

static func marble(v,p:Vector2) -> void:
	v.draw_circle(p+Vector2(2,4),15.5,Color("#281306d9"),true,-1,true)
	Light.wash(v,p,Vector2(39,39),0.,Color("#ffe183a6"))
	v.draw_circle(p,14.6,Color("#fff3b8"),true,-1,true)
	v.draw_circle(p,13.6,Color("#b4753d"),true,-1,true)
	v.draw_circle(p-Vector2(0,2),11.6,Color("#f9d798"),true,-1,true)
	v.draw_circle(p-Vector2(1,3),10.3,GLASS,true,-1,true)
	v.draw_circle(p-Vector2(5,7),3.7,Color.WHITE,true,-1,true)

static func play(v,g,m) -> void:
	v.draw_texture_rect(g.window_knock.DESK,TABLE,false,Color("#718886"))
	v.draw_rect(TABLE,Color("#091c21a3"))
	Ink.wash(v,Vector2(160,248),Vector2(370,493))
	v.center(m.BACK.get_center()+Vector2(0,6),"‹  Esc  挂回去",16,GLASS,true)
	if m.found(g):
		Light.wash(v,Vector2(480,224),Vector2(299,268),0.,Color("#efb04e64"))
		rabbit(v,Vector2(480,200),283)
		v.center(Vector2(480,361),"兔子背上，怎么有个小牙印？",22,GLASS,true)
		v.draw_texture_rect(g.wayslip.PAPER,m.TAKE,false)
		v.center(m.TAKE.get_center()+Vector2(0,7),"E    把小瓷兔记下来",18,DARK,true)
		return
	sieve(v,m)
	for i in 3:ring(v,m,i)
	v.draw_circle(m.HUB,24,Color("#55240de0"),true,-1,true)
	v.draw_arc(m.HUB,23,0.,TAU,40,WARM,1.6,true)
	Ink.drop(v,m.HUB,WARM,13)
	v.draw_line(m.HUB+Vector2(0,23),m.HUB+Vector2(0,228),Color("#fff4ac68"),1.5,true)
	Ink.drop(v,m.HUB+Vector2(0,239),WARM,8)
	marble(v,m.pearl())
	v.center(Vector2(187,121),"竹 筛 抱 月",31,GLASS,true)
	v.draw_line(Vector2(82,144),Vector2(292,144),Color("#debd7799"),1)
	for i in 3:
		var p:=Vector2(157+i*30,144)
		v.draw_circle(p,9,DARK)
		v.draw_arc(p,6,0.,TAU,26,WARM,1.3,true)
		if i<m.stage:Ink.drop(v,p,WARM,5)
	rabbit(v,Vector2(187,242),165)
	v.center(Vector2(187,357),"把缺口转到珠子正下方。",18,GLASS,true)
	v.center(Vector2(187,388),"停一停，让它往下落。",18,WARM,true)
	v.center(Vector2(187,448),"沿筛边拖动   ·   ← →  转筛",16,LEAF,true)
