extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const BIRD:=preload("res://assets/egret_flying.webp")
const BG:=Color("#091e21")
const JADE:=Color("#abd5c9")
const CREAM:=Color("#fff3d7")
const GOLD:=Color("#ffda94")
const LEAVES:=["走街","问路","随身"]
const TRIPS:=["环顾四周","摊开小图","翻开行囊"]
const LEAD:=["看看身边有什么","给想去的地方落个签","把常用的物件系在包边"]
const CLOSE:=Rect2(818,17,128,37)
const TRY:=Rect2(493,401,171,46)
const PLATE:=Rect2(12,64,389,432)
var leaf:=0
var hover:=-1

func open(g)->void:
	g.scene_walk.stop()
	g.release_plank()
	g.moving=false
	g.screen="keyboard"
	leaf=0
	hover=-1
	g.renderer.queue_redraw()

func tab(i:int)->Rect2:
	return Rect2(483+i*134,77,117,49)

func rows(g)->Array:
	match leaf:
		0:
			var look:="I" if g.glance.glance_key(g)==KEY_I else "X"
			return [["WASD","或方向键走动，按住 Shift 快走"],["E   /   R","交谈、动手   /   凑近细看"],["F","切换身边的人或物"],["Y","接话，用 ↑ ↓ 选一句，E 回答"],[look,"环顾四周，选中后按 E 走近"]]
		1:
			return [["M","轻按显示或收起小图"],["按住 M","展开地图，点地面落签"],["Tab","在展开的小图上用方向键选点"],["G","翻到水街图，选想去的地方"],["O","跟着脚印走一段"]]
	var items:=[["Q","打开行囊，选一件拿在手里"],["1   /   2","在行囊里系牢，出门后取用"],["Tab","翻开手记，读一读见闻"],["H","想一想眼前的线索"]]
	if g.notes.has("sketch_fish") or g.notes.has("sketch_pole"):items.append(["V","看随身草图、换图、收好"])
	return items

func launch(g)->void:
	g.screen="walk"
	match leaf:
		0:g.glance.open(g)
		1:g.minimap.fold.open(g.minimap)
		2:
			var item:=showing(g)
			g.pocket.open(g)
			g.focus=maxi(0,g.menu_items().find(item))

func key(g,k:Key)->void:
	match k:
		KEY_F1,KEY_ESCAPE:g.screen="walk"
		KEY_LEFT,KEY_A:leaf=posmod(leaf-1,3)
		KEY_RIGHT,KEY_D:leaf=(leaf+1)%3
		KEY_E,KEY_ENTER,KEY_SPACE:launch(g)
		KEY_TAB:g.screen="walk";g.open_book()
		KEY_G:g.screen="walk";g.open_chart()
		KEY_H:g.screen="walk";g.open_book();g.show_hint(false)
		KEY_Q:g.screen="walk";g.pocket.open(g)
		KEY_X,KEY_I:
			if k==g.glance.glance_key(g):
				g.screen="walk"
				g.glance.open(g)
	hover=-1

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	var hit:=-1
	for i in 3:
		if tab(i).has_point(p):hit=i
	if TRY.has_point(p) or PLATE.has_point(p):hit=3
	if CLOSE.has_point(p):hit=4
	if hover!=hit:
		hover=hit
		g.renderer.queue_redraw()
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
	match hit:
		0,1,2:leaf=hit
		3:launch(g)
		4:g.screen="walk"
	g.renderer.queue_redraw()

func showing(g)->String:
	var choices:Array=g.carried_items()
	var active:String=g.Story.ITEMS.get(g.active,"空手")
	if active!="空手" and choices.has(active):return active
	return choices.back()

func painting(v,g)->void:
	v.draw_rect(Rect2(0,0,960,540),BG)
	var picture:Texture2D
	var source:Rect2
	match leaf:
		0:
			picture=g.home_window.VIEW
			source=Rect2(148,0,765,810)
		1:
			picture=preload("res://family_river_map.gd").MAP
			source=Rect2(95,0,850,900)
		2:
			picture=g.pocket.CLOTH
			source=Rect2(96,0,765,810)
	v.draw_texture_rect_region(picture,Rect2(0,0,510,540),source,Color("#cee0cb"))
	if leaf==2:
		g.pocket.symbol(v,showing(g),Vector2(204,207),Vector2(257,239))
	var clear:=Color(BG,0)
	Mist.mist(v,Rect2(270,0,241,540),clear,BG,true)
	Mist.mist(v,Rect2(0,0,511,155),Color(BG,.89),clear)
	Mist.mist(v,Rect2(0,248,511,245),clear,BG)
	v.draw_rect(Rect2(0,493,511,47),BG)
	if leaf==0:
		v.draw_texture_rect(BIRD,Rect2(210,112,119,111),false)

	v.label_text(Vector2(45,51),v.place_title(),17,JADE,true)
	Ink.wash(v,Vector2(167,431),Vector2(366,112),.67)
	v.label_text(Vector2(48,432),TRIPS[leaf],36,CREAM,true)
	var detail:String=LEAD[leaf]
	if leaf==2:
		var item:=showing(g)
		detail="两手空空，布囊里还没有东西" if item=="空手" else "随身带着　·　"+item
	v.label_text(Vector2(49,469),detail,17,JADE)
	v.Dusk.sprig(v,Vector2(214,419),1.,GOLD)

func draw(v,g)->void:
	painting(v,g)
	Ink.heading(v,"水街行笺",Vector2(673,48),GOLD)
	Ink.action(v,CLOSE,"Esc","回去",hover==4,JADE)
	for i in 3:
		var middle:=tab(i).get_center()
		var current:=i==leaf
		var tint:=GOLD if current else (CREAM if hover==i else JADE)
		if current:
			Ink.Light.wash(v,middle,Vector2(86,39),0.,Color(GOLD,.15))
			for side in [-1,1]:
				Ink.drop(v,middle+Vector2(37*side,0),GOLD,4.)
		v.center(middle+Vector2(0,7),LEAVES[i],22,tint,true)
	var at:=Vector2(479,134)
	v.Hud.underline(v,at,400)
	var list:=rows(g)
	for i in list.size():
		var row:Vector2=Vector2(538,178+i*46)
		v.center(row,list[i][0],17,GOLD,true)
		v.label_text(row+Vector2(70,0),list[i][1],18,CREAM)
	v.Hud.underline(v,Vector2(479,390),400)
	Ink.action(v,TRY,"E","试一试",hover==3,GOLD)
	v.label_text(Vector2(713,425),"←   →     翻页",17,JADE,true)
	var aside:String=["点地面走动，点人交谈。","途中想停步，按方向键就好。","把物件拖到包边，出门就能随手取用。"][leaf]
	v.center(Vector2(680,497),aside,15,JADE)
