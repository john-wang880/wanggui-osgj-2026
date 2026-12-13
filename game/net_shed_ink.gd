extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Mist:=preload("res://town_chart_art.gd")
const SHADOW:=preload("res://assets/foot_shadow.tres")
const CREAM:=Color("#fff3d7")
const JADE:=Color("#adf8df")
const GOLD:=Color("#ffd589")
const NIGHT:=Color("#101e1e")
static var STONES:Texture2D:
	get:return preload("res://painting_cache.gd").fetch("res://assets/net_shed_stones.png")

static func shadow(v,point:Vector2,span:Vector2)->void:
	v.draw_texture_rect(SHADOW,Rect2(point-span,span*2.),false)

static func shelf(v,g,at:Vector2)->void:
	v.draw_texture_rect(STONES,Rect2(0,0,960,540),false)
	shadow(v,at+Vector2(-74,108),Vector2(162,23))
	var sun:=Vector2(-78,18)
	var shade:=Color("#251e1950")
	for i in 2:
		var end:=at+Vector2(-144 if i==0 else 47,109)
		v.draw_line(end,end+sun,shade,12,true)
	var a1:=at+Vector2(-164,108)+sun
	v.draw_line(a1,a1+Vector2(228,0),shade,17,true)
	var a:=at-Vector2(163,0)
	var b:=at+Vector2(64,0)
	for i in 2:
		var base:=at+Vector2(-137 if i==0 else 41,2)
		var foot:=base+Vector2(-7 if i==0 else 6,106)
		shadow(v,foot,Vector2(34,8))
		v.timber(base+Vector2(12,-7),foot+Vector2(12,-15),11)
		v.timber(base+Vector2(0,45),base+Vector2(38 if i==0 else -38,0),9)
		v.timber(foot,base,15)
		for j in 4:
			var thread:=base+Vector2(-9,13+j*2.7)
			v.draw_line(thread,thread+Vector2(19,-2),Color("#51321c"),3.1,true)
			v.draw_line(thread,thread+Vector2(19,-2),Color("#ca9050"),1.35,true)
	v.timber(a+Vector2(32,84),b+Vector2(-23,84),9)
	v.timber(a+Vector2(6,-11),b+Vector2(6,-11),10)
	v.timber(a+Vector2(3,-7),b+Vector2(3,-7),11)
	v.timber(a,b,14)
	v.draw_line(a+Vector2(0,-7),b-Vector2(0,7),Color("#e9b562"),1.7,true)
	for i in 12:
		var knot:=a+Vector2(4+i*18,(-3 if i%2 else 1))
		v.draw_line(knot,knot+Vector2(9+sin(i*1.41)*7,cos(i)*.9),Color("#4225139f"),1.,true)
	for i in 4:
		var pin:=a+Vector2([12,25,199,215][i],0)
		v.draw_circle(pin,2.4,Color("#241912"),true,-1,true)
		v.draw_circle(pin-Vector2(.6,.5),1.25,Color("#be8759"),true,-1,true)
	shadow(v,at-Vector2(12,8),Vector2(57,10))
	g.bell_cat.cat_at(v,g.bell_cat.SIT,at-Vector2(0,9),110,false)

static func plait(v,at:Vector2)->void:
	shadow(v,at+Vector2(-8,5),Vector2(107,29))
	var c:=PackedVector2Array([at+Vector2(-79,-18),at+Vector2(61,-24),at+Vector2(79,17),at+Vector2(-61,24)])
	v.draw_colored_polygon(c,Color("#866135"))
	for i in 31:
		var t:=i/30.
		var a:=c[0].lerp(c[1],t)
		var b:=c[3].lerp(c[2],t)
		v.draw_line(a,b,Color("#dbad68") if i%3 else Color("#b78850"),4.,true)
		v.draw_line(a,b,Color("#ffe0a19f"),1.,true)
	for i in 5:
		var t:=i/4.
		var a:=c[0].lerp(c[3],t)
		var b:=c[1].lerp(c[2],t)
		v.draw_line(a,b,Color("#643d24bb"),2.4,true)
		for j in 16:
			var p:=a.lerp(b,(j+(i%2)*.5)/16.)
			v.draw_line(p,p+Vector2(4,-.9),Color("#f2c784"),1.7,true)

static func guide(v,at:Vector2,ready:bool,width:float)->void:
	var tint:=JADE if ready else GOLD
	Light.wash(v,at,Vector2(width*1.5,46),0.,Color(tint,.18))
	var points:=PackedVector2Array()
	for i in 25:
		points.append(at+Vector2.from_angle(.20+2.74*i/24.)*Vector2(width,26))
	v.draw_polyline(points,Color("#392210bb"),4.,true)
	v.draw_polyline(points,tint,1.6,true)
	for point in [points[0],points[-1]]:Ink.drop(v,point,tint,5.)

static func trim(v,c,words:String,how:String)->void:
	Mist.mist(v,Rect2(0,0,960,108),Color(NIGHT,.64),Color(NIGHT,0))
	Ink.wash(v,Vector2(41,21),Vector2(211,88),.82)
	Ink.heading(v,"网棚下的橘子",Vector2(122,45),CREAM)
	Ink.wash(v,Vector2(812,21),Vector2(297,80),.97)
	Ink.action(v,v.g.cat_pounce.BUTTON,"Y","拿起草蚱蜢",false,GOLD)
	Ink.action(v,c.GREET,"P","给它闻闻手",false,CREAM)
	Mist.mist(v,Rect2(0,398,960,94),Color(NIGHT,0),Color(NIGHT,.95))
	Mist.mist(v,Rect2(0,492,960,48),Color(NIGHT,.95),Color("#08181b"))
	Ink.drop(v,Vector2(26,477),GOLD,5.)
	v.label_text(Vector2(39,484),words,19,CREAM,true)
	v.label_text(Vector2(39,518),how,15,GOLD,true)
	Ink.action(v,Rect2(814,488,122,37),"Esc","起身",false,CREAM)
