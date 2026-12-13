extends RefCounted

const Reed := preload("res://glance_ink.gd")
const Glow := preload("res://room_light.gd")
const GOLD := Color("#f5d797")
const HAZE := Color("#b5c7a988")
const GOLD_DIM := Color("#d6ba7fab")
const LIGHT := Color("#ffebbb")
const DEEP := Color("#182b27")
const BASE := Color("#f5ecd7")

# Two spans reflected in broken strokes. Leave the middle of the screen
# free for the actors, whichever side of the water the player is facing.
static func bridge(v,p:Vector2,span:float) -> void:
	if span<50:return
	v.draw_set_transform(p,0,Vector2(span/100.,1))
	var arch:=PackedVector2Array()
	for i in 23:
		var u:=i/22.
		arch.append(Vector2(5+u*90,-1-10*sin(PI*u)))
	v.draw_polyline(arch,GOLD_DIM,1.3,true)
	for x in [8,27,50,73,92]:
		var y:float=-1-10*sin(PI*(x-5)/90.)
		v.draw_line(Vector2(x,y-4),Vector2(x,y+1),GOLD_DIM,1.2,true)
	v.draw_multiline(PackedVector2Array([Vector2(-5,0),Vector2(39,0),Vector2(54,0),Vector2(105,0),Vector2(29,4),Vector2(59,4),Vector2(72,4),Vector2(85,4),Vector2(46,8),Vector2(69,8)]),HAZE,1,true)
	for i in 2:
		var pos:=Vector2(56+i*16,-23-i*6)
		v.draw_polyline(PackedVector2Array([pos+Vector2(-6,-2),pos+Vector2(-3,-2),pos+Vector2(0,0),pos+Vector2(3,-4),pos+Vector2(7,-5)]),GOLD_DIM,1.2,true)
	v.draw_set_transform(Vector2.ZERO)

static func heading(v,g,person:Dictionary,panel:Rect2) -> void:
	var talk=g.Conversation
	var origin:=panel.position
	if origin.x>480:v.draw_set_transform(Vector2(960,0),0,Vector2(-1,1))
	v.draw_texture_rect(talk.WASH,Rect2(0,0,545,540),false)
	v.draw_set_transform(Vector2.ZERO)
	var name_x:=16.
	if v.Portraits.has_face(person.id):
		var at:=origin+Vector2(47,31)
		Glow.wash(v,at,Vector2(60,55),0,Color("#f1c0692c"))
		v.Portraits.paint(v,person.id,Rect2(at-Vector2(31,31),Vector2(62,62)),true)
		v.draw_arc(at,32,0,TAU,60,GOLD,1.2,true)
		for side in [0.,PI]:
			v.draw_arc(at,36,side+.19,side+PI-.19,36,GOLD_DIM,1,true)
		Reed.drop(v,at-Vector2(36,0),LIGHT,4.)
		Reed.drop(v,at+Vector2(36,0),LIGHT,4.)
		name_x=98.
	v.label_text(origin+Vector2(name_x,41),person.label,27,BASE,true)
	var x:float=name_x+v.SERIF.get_string_size(person.label,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x+19
	bridge(v,origin+Vector2(x,46),panel.size.x-95-x)
	v.center(talk.exit_box(panel).get_center()+Vector2(0,5),"告辞 ›",16,talk.SOFT,true)
	v.draw_line(origin+Vector2(12,106),origin+Vector2(panel.size.x-17,106),HAZE,1,true)
	for i in talk.GROUPS.size():
		var tab:Rect2=talk.tab_box(panel,i)
		var middle:=tab.get_center()
		var active:bool=i==g.talk_group
		var tint:Color=LIGHT if active else (talk.SOFT if g.talk_lists[i].size()>1 else Color("#84978a"))
		if active:
			Glow.wash(v,middle,Vector2(59,27),0,Color("#f7ca6125"))
			for side in [-1.,1.]:
				var start:=Vector2(middle.x,tab.end.y)
				v.draw_line(start+Vector2(7*side,0),start+Vector2(39*side,0),GOLD,1.5,true)
			Reed.drop(v,Vector2(middle.x,tab.end.y),GOLD,5.)
		v.center(middle+Vector2(0,5),talk.GROUPS[i],18 if active else 16,tint,true)

static func selected(v,row:Rect2) -> void:
	var left:=row.position
	var mid:=row.get_center()
	Glow.wash(v,Vector2(left.x+93,mid.y),Vector2(212,26),0,Color("#f2c77731"))
	Glow.wash(v,left+Vector2(15,20),Vector2(22,24),0,Color("#f5c55249"))
	v.wick_cursor(left+Vector2(15,20))
	for y in [row.position.y+1,row.end.y-1]:
		v.draw_line(Vector2(left.x+26,y),Vector2(row.end.x-13,y),Color("#ffd5843a"),1.,true)

static func stamp(v,row:Rect2,mark:String) -> void:
	var at:=Vector2(row.end.x-23,row.get_center().y)
	if mark=="已问":
		var box:=Rect2(at-Vector2(19,11),Vector2(38,22))
		v.draw_rect(box,Color("#962c1ba1"))
		v.draw_rect(box,Color("#ebad78a6"),false,1)
		v.center(at+Vector2(0,5),mark,14,Color("#ffc59d"),true)
	else:
		v.draw_circle(at,11,DEEP)
		v.draw_arc(at,11,0,TAU,24,GOLD_DIM,1.2,true)
		v.center(at+Vector2(0,5),mark,15,LIGHT,true)

static func kitchen(v,g,row:Rect2)->void:
	var at:=Vector2(row.end.x-24.,row.get_center().y)
	Glow.wash(v,at,Vector2(29,21),0.,Color("#ffbb57",.3))
	if not g.world.has("carp_steaming"):
		g.pocket.symbol(v,g.Story.ITEMS.carp,at,Vector2(33,32))
		return
	v.draw_set_transform(at,0.,Vector2(1.,.37))
	for y in [3,15,27]:
		v.draw_arc(Vector2(0,y),13.,0.,PI if y>3 else TAU,24,GOLD,1.4,true)
	v.draw_set_transform(Vector2.ZERO)
	for x in [-13,13]:
		v.draw_line(at+Vector2(x,1),at+Vector2(x,10),GOLD,1.5,true)
	for x in [-7,0,7]:
		var a:=at+Vector2(x,-6)
		v.draw_polyline(PackedVector2Array([a,a+Vector2(1,-3),a+Vector2(-1,-6),a+Vector2(0,-9)]),LIGHT,1.5,true)
