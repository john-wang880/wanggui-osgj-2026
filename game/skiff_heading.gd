extends RefCounted

const Ink := preload("res://glance_ink.gd")
const MIST := preload("res://town_chart_art.gd")
const SABLE := Color("#041f25")
const GOLD := Color("#f5d18b")
const MINT := Color("#a2e4ce")
const IVORY := Color("#fff3d4")
const DIAL := Vector2(49,38)
const STRIP := Rect2(560,0,400,56)

var expanded := 1.

func tick(b,dt:float)->void:
	var reading:bool=b.anchored or b.atlas.showing or STRIP.grow(6.).has_point(b.atlas.pointer)
	expanded=move_toward(expanded,1. if reading else 0.,dt*(7. if reading else 3.8))

func compass(v,b)->void:
	Ink.wash(v,Vector2(77,31),Vector2(170,74),.9)
	var pointing:=Vector2.UP.rotated(b.bearing)
	var beam:=pointing.orthogonal()
	var tip:=DIAL+pointing*14.
	var tail:=DIAL-pointing*8.
	for side in [0.,PI]:
		v.draw_arc(DIAL,22.,side+.12,side+PI-.12,30,Color(GOLD,.75),1.2,true)
		v.draw_arc(DIAL,24.8,side+.63,side+PI-.63,24,Color(GOLD,.45),1.,true)
	var ticks:=PackedVector2Array()
	for i in 16:
		var n:=Vector2.UP.rotated(i*PI/8.)
		ticks.append(DIAL+n*20.)
		ticks.append(DIAL+n*(16. if i%4==0 else 18.))
	v.draw_multiline(ticks,Color(IVORY,.68),1.,true)
	v.draw_colored_polygon(PackedVector2Array([tip,tail+beam*6.,DIAL-pointing*3.,tail-beam*6.]),MINT)
	v.draw_colored_polygon(PackedVector2Array([tip,tail+beam*6.,DIAL-pointing*3.]),IVORY)
	if b.sail.raised:
		var w:Vector2=b.sail.wind(b.pos)
		var side:=w.orthogonal()
		var edge:=DIAL+w*25.
		v.draw_polyline(PackedVector2Array([edge-side*5.,edge+w*6.,edge+side*5.]),GOLD,2.1,true)
		v.draw_line(edge-w*6.,edge+w*5.,GOLD,1.8,true)
		Ink.drop(v,DIAL-w*23.,GOLD,4.)
	v.label_text(Vector2(91,42),"纸 渠" if b.inside_reach else "三岔水",23,IVORY,true)
	v.draw_line(Vector2(91,51),Vector2(158,51),Color(GOLD,.67),1.,true)
	Ink.drop(v,Vector2(164,51),GOLD,3.)
	v.draw_line(Vector2(170,51),Vector2(184,51),Color(GOLD,.46),1.,true)

# Five small drawings for the tools that remain within reach while sailing.
func mark(v,key:String,c:Color)->void:
	match key:
		"Tab":
			v.draw_polyline(PackedVector2Array([Vector2(-10,-6),Vector2(-3,-9),Vector2(3,-6),Vector2(10,-9),Vector2(10,6),Vector2(3,9),Vector2(-3,6),Vector2(-10,9),Vector2(-10,-6)]),c,1.4,true)
			v.draw_multiline(PackedVector2Array([Vector2(-3,-9),Vector2(-3,6),Vector2(3,-6),Vector2(3,9)]),c,1.,true)
		"V":
			for side in [-1.,1.]:
				v.draw_polyline(PackedVector2Array([Vector2(side*5.,-9),Vector2(side*11.,-9),Vector2(side*11.,9),Vector2(side*5.,9)]),c,1.3,true)
			v.draw_polyline(PackedVector2Array([Vector2(-8,5),Vector2(-3,-2),Vector2(1,2),Vector2(4,-1),Vector2(8,5)]),c,1.3,true)
			v.draw_circle(Vector2(4,-4),1.8,c)
		"C":
			v.draw_polyline(PackedVector2Array([Vector2(-12,0),Vector2(-7,5),Vector2(6,5),Vector2(12,0),Vector2(2,2),Vector2(-3,2),Vector2(-12,0)]),c,1.5,true)
			v.draw_polyline(PackedVector2Array([Vector2(-6,1),Vector2(-4,-5),Vector2(2,-5),Vector2(6,1)]),c,1.4,true)
			v.draw_line(Vector2(-6,8),Vector2(8,8),c,1.,true)
		"R":
			v.draw_circle(Vector2(0,-7),2.8,c,false,1.4,true)
			v.draw_multiline(PackedVector2Array([Vector2(0,-4),Vector2(0,9),Vector2(-6,-2),Vector2(6,-2),Vector2(-9,2),Vector2(-9,6),Vector2(9,2),Vector2(9,6)]),c,1.5,true)
			v.draw_arc(Vector2(0,-2),11.,.53,PI-.53,22,c,1.5,true)
		"Esc":
			v.draw_multiline(PackedVector2Array([Vector2(-4,-7),Vector2(-4,7),Vector2(4,-7),Vector2(4,7)]),c,3.,true)
			v.draw_arc(Vector2.ZERO,11.,.1,TAU-.1,32,c,1.,true)

func tool(v,atlas,box:Rect2,key:String,caption:String,active:=false)->void:
	var hot:bool=box.has_point(atlas.pointer)
	var text:=GOLD if hot or active else IVORY
	var origin:=Vector2(box.get_center().x,30.-expanded*9.)
	if hot or active:
		Ink.wash(v,origin,Vector2(53,40),.64)
		Ink.drop(v,origin+Vector2(-30,0),GOLD,3.)
	v.draw_set_transform(origin-Vector2(12 if key.length()==1 else 15,0))
	mark(v,key,text)
	v.draw_set_transform(Vector2.ZERO)
	v.center(origin+Vector2(11 if key.length()==1 else 12,5),key,14,text,true)
	if expanded>0.:v.center(Vector2(origin.x,48.),caption,14,Color(text,expanded),true)

func draw(v,g,b)->void:
	var atlas=b.atlas
	MIST.mist(v,Rect2(0,0,960,81),Color(SABLE,.48),Color(SABLE,0.))
	compass(v,b)
	Ink.wash(v,Vector2(786,24),Vector2(337,62),.78)
	tool(v,atlas,atlas.ATLAS,"Tab","收起" if atlas.showing else "认岸",atlas.showing)
	if not b.inside_reach:tool(v,atlas,g.fieldbook.READY,"V","举画框")
	tool(v,atlas,b.deck.SWITCH,"C","望两岸" if b.deck.close else "坐船边",b.deck.close)
	tool(v,atlas,atlas.HOLD,"R","稳船")
	tool(v,atlas,b.PAUSE,"Esc","歇桨")
