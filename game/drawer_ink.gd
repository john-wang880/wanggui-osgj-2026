extends RefCounted
const Ink:=preload("res://glance_ink.gd")
const Render:=preload("res://town_chart_art.gd")
const Light:=preload("res://room_light.gd")
const SWITCH:=Rect2(201,478,156,49)
const SPARE:=Rect2(492,478,210,49)
const TAKE:=Rect2(713,478,228,49)
const DARK:=Color("#0b2324")

static func corners(v,box:Rect2,color:Color)->void:
	for h in [-1,1]:
		for k in [-1,1]:
			var p:=box.get_center()+Vector2(h,k)*box.size*.5
			var line:=PackedVector2Array([p-Vector2(14*h,0),p,p-Vector2(0,14*k)])
			v.draw_polyline(line,Color("#402617a1"),3.4,true)
			v.draw_polyline(line,color,1.6,true)

static func draw(v,g,d)->void:
	var found:bool=g.world.get("lamp_pattern",false)
	var free:bool=not found and d.loose()
	v.draw_texture_rect(d.DRAWER,Rect2(0,0,960,540),false)
	if not found:
		Light.wash(v,d.SAMPLE,Vector2(171,140),-.095,Color("#fbc77566" if free else "#34160785"))
		d.paper(v,d.SAMPLE,-.095,.83)
	for i in 2:
		if i!=d.grip:d.paint_tool(v,i,d.pos[i])
	var holding:bool=d.grip>=0
	var line:String=d.words
	if holding:
		var rest:Vector2=d.spot(d.grip,d.at)
		if rest.is_finite():
			var landing:Rect2=d.bounds(d.grip,rest)
			v.draw_texture_rect(d.TOOLS[d.grip],landing,false,Color("#32170b8a"))
			corners(v,landing.grow(4),Ink.GREEN)
			line="这里放得下。"
		else:line="边上翘起来了，别压着木隔。"
		d.paint_tool(v,d.grip,d.at-Vector2(0,12))
	elif d.keyboard or d.selected==2:
		var box:Rect2=d.bounds(d.selected,d.pos[d.selected]) if d.selected<2 else Rect2(d.SAMPLE-Vector2(93,80),Vector2(186,160))
		corners(v,box.grow(6),Ink.HONEY)
	if not holding and not found and d.selected<2 and d.spare(d.selected)>0:
		var slot:int=d.spare(d.selected)
		var center:Vector2=d.CELLS[slot].get_center()
		d.shadow(v,d.selected,center,.34)
		for i in [-1,1]:
			var pin:=center+Vector2(i*108,0)
			Ink.drop(v,pin,Ink.HONEY,4.5)
	Render.mist(v,Rect2(0,0,960,86),Color(DARK,.93),Color(DARK,0))
	Ink.heading(v,"修灯的抽屉",Vector2(148,45),v.CREAM)
	v.center(d.LEAVE.get_center()+Vector2(0,5),"Esc   收起",16,v.MINT)
	Render.mist(v,Rect2(0,372,960,106),Color(DARK,0),Color(DARK,.99))
	v.draw_rect(Rect2(0,478,960,62),DARK)
	if line=="":
		if found:line="擦灯布和剪子还搁在我上次放的地方。"
		elif free:line="原来是我描过的补片。把纸拿起来看看。"
		else:line="剪子和擦灯布下面，露着一点薄纸。"
	v.label_text(Vector2(35,454),line,21,v.CREAM,true)
	if holding:
		v.label_text(Vector2(36,502),"点木格放下   /   方向键挪动" if d.keyboard else "拖到木格里松手",16,v.MINT)
	else:
		v.label_text(Vector2(36,502),"拖动物件，点纸角" if not found else "拖动物件",16,v.MINT)
		Ink.action(v,SWITCH,"F","换一件",false,v.MINT)
	if d.ready_to_match(g):Ink.action(v,SPARE,"L","铺在灯底",false,Ink.GREEN)
	elif not holding and d.spare(d.selected)>0:Ink.action(v,SPARE,"R","搁进右边空格",false,Ink.GREEN)
	var verb:="放下" if holding else "拿起"
	Ink.action(v,TAKE,"E",verb+d.NAMES[d.selected],false,Ink.HONEY)
