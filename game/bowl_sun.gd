extends RefCounted

const Light := preload("res://room_light.gd")
const Ink := preload("res://glance_ink.gd")
const TONE := preload("res://assets/lamp_glass.wav")
const BAND := .46
const BRASS := Color("#ffe2a0")
const BEAM := Color("#ffd482")
const PRESS := Rect2(733,455,207,64)
var start := Vector2.ZERO
var slide := 0.
var elapsed := 0.
var direction := 0.
var rang := false
# On slow displays, input may reach us after the last glint the player saw.
const AFTERGLOW := .24
var last_light := -INF
var last_angle := 0.

func aligned(b) -> bool:
	return b.center.distance_to(b.RING)<=33. and absf(error(b))<=BAND

func error(b) -> float:
	return angle_difference(b.angle,(b.WINDOW-b.center).angle())

func holding(b) -> bool:
	return b.grip in ["space","sun"]

func begin(b, source: String) -> void:
	if b.grip!="": return
	b.grip=source
	start=b.center
	elapsed=0.
	last_light=-INF
	slide=clampf(start.distance_to(b.RING)/525.,.22,.86) if start.distance_to(b.RING)>33. else 0.
	var end: Vector2=b.RING if slide>0. else start
	direction=signf(angle_difference(b.angle,(b.WINDOW-end).angle()))
	rang=aligned(b)
	if rang: direction=0.

func advance(b,g,delta: float) -> void:
	if not holding(b) or delta<=0.: return
	# Bound the angular travel between two visible frames even after a hitch.
	var dt := minf(delta,.12)
	elapsed+=dt
	if slide>0. and elapsed<=slide:
		var t := smoothstep(0.,slide,elapsed)
		b.center=start.lerp(b.RING,t)+Vector2(0,-11*sin(PI*t))
	else:
		if slide>0.:
			b.center=b.RING
			slide=0.
		var speed:=lerpf(.86,2.68,smoothstep(.5,1.05,absf(error(b))))
		b.angle=wrapf(b.angle+direction*speed*dt,-PI,PI)
	var bright := slide==0. and aligned(b)
	if bright:
		last_light=elapsed
		last_angle=b.angle
	if bright and not rang: g.play_foley(TONE)
	rang=bright
	g.renderer.queue_redraw()

func release(b,g,source:String) -> void:
	if b.grip!=source: return
	if elapsed-last_light<=AFTERGLOW: b.angle=last_angle
	b.grip=""
	b.settle(g)
	if g.screen=="bowl_setting": g.persist()

func glowing(b) -> bool:
	return aligned(b) or (holding(b) and elapsed-last_light<=AFTERGLOW)

func reflection(v,b) -> void:
	var light_at: Vector2=b.center.direction_to(b.WINDOW)
	var pin: Vector2=b.nail()
	var lit := 1.-smoothstep(.32,1.65,absf(error(b)))
	var shine := 1.-smoothstep(.04,.65,absf(error(b)))
	var angle := light_at.angle()
	var distance: float=b.center.distance_to(b.WINDOW)
	# Light on the wood follows the window, independent of bowl rotation.
	var hit: Vector2=b.center+light_at*b.RADIUS
	Light.wash(v,hit+light_at*distance*.40,Vector2(distance*.61,42),angle,Color(BEAM,.14+.19*lit))
	Light.wash(v,hit+light_at*87.,Vector2(137,6),angle,Color(BRASS,.12+.24*lit))
	Light.wash(v,hit+light_at*7.,Vector2(68,42),angle,Color(BEAM,.14+.23*shine))
	# The small reflection tracks the copper repair, brightening in the beam.
	var normal := Vector2.from_angle(b.angle)
	Light.wash(v,pin+normal*19,Vector2(29,9),b.angle,Color(BEAM,.29+shine*.44))
	if not glowing(b):return
	for i in 9:
		var along := 28.+i*20.
		var dust := hit+light_at*along+light_at.orthogonal()*sin(i*7.2)*13.
		Ink.drop(v,dust,Color(BRASS,.65-shine*.19),1.4+i%3*.55)

func glint(v,b) -> void:
	var toward: float=(b.WINDOW-b.center).angle()
	var at: Vector2=b.nail()
	var ready:=glowing(b)
	var color:=Color("#fffbc4") if ready else BRASS
	v.draw_arc(b.center,b.RADIUS+7,toward-BAND,toward+BAND,28,color,2.3,true)
	for sign_ in [-1,1]:
		Ink.drop(v,b.center+Vector2.from_angle(toward+sign_*BAND)*(b.RADIUS+7),color,3.)
	if ready:
		Light.wash(v,at,Vector2(43,43),0.,Color("#ffe69ebd"))
		Light.wash(v,at,Vector2(65,4),.38,Color("#fff5bdaa"))
		for i in 4:
			var dir:=Vector2.from_angle(.38+PI*.5*i)
			var side:=dir.orthogonal()*2.
			v.draw_colored_polygon(PackedVector2Array([at+side,at+dir*(21. if i%2==0 else 15.),at-side]),Color("#fffce8"))
	else:
		v.draw_circle(at,8,Color("#674023c1"),true,-1,true)
		v.draw_arc(at,8,0,TAU,20,BRASS,1.4,true)
		v.draw_circle(at,2.8,BRASS,true,-1,true)

func instructions(v,b,on_mark:bool) -> void:
	var ready:=glowing(b)
	var pressing:=holding(b)
	var hint:String=b.words
	if on_mark: hint="碗稳了。把铜钉转向左上角的窗光。"
	if pressing: hint="看碗沿。等铜钉闪光，再轻轻松手。"
	if ready: hint="就是这道光。松手吧。" if pressing else "铜钉亮了。就照爹常放的样子，扣在这儿。"
	v.label_text(Vector2(33,482),hint,19,v.CREAM,true)
	var move:="点水印或拖碗底　·　方向键挪碗"
	if on_mark:move="点左上方的窗光，或捏住铜钉转碗　·　R 旋转"
	if ready:move="点碗底或按 E 放下"
	if pressing:move="松得早了，还能接着转。"
	v.label_text(Vector2(34,515),move,15,v.MINT)
	var at:=PRESS.get_center()
	if pressing or ready or b.touch.hover==b.touch.PRESS: Light.wash(v,at,Vector2(133,41),0.,Color(BEAM,.27 if ready else .10))
	if ready: v.wick_cursor(at-Vector2(86,0))
	var words := "按住空格迎光"
	if pressing: words = "松手放下" if ready else "等铜钉发亮"
	elif ready: words = "E　轻轻放下"
	v.center(at+Vector2(3,6),words,19,BRASS if ready else v.CREAM,true)
	v.draw_line(at+Vector2(-70,19),at+Vector2(70,19),Color(BRASS,.57 if ready else .24),1.)
