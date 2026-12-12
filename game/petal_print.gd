extends RefCounted

# Local coordinates start at the narrow base of each pressed petal. The two
# tail petals and the body share this point, just like the ink sketch.
const PAPER := preload("res://assets/piling_paper.webp")
const INK := Color("#273d3a")
const LIGHT := Color("#fff1ca")
const TINTS := [Color("#ed7774"),Color("#f1a075"),Color("#bf3958")]
const STEM := Vector2(413,264)
const SCALE := [Vector2(205,113),Vector2(153,72),Vector2(122,65)]
const ANGLES := [PI-.12,-.69,.37]
const TRAY := [Vector2(823,136),Vector2(823,268),Vector2(823,395)]
const SLOPE := [-.28,.37,-.56]
const SIZE := [Vector2(166,95),Vector2(146,86),Vector2(131,77)]
const KNOTS := [Vector2(0,0),Vector2(.28,-.24),Vector2(.61,-.48),Vector2(.89,-.41),
	Vector2(1,-.17),Vector2(.944,-.02),Vector2(.995,.095),Vector2(.91,.36),
	Vector2(.66,.48),Vector2(.31,.32)]
var shape := PackedVector2Array()
var uv := PackedVector2Array()
var washes: Array[PackedColorArray] = []

func _init() -> void:
	# Keep the gradient and the deckled edge between frames while dragging.
	for i in KNOTS.size():
		for j in 5:
			var t := j/5.
			var a: Vector2 = KNOTS[i].cubic_interpolate(KNOTS[(i+1)%10],KNOTS[(i+9)%10],KNOTS[(i+2)%10],t)
			shape.append(a)
			uv.append(a*Vector2(.82,.87)+Vector2(.08,.5))
	for tint in TINTS:
		var colors := PackedColorArray()
		for k in shape.size():
			var p := shape[k]
			var pale := clampf(p.x*.6-p.y*.23+.04*sin(k*2.12),0.,.93)
			var stain: Color = tint.lerp(LIGHT,pale)
			colors.append(stain.lerp(Color("#862337"),maxf(0.,.8-1.4*p.x)))
		washes.append(colors)

static func anchor(slot: int) -> Vector2:
	return STEM+Vector2(SCALE[slot].x*.5,0.).rotated(ANGLES[slot])

func draw_piece(v, id: int, root: Vector2, angle: float, size: Vector2, raised := false) -> void:
	var drop := Vector2(7,13) if raised else Vector2(1,2)
	v.draw_set_transform(root+drop,angle,size)
	v.draw_colored_polygon(shape,Color("#381e134f"))
	v.draw_set_transform(root,angle,size)
	v.draw_polygon(shape,washes[id],uv,PAPER)
	v.draw_set_transform(root,angle)
	for i in 7:
		var k := (i-3)/3.
		var points := PackedVector2Array()
		for j in 9:
			var t := j*.125
			var x := t*(.89-.23*k*k)
			var y := k*t*(.23+.17*t)+.045*sin(PI*t)
			points.append(Vector2(x,y)*size)
		v.draw_polyline(points,Color("#fff4c586") if i%2 else Color("#9b37363f"),1.2,true)
	v.draw_set_transform(Vector2.ZERO)

func eye(v,point:Vector2,r:float) -> void:
	v.draw_circle(point,r+1.6,LIGHT,true,-1,true)
	v.draw_circle(point,r,INK,true,-1,true)
	v.draw_circle(point+Vector2(-.33,-.37)*r,r*.23,Color.WHITE,true,-1,true)

func place(v, slot:int, piece:int, hot:bool) -> void:
	if piece >= 0:
		draw_piece(v,piece,STEM,ANGLES[slot],SCALE[slot])
		return
	var line := PackedVector2Array()
	for point in shape:line.append(STEM+(point*SCALE[slot]).rotated(ANGLES[slot]))
	line.append(line[0])
	v.draw_colored_polygon(line.slice(0,-1),Color("#d29a5767") if hot else Color("#45625310"))
	v.draw_polyline(line,Color("#923d2d") if hot else Color("#53655492"),2. if hot else 1.2,true)

