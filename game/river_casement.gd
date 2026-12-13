extends RefCounted

# The upper fret, shadow and raised edge move together. Keep their geometry
# independent of the view so both the real sill and the sketch can use it.
const SCALE := Rect2(742,443,204,35)
const NIGHT := Color("#0a2223")
const PALE := Color("#fff3d9")
const GOLD := Color("#ffda92")
const CELADON := Color("#bce1cf")
const Quay := preload("res://quay_ink.gd")
const Ink := preload("res://glance_ink.gd")
const Mist := preload("res://town_chart_art.gd")
static var fret:Array[Rect2]=[]

# Local coordinates relative to the cuff, excluding the empty sky on the
# upper left of the sprite. Starting anywhere else still pans the window.
const CLOTH := Rect2(-93,-133,148,135)
const HEM := [Vector2(-45,-96),Vector2(56,-141),Vector2(64,-74),Vector2(-6,-51),Vector2(-48,-75)]
static func cuff(h)->Vector2:
	return Vector2(127,443)+Vector2(3*sin(h.age*4.4),2*cos(h.age*4.4))

static func on_scarf(h,p:Vector2)->bool:
	var point:Vector2=(p-cuff(h)).rotated(-.08*sin(h.age*4.4))
	return Geometry2D.is_point_in_polygon(point,PackedVector2Array(HEM))

static func scarf(v,g,h)->void:
	var palm:=cuff(h)
	var tilt:=.08*sin(h.age*4.4)
	if h.guiding():
		var aim:Vector2=h.hover.clamp(Vector2(18,69),Vector2(938,420))
		palm.x+=clampf((aim.x-140.)*.12,-18.,95.)
		palm.y-=(420.-aim.y)*.042
		tilt+=clampf((aim.x-210.)*.00063,-.14,.43)
		var site:int=h.site_at(g,h.hover)
		if site>=0 and not h.behind_wood(h.place(g,site)):
			Ink.ring(v,h.place(g,site),GOLD)
		elif not h.behind_wood(h.hover):
			Ink.drop(v,aim,Ink.SHADOW,7.)
			Ink.drop(v,aim,PALE,5.)
	v.draw_set_transform(palm,tilt)
	v.draw_texture_rect(h.KERCHIEF,CLOTH,false)
	v.draw_set_transform(Vector2.ZERO)

static func at_mark(p:Vector2) -> float:
	return clampf((p.x-SCALE.get_center().x)/87.,-1.,1.)

static func build() -> void:
	for j in range(-2,12):
		var x:=j*100.
		fret.append(Rect2(x-3.,-2,6,88))
		for edge in [x,x+24,x+70]:
			fret.append(Rect2(edge,48,5,21))
		fret.append(Rect2(x,65,29,5))
		fret.append(Rect2(x+46,65,29,5))
		fret.append(Rect2(x+46,65,5,23))
	fret.append(Rect2(-180,41,1320,10))
	fret.append(Rect2(-180,82,1320,10))

# Paint one material at a time. Interleaving grain, edge and shadow for each
# small bar used to flush the renderer three times per bar.
static func frame(v,h) -> void:
	if fret.is_empty():build()
	var rails:Array[Rect2]=h.mullions()
	rails.append(Rect2(-5,-2,21,434))
	rails.append(Rect2(944,-2,21,434))
	rails.append(Rect2(-1,414,962,26))
	var shift:=Vector2(h.near_shift(),0)
	var timber:Texture2D=h.TIMBER
	for piece in rails:v.draw_rect(Rect2(piece.position+Vector2(5,3),piece.size),Color("#190f0b80"))
	v.draw_set_transform(shift)
	for piece in fret:v.draw_rect(Rect2(piece.position+Vector2(2,3),piece.size),Color("#1b131380"))
	for piece in fret:v.draw_texture_rect_region(timber,piece,h.WOOD_GRAIN,Color("#866f5d"))
	v.draw_set_transform(Vector2.ZERO,PI*.5)
	for piece in rails:
		if piece.size.x<piece.size.y:
			var turn:=Rect2(piece.position.y,-piece.end.x,piece.size.y,piece.size.x)
			v.draw_texture_rect_region(timber,turn,h.WOOD_GRAIN,Color("#957968"))
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect_region(timber,rails.back(),h.WOOD_GRAIN,Color("#987e69"))
	for piece in rails:
		for side in [-1,1]:
			var x:float=piece.get_center().x+side*(piece.size.x*.5-1.)
			v.draw_rect(Rect2(x,0,1.,414.),Color("#c5935d70"))
		if piece.size.x<30. or piece.size.x>80.:continue
		v.draw_rect(Rect2(piece.position.x+7,1,2,413),Color("#200f0caa"))
		v.draw_rect(Rect2(piece.position.x+9,1,1,413),Color("#d2a87966"))
		v.draw_rect(Rect2(piece.end.x-8,1,2,413),Color("#1e0d0cb6"))
		v.draw_rect(Rect2(piece.end.x-6,1,1,413),Color("#d2a8795c"))
	for y in [42,83,415,421]:
		v.draw_rect(Rect2(0,y,960,1),Color("#deb07599"))
	Mist.mist(v,Rect2(0,418,960,22),Color(NIGHT,0),NIGHT)

