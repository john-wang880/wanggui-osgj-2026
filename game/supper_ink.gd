extends RefCounted

const Dusk := preload("res://dusk_title.gd")
const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const GLOW := Vector2(764,278)
const LOOK := Rect2(765,465,168,54)
const NIGHT := Color("#0b2023")
const HONEY := Color("#ffe1a9")
var clear := false

static func box(g)->Rect2:
	return Rect2(28,276 if g.sample_index>=0 else 296,266,42)

func control(g,e:InputEvent)->bool:
	if e is InputEventKey and e.pressed:
		if e.echo:return clear
		if clear or KEY_X in [e.keycode,e.physical_keycode]:
			clear=not clear
			return true
	if e is InputEventMouseButton and e.pressed:
		if clear and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			clear=false
			return true
		var p:Vector2=g.renderer.make_input_local(e).position
		if e.button_index==MOUSE_BUTTON_LEFT and (LOOK.has_point(p) or p.distance_to(GLOW)<45.):
			clear=true
			return true
	return clear

static func lines(g)->Array:
	var a:String=g.returned_bite.tasted(g,0)
	var b:String=g.returned_bite.tasted(g,1)
	if a!="" and b!="":return ["爹夹来"+a+"。","娘又添了"+b+"。"]
	if a!="":return ["我把碗往前送了送。","爹夹来一口"+a+"。"]
	if b!="":return ["我把碗往前送了送。","娘夹来一口"+b+"。"]
	if g.serving.next_seat(g.world)<0:return ["三只碗里都有了菜。","灯芯轻轻爆了一声。"]
	for i in 3:
		var dish:int=g.serving.portion(g.world,i)
		if dish<0:continue
		var food:String=g.serving.dish_name(g.world,dish,i)
		return [g.serving.FAMILY[i]+"碗里的第一筷，","是"+food+"。"]
	if g.notes.has("rice_saved"):return ["爹翻过我留的青碗，","轻轻搁在我手边。"]
	if g.notes.has("held_door"):return ["门边的鞋印还没干。","爹已经翻过了碗。"]
	return ["爹把扣着的碗","慢慢翻了过来。"]

func draw(v,g)->void:
	v.draw_texture_rect_region(g.serving.MEAL,Dusk.FRAME,Rect2(0,55,1536,864))
	if clear:return
	Art.mist(v,Rect2(0,0,227,540),Color(NIGHT,.98),Color(NIGHT,.94),true)
	Art.mist(v,Rect2(227,0,205,540),Color(NIGHT,.94),Color(NIGHT,0),true)
	var centre:=161.
	Dusk.script(v,Vector2(72,116),"望",81,Dusk.PAPER)
	Dusk.script(v,Vector2(145,131),"归",76,Dusk.PAPER)
	Dusk.stamp(v,Vector2(220,57))
	Ink.heading(v,"饭还热着",Vector2(centre,167),HONEY)
	var memory:=lines(g)
	for i in 2:
		v.center(Vector2(centre,205+i*26),memory[i],18,Dusk.PAPER,true)
	v.center(Vector2(centre,263),"「回来了。添饭吧。」" if g.serving.next_seat(g.world)>=0 else "「一家人，慢慢吃。」",17,HONEY,true)
	Dusk.choices(v,g)
	v.center(Vector2(centre,494),"↑ ↓  选择　　 E  确认",15,Dusk.JADE)
	Ink.wash(v,LOOK.get_center(),Vector2(141,50),.91)
	Ink.action(v,Rect2(790,475,144,38),"X","只看画面",false,HONEY)
