extends RefCounted

const Lamp := preload("res://dusk_lamp.gd")
const Brush := preload("res://assets/wg-brush.ttf")
const Glance := preload("res://glance_ink.gd")
const PAPER := Color("#fff4d8")
const GOLD := Color("#ffda91")
const JADE := Color("#bbd4c9")
const FRAME := Rect2(0,0,960,540)
const FULL := Rect2(48,319,294,36)
const TITLE := Rect2(48,319,294,42)
const CHAPTER := Rect2(58,188,292,37)
const PAUSE := Rect2(58,204,292,40)
const BOAT := Rect2(58,191,292,40)
const KEEP := Rect2(332,232,296,46)

static func script(v,p:Vector2,word:String,size:int,color:Color) -> void:
	v.draw_string(Brush,p+Vector2(1,4),word,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("#071b1c8a"))
	v.draw_string(Brush,p,word,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

static func stamp(v,p:Vector2) -> void:
	v.draw_set_transform(p,-.035)
	v.draw_rect(Rect2(0,0,36,37),Color("#b7402f"))
	v.draw_rect(Rect2(2,2,32,33),Color("#ffdeafda"),false,1.1)
	for i in 4:
		v.draw_string(Brush,Vector2(3+(i%2)*15,16+(i/2)*15),"柳桥雨歇"[i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,PAPER)
	v.draw_set_transform(Vector2.ZERO)

static func sprig(v,p:Vector2,side:float,color:Color) -> void:
	v.draw_set_transform(p,0.,Vector2(side,1.))
	var branch:=PackedVector2Array([Vector2(1,0),Vector2(9,3),Vector2(19,3),Vector2(31,0),Vector2(48,-1)])
	v.draw_polyline(branch,color,1.2,true)
	for i in 3:
		var b:=branch[i+1]
		var h:=4. if i==1 else -5.
		v.draw_colored_polygon(PackedVector2Array([b,b+Vector2(5,h),b+Vector2(13,h*1.4),b+Vector2(7,h*.45)]),color)
	Glance.drop(v,Vector2(51,-1),color,2.8)
	v.draw_set_transform(Vector2.ZERO)

static func choices(v,g) -> void:
	var box:Rect2=v.front_menu_box()
	var list:Array=g.menu_items()
	for i in list.size():
		var selected:bool=g.focus==i
		var at:=box.get_center()+Vector2(0,box.size.y*i-1)
		var size:=21 if selected else 18
		var label:String=list[i]
		var half:float=v.SERIF.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
		if selected:
			for side in [-1.,1.]:
				sprig(v,at+Vector2((half+14)*side,0),side,GOLD)
		v.center(at+Vector2(0,7),label,size,GOLD if selected else Color("#e0e7d9"),true)

static func title(v,g) -> void:
	var view:Texture2D=Lamp.FerryView.VIEW
	v.draw_texture_rect(view,FRAME,false,Color("#7fabb7"))
	v.draw_rect(FRAME,Color("#072e3c35"))
	if not g.dusk_lamp.notes.open:v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,700,540),false)
	# A single warm window across the water echoes the wick in the float.
	var window:=Vector2(778,132)
	Lamp.halo(v,window,Vector2(104,115),.43)
	v.draw_texture_rect_region(view,Rect2(771,118,14,26),Rect2(1156.5,177,21,39))
	Lamp.halo(v,window,Vector2(31,37),.36)
	if g.dusk_lamp.notes.open:
		g.dusk_lamp.notes.shore(v)
		return
	script(v,Vector2(50,187),"望",145,PAPER)
	script(v,Vector2(185,203),"归",139,PAPER)
	stamp(v,Vector2(305,65))
	v.center(Vector2(195,251),"木 托 上 的 灯",23,GOLD,true)
	for side in [-1,1]:
		v.draw_line(Vector2(195+side*91,242),Vector2(195+side*137,242),Color("#d2b78096"),1.)
		Glance.drop(v,Vector2(195+side*91,242),GOLD,3.5)
	if g.screen=="overwrite":return
	var display:Rect2=g.picture.TITLE
	Glance.wash(v,display.get_center(),Vector2(143,53),.74)
	Glance.action(v,display,"F",g.picture.label(),false,GOLD if g.picture.lighter else JADE)
	if not g.known_save.is_empty():
		v.center(Vector2(195,297),v.last_visit(),14,JADE)
	choices(v,g)
	v.center(Vector2(195,512),"↑ ↓ 选择      Enter 确认      或点击",14,JADE)

