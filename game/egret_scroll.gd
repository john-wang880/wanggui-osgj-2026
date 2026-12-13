extends RefCounted

# A mounted print is a view of the selected page, including the player's
# own brush marks. Never copy it into another save slot or add a new fact.
const PAPER:=preload("res://assets/piling_paper.webp")
const WASH:=preload("res://town_chart_art.gd")
const INK:=Color("#363a32")
const TEAL:=Color("#1f443e")
const HEMP:=Color("#d4b272")
const CRIMSON:=Color("#ac3825")
const FRAME:=Rect2(0,0,960,540)
const OPEN:=Rect2(568,474,171,44)
const SHIFT:=Vector2(12,28)

static func margin(v,x:float,side:float)->void:
	v.draw_rect(Rect2(x-35,0,70,540),TEAL)
	for i in 22:
		var y:=27.*i-16.
		for j in 3:
			var p:=Vector2(x+(j-1)*22,y+abs(j-1)*13.5)
			for k in 3:
				v.draw_arc(p,7.+k*2.,PI+.15,TAU-.15,13,Color("#dcc17b40"),.9,true)
		v.draw_circle(Vector2(x,y-2),1.3,Color("#dabb7655"),true,-1,true)
	for dx in [-33,-30,28,31,35]:
		var p:float=x+side*dx
		v.draw_line(Vector2(p,0),Vector2(p,540),HEMP,1.4 if dx==35 else .9,true)
	WASH.mist(v,Rect2(x-35,0,70,540),Color("#071c1f87"),Color("#071c1f00"),true)

static func scroll(v,g,pad)->void:
	v.draw_rect(FRAME,Color("#eee0bd"))
	v.draw_texture_rect(PAPER,Rect2(-59,-46,1080,624),false,Color("#ffefd7"))
	WASH.mist(v,Rect2(0,353,960,187),Color("#3b745500"),Color("#59956a4b"))
	WASH.mist(v,Rect2(0,0,960,143),Color("#f5b87f41"),Color("#bd793000"))
	margin(v,35.,1.)
	margin(v,925.,-1.)
	v.draw_rect(Rect2(83,14,794,512),Color("#7e562862"),false,1.,true)
	pad.bank.paint(v,pad,SHIFT)
	pad.picture(v,SHIFT)
	var pose:=int(pad.sheet.pose)
	var title:String=pad.NAMES[pose]
	for i in title.length():
		v.journal_label(Vector2(802,85+i*34),title[i],27,INK,true)
	var site:String=g.skiff.bird.PLACES[clampi(int(pad.sheet.perch),0,3)]
	for i in site.length():
		v.journal_label(Vector2(775,82+i*21),site[i],16,Color("#5b5a49"),true)
	v.draw_set_transform(Vector2(817,221),-.07)
	v.draw_rect(Rect2(-15,-15,30,30),CRIMSON)
	v.draw_rect(Rect2(-12.5,-12.5,25,25),Color("#ffd6a3ca"),false,1.1)
	v.center(Vector2(0,7),"澄",20,Color("#ffebbf"),true)
	v.draw_set_transform(Vector2.ZERO)
	v.journal_label(Vector2(118,468),"三岔水　·　白鹭小像",16,Color("#68634d"),true)

static func key(pad,g,k:Key,down:bool)->void:
	if not down:return
	if k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W]:pad.select_page(g,-1)
	elif k in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]:pad.select_page(g,1)
	elif k in [KEY_ESCAPE,KEY_Q,KEY_P,KEY_E,KEY_ENTER,KEY_V,KEY_SPACE]:pad.mode="album"

static func pointer(pad,g,e:InputEventMouse)->void:
	if not e is InputEventMouseButton or not e.pressed:return
	match e.button_index:
		MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT:pad.mode="album"
		MOUSE_BUTTON_WHEEL_UP:pad.select_page(g,-1)
		MOUSE_BUTTON_WHEEL_DOWN:pad.select_page(g,1)
