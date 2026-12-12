extends RefCounted

# The three eddies can be visited in either direction. A petal only counts
# once the paper itself reaches it, never from a passing wave or a tap.
const CENTRES := [Vector2(333,234), Vector2(486,343), Vector2(604,221)]
const FULL := 7
const PINK := Color("#ffc2b0")
const Ink := preload("res://glance_ink.gd")
const SHAPE := [Vector2(-15,0), Vector2(-5,-7), Vector2(4,-10), Vector2(13,-8),
	Vector2(16,-4), Vector2(12,0), Vector2(15,3), Vector2(11,6), Vector2(5,8), Vector2(-5,6)]
const CARGO := [Vector2(-17,-6),Vector2(15,-6),Vector2(-1,-10)]
const ANGLES := [-.47,.64,-.96]

var active := false
var mask := 0
var elapsed := 0.
var touched := -1
var touch_time := 0.

func reset(with_flowers := false) -> void:
	active = with_flowers
	mask = 0
	elapsed = 0.
	touched = -1
	touch_time = 0.

func save_at(world: Dictionary, room: String, afloat: bool) -> void:
	var id := "petal_run_" + room
	if afloat and active:
		world[id] = {"mask":mask, "time":elapsed}
	else:
		world.erase(id)

func resume(world: Dictionary, room: String) -> void:
	var saved: Variant = world.get("petal_run_" + room)
	if not saved is Dictionary: return
	var bits: Variant = saved.get("mask")
	var time: Variant = saved.get("time")
	if not bits is int or bits < 0 or bits > FULL: return
	if not time is float or not is_finite(time) or time < 0: return
	reset(true)
	mask = bits
	elapsed = time

func centre(i: int) -> Vector2:
	var angle := elapsed*.73 + 2.1*i
	return CENTRES[i] + Vector2(14.*cos(angle), 9.*sin(angle))

func skim(hull: Vector2, step: float) -> bool:
	elapsed += step
	touch_time = maxf(0.,touch_time-step)
	if mask == FULL: return false
	for i in CENTRES.size():
		if mask & (1 << i): continue
		if ((hull-centre(i))/Vector2(43,34)).length_squared() > 1.: continue
		mask |= 1 << i
		touched = i
		touch_time = .72
		return true
	return false

func count_petals() -> int:
	return (mask & 1) + ((mask >> 1) & 1) + ((mask >> 2) & 1)

func hint() -> String:
	match count_petals():
		0: return "豆子指着水面：「姐，让小鱼把那三瓣花捎过来！」"
		1: return "头一瓣贴住了纸船。还有两瓣在水面打着转。"
		2: return "豆子伸长了脖子：「还差一瓣！」"
		_: return "三瓣都上船了。把它们送到竹筛里吧。"

func land(g) -> String:
	if mask != FULL: return "豆子数着船上的花瓣：「水里还有呢。再去一趟？」"
	if not g.notes.has("petal_boat"):
		g.world["petal_bank"] = g.room
		g.fact("petal_boat")
	return "豆子把三瓣花分开：「一瓣给娘，一瓣给姐。还有一瓣……给鱼。」"

static func petal(v, at: Vector2, angle: float, size: float) -> void:
	var scale := Vector2(size,size)
	v.draw_set_transform(at+Vector2(1,2)*size,angle,scale)
	v.draw_colored_polygon(PackedVector2Array(SHAPE), Color("#27332dbb"))
	v.draw_set_transform(at,angle,scale)
	v.draw_polygon(PackedVector2Array(SHAPE),PackedColorArray([Color("#a64548"),Color("#f38279"),
		PINK,Color("#fff4d9"),Color("#fff9e8"),PINK,Color("#ffefd3"),PINK,Color("#fda495"),Color("#d5525a")]))
	v.draw_line(Vector2(-12,0),Vector2(7,-3),Color("#fff5caab"),1.2,true)
	v.draw_line(Vector2(-12,0),Vector2(4,3),Color("#9b32444f"),1.,true)
	v.draw_set_transform(Vector2.ZERO)

func water(v) -> void:
	for i in CENTRES.size():
		var p := centre(i)
		if mask & (1 << i):
			if touched == i and touch_time > 0.:
				var f := touch_time/.72
				v.draw_arc(p,56.-38.*f,0.,TAU,40,Color(PINK,.87*f),2.,true)
			continue
		var sway := sin(2.*elapsed+i)
		Ink.Light.wash(v,p,Vector2(49,34),0.,Color("#18302d99"))
		v.draw_set_transform(p,0,Vector2(1,.48))
		for side in [0.,PI]:
			var t: float = side+.32+.21*sway
			v.draw_arc(Vector2.ZERO,31.+sway*3.,t,t+2.32,23,Color("#fff3c3b8"),1.8,true)
		v.draw_set_transform(Vector2.ZERO)
		petal(v,p,ANGLES[i]+.21*sway,1.16)
		Ink.drop(v,p+Vector2(19,-10),Color("#fff9db"),3.8+1.3*sway)

func cargo(v, at: Vector2, lean: float) -> void:
	for i in CENTRES.size():
		if not (mask & (1 << i)): continue
		var p: Vector2 = at + CARGO[i].rotated(lean)
		var lift := 0.
		if i == touched and touch_time > 0.:
			var t := clampf(touch_time/.72,0.,1.)
			lift = sin(PI*t)
			p = p.lerp(centre(i),t*t) - Vector2(0,30*lift)
		petal(v,p,lean+ANGLES[i]+lift,.46+lift*.44)