static func display_choices(v,g) -> void:
	var box:Rect2=g.picture.button(g)
	var mid:=box.get_center()+Vector2(0,5)
	var left:Rect2=g.picture.primary_button(g)
	if g.picture.compact:
		var at:=box.merge(left).get_center()
		Glance.wash(v,at,Vector2(162,24),.88)
		v.center(at+Vector2(0,6),"704 × 396　　E / F  恢复清晰",17,GOLD,true)
		return
	v.center(left.get_center()+Vector2(0,5),"E  恢复清晰" if g.picture.lighter else "E  流畅 960 × 540",15,JADE,true)
	Glance.wash(v,box.get_center(),Vector2(94,24),.8)
	v.center(mid,"F  轻量 704 × 396",15,GOLD,true)

static func pause(v,g) -> void:
	v.draw_rect(FRAME,Color("#0c212795"))
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,620,540),false)
	var place:String=v.place_title()
	if g.sample_index>=0:
		place="重玩中  ·  不存档" if g.sample_replay else "水街片段"
		place+="  /  "+g.Samples.title(g,g.sample_index)
	v.center(Vector2(204,77),place,17 if g.sample_index>=0 else 18,GOLD if g.sample_replay else JADE,true)
	script(v,Vector2(91,168),"歇一歇",76,PAPER)
	choices(v,g)
	if g.picture.selected(g):display_choices(v,g)
	v.center(Vector2(204,507),"↑ ↓ 选择      E 确认      Esc 继续",14,JADE)

static func moored(v,g) -> void:
	var boat = g.skiff
	var bank: int = boat.nearby()
	var label := "旧纸坊  ·  纸渠" if boat.inside_reach else "西渡  ·  三岔水"
	if bank>=0: label=boat.NAMES[bank]
	elif boat.at_gate():label="纸渠  ·  碎纸汊口"
	if g.sample_replay:label="重玩中  ·  不存档"
	v.draw_rect(Rect2(0,451,960,89),Color("#0a2425"))
	v.draw_rect(Rect2(0,0,960,451),Color("#08222763"))
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,583,451),false)
	Glance.heading(v,label,Vector2(204,73),GOLD if g.sample_replay else JADE)
	script(v,Vector2(91,158),"歇一歇",76,PAPER)
	choices(v,g)
	var option:String=g.menu_items()[g.focus]
	var tip := "歇桨时，船会留在这里。"
	if boat.aim.is_finite():tip="水路还留着。继续划船，就沿原来的线走。"
	if option in ["存档并回标题",g.Samples.ALBUM]:tip="记下现在的位置。下次回来，小船会停在这儿。"
	if g.picture.selected(g):display_choices(v,g)
	else:v.label_text(Vector2(43,505),tip,17,PAPER,true)
	v.center(Vector2(779,505),"↑ ↓ 选择      E 确认      Esc 继续",14,JADE)

static func overwrite(v,g) -> void:
	v.draw_rect(FRAME,Color("#061a20a2"))
	v.draw_texture_rect(g.pocket.WASH,Rect2(191,124,578,280),false)
	v.center(Vector2(480,181),"从头开始会替换这份存档",24,PAPER,true)
	v.center(Vector2(480,215),v.last_visit(),16,JADE)
	choices(v,g)
	v.center(Vector2(480,365),"↑ ↓ 选择      E 确认      Esc 返回",14,JADE)
