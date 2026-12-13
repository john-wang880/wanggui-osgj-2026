extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Mist := preload("res://town_chart_art.gd")
const NIGHT := Color("#082527")
const PAPER := Color("#fff4df")
const GOLD := Color("#ffdb8b")
const CREAM := Color("#ffefbc")
const BLUE := Color("#94eaf1")

static func mist(v) -> void:
	Mist.mist(v,Rect2(0,368,960,83),Color(NIGHT,0),Color("#082527bc"))
	Mist.mist(v,Rect2(0,451,960,89),Color("#082527bc"),Color("#031a1efc"))

# Two braided currents curve around the same fleck of sunlight.
static func tide(v,at:Vector2,side:float,tint:Color)->void:
	for i in 2:
		var path:=PackedVector2Array()
		for j in 19:
			var t:=j/18.
			var rise:=sin(t*TAU+float(i)*.68)*(1.-t)*5.
			path.append(at+Vector2((t*52.+i*9.)*side,rise+4.*i))
		v.draw_polyline(path,Color(tint,.78-.36*i),1.1,true)
	Ink.drop(v,at-Vector2(6.*side,0),tint,3.7)

static func heading(v,title:String,exit:Rect2,back:String,hover:Vector2)->void:
	var span:float=v.SERIF.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
	Ink.wash(v,Vector2(59,31),Vector2(84+span,82),.97)
	v.label_text(Vector2(29,43),title,23,PAPER,true)
	tide(v,Vector2(48+span,35),1.,GOLD)
	Ink.wash(v,Vector2(919,25),Vector2(167,77),.93)
	Ink.action(v,exit,"Esc",back,exit.has_point(hover),PAPER)

static func caption(v,words:String,how:String,tint:Color,guide:Color,space:float=610.)->void:
	Ink.wash(v,Vector2(162,492),Vector2(533,84),.63)
	Ink.drop(v,Vector2(30,463),GOLD,5.)
	var size_:=20
	while size_>15 and v.SERIF.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x>space:
		size_-=1
	v.label_text(Vector2(45,471),words,size_,tint,true)
	v.draw_line(Vector2(32,486),Vector2(156,486),Color(GOLD,.6),1.,true)
	tide(v,Vector2(168,485),1.,GOLD)
	v.label_text(Vector2(31,517),how,16,guide,true)
