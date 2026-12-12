extends "res://lamp_art.gd"

static var LOCK_BACK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/hinge_lock.webp")

func pin_ellipse(at:Vector2,radii:Vector2,col:Color)->void:
	var pts:=PackedVector2Array()
	for i in 32:pts.append(at+Vector2(cos(i*TAU/32)*radii.x,sin(i*TAU/32)*radii.y))
	draw_colored_polygon(pts,col)

func keeper(at:Vector2,front:bool)->void:
	if front:
		draw_polyline(PackedVector2Array([at+Vector2(-9,-11),at+Vector2(-5,-19),at+Vector2(4,-20),at+Vector2(10,-9)]),Color("#b3ae96"),4,true)
		draw_line(at+Vector2(8,-10),at+Vector2(9,14),Color("#4d5045"),4,true)
		return
	var edge:=PackedVector2Array([at+Vector2(-24,48),at+Vector2(-19,-18),at+Vector2(-12,-34),at+Vector2(2,-38),at+Vector2(22,-32),at+Vector2(31,-17),at+Vector2(29,41),at+Vector2(13,48)])
	draw_colored_polygon(edge,Color("#3c443e"))
	draw_colored_polygon(PackedVector2Array([edge[1],edge[2],edge[3],edge[4],at+Vector2(10,-24),at+Vector2(-9,-18)]),Color("#b7b49c"))
	draw_colored_polygon(PackedVector2Array([at+Vector2(13,-23),edge[4],edge[5],edge[6],edge[7]]),Color("#707465"))
	pin_ellipse(at,Vector2(13,20),Color("#232f2c"));pin_ellipse(at+Vector2(-2,1),Vector2(8,15),Color("#514d40"))
	var shoe:=Rect2(at+Vector2(-31,37),Vector2(73,16))
	draw_rect(shoe,Color("#555b4c"));draw_line(shoe.position,shoe.position+Vector2(72,-1),Color("#a6a58d"),2,true)
	for dx in [-21,29]:
		pin_ellipse(at+Vector2(dx,44),Vector2(4,3),Color("#c1b89d"));draw_line(at+Vector2(dx-2,45),at+Vector2(dx+2,42),Color("#53564a"),1.4,true)

func hinge_pin_page()->void:
	draw_texture_rect(LOCK_BACK,Rect2(0,0,960,403),false)
	var play=g.board
	var high:=Vector2(566,207-29*(1.0-float(play.displayed_level)))
	var low:=Vector2(397,207)
	var t:float=play.displayed_tip
	var tip:=lerpf(361,548,minf(1,t)) if t<=1 else lerpf(548,650,t-1)
	var heel:=Vector2(tip-272,207)
	for at in [low,high]:keeper(at,false)
	var fixed:=Vector2(227,304);pin_ellipse(fixed,Vector2(12,7),Color("#4c5247"))
	for i in 18:
		var u:=float(i)/17
		var at:=fixed.lerp(heel,u)+Vector2(0,sin(u*PI)*(31+absf(heel.x-fixed.x)*.13))
		pin_ellipse(at,Vector2(7,4.2) if i%2==0 else Vector2(3.9,6),Color("#404a43"))
		pin_ellipse(at,Vector2(3.4,1.8) if i%2==0 else Vector2(1.8,3),Color("#a69e85"))
	draw_line(heel+Vector2(1,7),Vector2(tip+2,213),Color("#333b33"),18,true)
	draw_line(heel,Vector2(tip-6,207),Color("#696f61"),16,true)
	draw_line(heel+Vector2(0,-4),Vector2(tip-8,203),Color("#adae9b"),4,true)
	draw_colored_polygon(PackedVector2Array([Vector2(tip-9,199),Vector2(tip+1,204),Vector2(tip+1,211),Vector2(tip-9,215)]),Color("#8f9282"))
	pin_ellipse(heel,Vector2(8,14),Color("#454c43"));pin_ellipse(heel-Vector2(1,2),Vector2(5,9),Color("#8c8f7c"))
	if tip>low.x:keeper(low,true)
	if tip>high.x:keeper(high,true)
	rect(0,397,960,143,Color("#192f2df9"))
	label_text(Vector2(35,431),"后渠 · 短链销",19,GOLD,true)
	var words:String=play.pin_words
	if words=="":words="销子横穿了两只铁耳。板脚这下压得牢。" if play.locked(g.world) else ("茶伯抵住了板，两个孔正对着。" if play.helping(g.world) else "石头上一个孔，板脚上也有一个。销子从左边穿。")
	label_text(Vector2(35,470),words,21,CREAM)
	var controls:="E / Esc　起身过渠" if play.locked(g.world) else "D　往右送销　 A　抽回　 S　压平板脚　 W　松手　 R　细看　 Esc　起身"
	label_text(Vector2(35,514),controls,16,MINT)