static func command(v,h,box:Rect2,key:String,word:String,tint:Color) -> void:
	var hot:=box.has_point(h.hover)
	var area:=box
	area.position.y+=9 if box.position.y>=479 else 2
	Ink.action(v,area,key,word,hot,tint)

# A moving brass eye along the sill. Its three long notches match the
# actual endpoints and neutral lean, regardless of the display scale.
static func rail(v,h,guiding:bool) -> void:
	var at:=SCALE.get_center()+Vector2(h.lean*87.,0)
	var center:=SCALE.get_center()
	v.draw_line(center-Vector2(87,0),center+Vector2(87,0),Color(CELADON,.36),1.2,true)
	for i in range(-6,7):
		var pos:=center+Vector2(i*14.5,0)
		if i%6==0:Ink.drop(v,pos,CELADON,4.5)
		else:v.draw_line(pos-Vector2(0,2),pos+Vector2(0,2),Color(CELADON,.51),1.,true)
	if guiding:Ink.ring(v,at,GOLD)
	else:
		v.draw_circle(at,9.,NIGHT,true,-1,true)
		v.draw_arc(at,8.,0,TAU,24,GOLD,1.2,true)
	Ink.drop(v,at,GOLD,5.5)

static func ledge(v,h,line:String) -> void:
	# Shade the grain below the window, without tinting the clues in the water.
	v.draw_texture_rect_region(h.TIMBER,Rect2(0,440,960,100),h.WOOD_GRAIN,Color("#aa9787"))
	Mist.mist(v,Rect2(0,440,960,100),NIGHT,Color("#051c20d4"))
	Ink.wash(v,Vector2(110,503),Vector2(544,78),.49)
	Ink.drop(v,Vector2(29,460),GOLD,5.)
	v.label_text(Vector2(44,467),line,20,PALE,true)
	v.draw_line(Vector2(29,480),Vector2(149,480),Color(GOLD,.60),1.,true)
	Quay.tide(v,Vector2(161,479),1.,GOLD)

static func draw(v,g,h,line:String) -> void:
	var lamp:bool=h.rigged(g)
	var wave:bool=h.signalling or h.can_call(g)
	Mist.mist(v,Rect2(0,0,960,85),Color("#051819f6"),Color(NIGHT,0))
	Ink.wash(v,Vector2(75,27),Vector2(164,46),.83)
	Ink.drop(v,Vector2(28,30),GOLD,6)
	v.label_text(Vector2(43,38),"临河后窗",22,PALE,true)
	v.label_text(Vector2(147,37),"西渡",16,CELADON,true)
	Ink.wash(v,Vector2(895,34),Vector2(119,45),.82)
	if h.guiding():
		v.center(h.EXIT.get_center()+Vector2(0,5),"Esc　收手",16,PALE,true)
		ledge(v,h,line)
		v.label_text(Vector2(29,512),"对准景物，松手指给沈娘看。",17,CELADON,true)
		return
	var memory=g.kite.memory
	if memory.available(g,h):memory.heading(v,h)
	v.center(h.EXIT.get_center()+Vector2(0,5),"Esc　回窗前" if memory.active else "Esc　离窗",16,GOLD if h.EXIT.has_point(h.hover) else PALE,true)
	if not memory.active and g.ticket_light.source_at(g)!="":command(v,h,g.ticket_light.ENTRY,"L","举起渡条",GOLD)
	ledge(v,h,line)
	var guiding:bool=(h.sliding and h.grip) or SCALE.has_point(h.hover)
	rail(v,h,guiding)
	for i in 2:
		var box:Rect2=[h.LEFT,h.RIGHT][i]
		var hot:=box.has_point(h.hover)
		var tint:=GOLD if hot else CELADON
		if hot:Ink.wash(v,box.get_center(),Vector2(82,36),.8)
		v.center(box.get_center()+Vector2(0,13),["←  向左探","向右探  →"][i],17,tint,true)
	if memory.active:
		v.center(Vector2(427,512),"点纸燕细看",16,CELADON)
		command(v,h,h.WAVE,"R","再看一遍",CELADON)
		command(v,h,h.LOOK,"E","看纸燕",GOLD)
		return
	command(v,h,g.window_study.ENTRY,"N","画窗景",CELADON)
	v.center(Vector2(491,512),"沿刻线左右拖动" if guiding else ("拖动红帕指路" if h.signalling else "拖动窗景　点按细看"),15,Color("#aeccbb"),true)
	if lamp:
		command(v,h,h.WAVE,"G","看网里的灯" if g.world.get("landing_in_net",false) else "给沈娘引网",GOLD)
	elif wave:
		command(v,h,h.WAVE,"R","放下帕子" if h.signalling else "扬起红帕",Color("#ffba96"))
	var action:String=["看岸上","看桩边","看远光"][h.aimed_site()]
	if h.signalling:action=["指向埠头","指向桩边","指向远光"][h.aimed_site()]
	command(v,h,h.LOOK,"E",action,GOLD)