func fin(v) -> void:
	var tint := Color("#a5454188")
	var polygon := PackedVector2Array([Vector2(-123,-25),Vector2(-108,-43),Vector2(-87,-55),
		Vector2(-58,-60),Vector2(-43,-55),Vector2(-51,-40),Vector2(-49,-20)])
	v.draw_colored_polygon(polygon,tint)
	v.draw_polyline(polygon,Color("#8b3c3aa5"),1.5,true)
	for i in 6:
		var p := Vector2(-111+i*11,-40-sin(i*.37)*18)
		v.draw_line(p,p+Vector2(-11,25),Color("#fff6cc9a"),1.1,true)

func fish(v,slots:Array,age:=2.,root:=STEM,scale:=1.) -> void:
	var pulse := sin(age*TAU*1.53) * (1.-smoothstep(.12,1.43,age))
	var zoom := Vector2.ONE*scale
	v.draw_set_transform(root,0.,zoom)
	fin(v)
	for slot in [1,2,0]:
		var sway := pulse*(.2 if slot==1 else .14) if slot!=0 else 0.
		draw_piece(v,slots[slot],root,ANGLES[slot]+sway,SCALE[slot]*scale)
	v.draw_set_transform(root,0.,zoom)
	eye(v,Vector2(-156,6),7.)
	v.draw_arc(Vector2(-144,15),36.,-.96,1.,27,Color("#7c3938ba"),2.,true)
	for i in 3:
		var rise := smoothstep(.16*i,.16*i+.91,age)
		if rise<=.03:continue
		var p := Vector2(-205-(18+i*14)*rise,22-i*i*12*rise)
		v.draw_arc(p,(4.+2.*i)*rise,0,TAU,26,Color("#385e5397"),1.6,true)
		v.draw_circle(p+Vector2(-.5,-.48)*(4.+2.*i)*rise,1.4*rise,LIGHT,true,-1,true)
	for i in 3:
		for j in 3-i:
			var p := Vector2(-94+i*18,-1+i*8+j*16)
			v.draw_arc(p,10.,-.86,.86,10,Color("#fff7d586"),1.7,true)
	v.draw_set_transform(Vector2.ZERO)

func reed(v, base:Vector2, tip:Vector2, wide:float, color:Color) -> void:
	var d := tip-base
	var n := d.normalized().orthogonal()*wide
	var shape_ := PackedVector2Array([base,base+.26*d+n*.06,base+.47*d+n*.32,
		base+.67*d+n*.52,tip,base+.6*d+n*1.22,base+.32*d+n*.84])
	v.draw_colored_polygon(shape_,color)
	v.draw_line(base,base+.58*d+n*.59,Color("#28453675"),1.,true)

func pond(v) -> void:
	# A shallow ink wash and a few broken rings leave the middle clear.
	InkWash.wash(v,Vector2(363,270),Vector2(310,164),-.12,Color("#7799804f"))
	for i in 4:
		var p := Vector2(610-14*i,190-i*11)
		v.draw_set_transform(p,0,Vector2(1.,.29))
		v.draw_arc(Vector2.ZERO,22.+i*16,.5+i,4.6+i,36,Color("#47655559"),1.6,true)
	v.draw_set_transform(Vector2.ZERO)
	for tip in [Vector2(86,236),Vector2(124,285),Vector2(189,339),Vector2(157,249),Vector2(97,303)]:
		reed(v,Vector2(109,376),tip,9.,Color("#37544198"))
	for tip in [Vector2(625,242),Vector2(602,275),Vector2(588,208),Vector2(641,281)]:
		reed(v,Vector2(656,121),tip,-8.,Color("#3754417a"))

const InkWash := preload("res://room_light.gd")
