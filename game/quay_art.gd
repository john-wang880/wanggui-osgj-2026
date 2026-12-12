extends "res://dye_rack_art.gd"

const QUAY=preload("res://inner_quay.gd")
static var FITTINGS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_lamp_seat.png")
static var QUAY_WINDOW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_window.png")
const BRASS=Color("#b69560")
const BLUE_EDGE=Color("#3b656c")

func fixed_lamp(at:Vector2,factor:float)->void:
	draw_set_transform(at,0,Vector2.ONE*factor)
	draw_rect(Rect2(-24,-8,48,12),Color("#5b4532"))
	draw_rect(Rect2(-23,-10,46,7),BRASS)
	for x in [-19,18]:
		for y in [-8,-4]:draw_circle(Vector2(x,y),1.7,Color("#41372e"))
	draw_rect(Rect2(-12,-38,24,28),Color("#43382e"))
	draw_rect(Rect2(-9,-36,18,22),Color("#e4ab55"))
	draw_line(Vector2(0,-36),Vector2(0,-12),Color("#715234"),2)
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-37),Vector2(-9,-44),Vector2(9,-44),Vector2(16,-37)]),Color("#77604a"))
	draw_arc(Vector2(0,-43),5,PI,TAU,12,BRASS,2,true)
	draw_set_transform(Vector2.ZERO)

func quay_boat_frame(box:Rect2)->void:
	draw_texture_rect(QUAY.BOAT,box,false)
	var canopy:=PackedVector2Array()
	for part in [Vector2(.661,.309),Vector2(.674,.246),Vector2(.691,.208),Vector2(.709,.209),Vector2(.731,.265),Vector2(.745,.369),Vector2(.750,.476),Vector2(.751,.633)]:
		canopy.append(box.position+part*box.size)
	draw_polyline(canopy,BLUE_EDGE,maxf(2,box.size.x*.010),true)
	draw_line(box.position+Vector2(.751,.632)*box.size,box.position+Vector2(.942,.55)*box.size,BLUE_EDGE,maxf(2,box.size.x*.009),true)
	fixed_lamp(box.position+box.size*Vector2(.188,.589),box.size.x/1450.0)

func quay_grate(at:Vector2,open:bool)->void:
	var span:=13.0 if open else 62.0
	for i in range(7):
		var x:=at.x+span*i/6
		draw_line(Vector2(x,at.y),Vector2(x,at.y-47),Color("#4c3728"),4,true)
		draw_line(Vector2(x+1,at.y-1),Vector2(x+1,at.y-46),Color("#9b7950"),1,true)
	draw_line(at-Vector2(2,20),at+Vector2(span+2,-20),Color("#6b5139"),5,true)

func quay_field()->void:
	if g.bamboo_inlet.waits(g):g.bamboo_inlet.quay_boat(self)
	quay_grate(Vector2(1395,230),g.world.get("quay_unlatched",false))
	if not QUAY.moored(g.world):return
	quay_boat_frame(Rect2(643,747,596,199))
	draw_polyline(PackedVector2Array([Vector2(729,852),Vector2(817,831),Vector2(872,747),Vector2(870,711)]),Color("#b39969"),3,true)
	draw_line(Vector2(872,717),Vector2(882,735),Color("#bca474"),2,true)
	draw_set_transform(Vector2(883,737),-.16)
	draw_rect(Rect2(-12,-4,25,15),Color("#c29660"))
	if g.world.get("quay_tag_reverse",false):
		for y in [0,3,6]:draw_line(Vector2(-8,y),Vector2(3,y),Color("#68523e"),1.2)
	else:draw_line(Vector2(-7,2),Vector2(6,3),Color("#766044"),2)
	draw_set_transform(Vector2.ZERO)

func quay_page()->void:
	var action=g.quay
	var title:="";var words:String=action.clue(g);var controls:=""
	match action.page:
		"tea_sill":
			title="茶铺后窗"
			draw_texture_rect(QUAY_WINDOW,Rect2(0,0,960,465),false)
			if QUAY.moored(g.world):quay_boat_frame(Rect2(128,177,740,247))
			var level:=251 if action.raised else 207
			for x in [0,240,480,720]:
				draw_texture_rect_region(ROOMS,Rect2(x,level,240,410-level),Rect2(826,922,190,82))
			draw_rect(Rect2(0,level,960,410-level),Color("#2719106d"))
			draw_texture_rect_region(FITTINGS,Rect2(0,level,960,27),Rect2(21,718,745,62))
			for x in [0,919]:draw_texture_rect_region(Scenery.fetch("quay"),Rect2(x,0,41,level),Rect2(688,108,41,159))
			if words.is_empty():words="脚跟提起来，仍要越过这道厚窗沿。" if action.raised else "后窗有股水气。阿澄把手搁在茶伯平日倚着的窗沿上。"
			controls="W　踮脚　　S　站定　　R　瞧一眼"
		"quay_tag":
			title="系在船沿的小木牌"
			draw_texture_rect_region(QUAY_WINDOW,Rect2(0,0,960,406),Rect2(113,420,1265,513))
			draw_set_transform(Vector2(479,202),.025 if action.turned else -.045)
			draw_rect(Rect2(-220,-117,450,240),Color("#172e2880"))
			draw_texture_rect_region(FITTINGS,Rect2(-225,-124,450,240),Rect2(45,361,650,328))
			draw_rect(Rect2(-225,-124,450,240),Color("#c4a476a8"))
			draw_circle(Vector2(-179,-88),10,Color("#48382a"))
			draw_polyline(PackedVector2Array([Vector2(-190,-213),Vector2(-176,-100),Vector2(-179,-87),Vector2(-184,-94),Vector2(-203,-213)]),Color("#8b734e"),5,true)
			if action.turned:
				label_text(Vector2(-133,-33),"借青篷一只",36,Color("#493b2c"),true)
				label_text(Vector2(-112,23),"收工系回内埠",25,Color("#493b2c"),true)
				label_text(Vector2(86,77),"沈",30,Color("#493b2c"),true)
			else:label_text(Vector2(-94,38),"陈　家",66,Color("#43362a"),true)
			draw_set_transform(Vector2.ZERO)
			if words.is_empty():words="上回翻过来的那一面还朝外。末尾的「沈」字微微洇开了。" if action.turned else "绳穿在一角。风一吹，牌背就在船板上轻轻磕一下。"
			controls="E　翻面　　R　辨字"
		"quay_bench":
			title="泊位前的矮木案"
			if QUAY.moored(g.world):
				if action.seat_close:draw_texture_rect_region(FITTINGS,Rect2(0,0,960,403),Rect2(784,318,865,365))
				else:draw_texture_rect_region(FITTINGS,Rect2(0,0,960,403),Rect2(0,56,1672,702))
				if action.aligned and not action.seat_close:
					draw_set_transform(Vector2(237,304),0,Vector2(1,.16));draw_circle(Vector2.ZERO,127,Color("#382b2166"),true,-1,true);draw_set_transform(Vector2.ZERO)
					draw_texture_rect(g.landing.FLOAT,Rect2(42,133,384,184),false)
			else:draw_texture_rect(QUAY_WINDOW,Rect2(0,0,960,403),false)
			if words.is_empty():words="船头的灯架贴着船板。眼前这张矮案磨得平平的。" if QUAY.moored(g.world) else "缆绳离了桩，平静的水面一直铺到木案前。"
			if QUAY.moored(g.world):
				controls="R　"+("抬头看全貌" if action.seat_close else "俯身看钉脚")
				if QUAY.holds_lamp(g.world):controls+="　　 E　"+("拿回旧灯" if action.aligned else "把旧灯搁到案沿")
	rect(0,403,960,137,Color("#1a302e"))
	label_text(Vector2(32,436),title,19,GOLD,true)
	label_text(Vector2(32,472),words,18,CREAM)
	label_text(Vector2(33,514),controls,15,MINT)
	label_text(Vector2(708,514),"H　想一想　　 Esc　起身",14,MINT)
