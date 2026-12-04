extends RefCounted

const Wharf:=preload("res://wharf_life.gd")
const Props:=preload("res://drying_props.gd")
const BENCH:=preload("res://assets/rice_bench.webp")
const SOURCE:=Rect2(0,360,360,180)
const FIELD:=Rect2(0,0,960,480)
const GREET:=Rect2(788,17,145,34)
const BACK:=Rect2(806,477,130,55)
var basket:=Vector2.ZERO
var stool:=Vector2.ZERO
var selected:="basket"
var grip:=Vector2.ZERO
var dragging:=false
var feedback:=""

static func on_stones(p:Vector2)->Vector2:
	return (p-SOURCE.position)*FIELD.size/SOURCE.size

func open(g)->void:
	if g.world.get("cat_home",false):return
	dragging=false
	selected="stool" if g.world.get("basket_aside",false) else "basket"
	restore(g)
	feedback="它刚才伸爪够过这边。凳脚正让绳篓压着。" if g.notes.has("cat_hopper_shelf") else "橘子在看凳子。绳篓压着一只凳脚。"
	if g.world.get("basket_aside",false):feedback="把凳脚挪到石板上磨白的地方。"
	if g.world.get("stool_at","")=="marks":feedback="橘子已经探出爪子。起身，往旁边退几步。"
	g.screen="cat_stool"
	g.moving=false

func restore(g)->void:
	basket=on_stones(Wharf.BASKET_DRY if g.world.get("basket_aside",false) else Wharf.STOOL+Vector2(7,0))
	match g.world.get("stool_at",""):
		"far":stool=on_stones(Wharf.FAR_STOOL)
		"marks":stool=on_stones(Wharf.STOOL)
		_:stool=on_stones(Wharf.STOOL+Vector2(26,-5))

func move(g,where:Vector2)->void:
	if selected=="basket":
		if not g.world.get("basket_aside",false):basket=where.clamp(Vector2(63,224),Vector2(860,460))
	elif g.world.get("basket_aside",false):
		stool=where.clamp(Vector2(63,224),Vector2(860,460))
	else:feedback="凳腿还卡在篓底。先把绳篓搬开。"

func drop(g)->void:
	dragging=false
	if selected=="basket":
		if g.world.get("basket_aside",false):feedback="绳篓已经搁在干地上。"
		elif basket.distance_to(on_stones(Wharf.BASKET_DRY))<49:
			Wharf.move_basket(g)
			selected="stool"
			feedback="篓底露出四点浅印，正对着架子。"
			g.persist()
		else:feedback="这儿的石板还是湿的。门边那块干席能垫篓底。"
	elif not g.world.get("basket_aside",false):feedback="凳腿还卡在篓底。先把绳篓搬开。"
	elif stool.distance_to(on_stones(Wharf.STOOL))<34:
		Wharf.place_stool(g,true)
		feedback="凳脚坐稳了。起身往旁边退几步，给橘子留地方。"
		g.persist()
	elif stool.distance_to(on_stones(Wharf.FAR_STOOL))<49:
		Wharf.place_stool(g,false)
		feedback="橘子往前探了探，还是够不着。凳子离架子太远了。"
		g.persist()
	else:feedback="凳脚晃了一下。石板上还有四个磨白的旧印。"
	restore(g)

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		dragging=false;g.screen="walk";return
	if dragging:return
	if k==KEY_Y:g.cat_pounce.open(g,"cat_stool");return
	if k==KEY_P:g.cat_greeting.open(g,"cat_stool");return
	match k:
		KEY_TAB:
			restore(g)
			selected="stool" if selected=="basket" else "basket"
		KEY_ENTER,KEY_SPACE,KEY_E:drop(g)
		KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:
			var dir:=Vector2.DOWN
			if k in [KEY_UP,KEY_W]:dir=Vector2.UP
			elif k in [KEY_A,KEY_LEFT]:dir=Vector2.LEFT
			elif k in [KEY_RIGHT,KEY_D]:dir=Vector2.RIGHT
			move(g,(basket if selected=="basket" else stool)+dir*16)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if dragging:move(g,at-grip)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:
			move(g,at-grip);drop(g)
		return
	if g.cat_pounce.BUTTON.has_point(at):g.cat_pounce.open(g,"cat_stool");return
	if GREET.has_point(at):g.cat_greeting.open(g,"cat_stool");return
	if BACK.has_point(at):key(g,KEY_ESCAPE);return
	if Rect2(basket-Vector2(53,94),Vector2(106,97)).has_point(at):selected="basket"
	elif Rect2(stool-Vector2(60,74),Vector2(120,79)).has_point(at):selected="stool"
	else:return
	grip=at-(basket if selected=="basket" else stool)
	dragging=true

func draw(v,g)->void:
	v.draw_texture_rect_region(v.STREET,FIELD,SOURCE)
	g.cat_pounce.button(v)
	var beam:=on_stones(Wharf.PERCH)
	v.timber(beam-Vector2(143,0),beam+Vector2(44,0),12)
	for dx in [-110,27]:v.timber(beam+Vector2(dx,0),beam+Vector2(dx-6,49),8)
	g.bell_cat.cat_at(v,g.bell_cat.SIT,beam,88,false)
	var mat:=on_stones(Wharf.BASKET_DRY)
	var corners:=PackedVector2Array([mat+Vector2(-63,-13),mat+Vector2(52,-17),mat+Vector2(66,11),mat+Vector2(-52,18)])
	v.draw_colored_polygon(corners,Color("#9a8055"))
	for i in range(1,17):
		v.draw_line(corners[0].lerp(corners[1],i/17.0),corners[3].lerp(corners[2],i/17.0),Color("#d0b889"),1.3,true)
	if g.world.get("basket_aside",false):
		var marks:=on_stones(Wharf.STOOL)
		for off:Vector2 in [Vector2(-47,-6),Vector2(46,-8),Vector2(-34,-24),Vector2(35,-24)]:
			v.draw_line(marks+off-Vector2(4,-2),marks+off+Vector2(5,-2),Color("#584d3d"),5,true)
			v.draw_line(marks+off-Vector2(4,-1),marks+off+Vector2(4,-3),Color("#eddbac"),2,true)
	v.draw_texture_rect(BENCH,Rect2(stool-Vector2(60,72),Vector2(120,74)),false)
	Props.draw_hamper(v,basket,2.47)
	var coil:=PackedVector2Array()
	for i in 65:
		var angle:=i*TAU/26
		var radius:=12.0+i*.36
		coil.append(basket+Vector2(cos(angle)*radius,-76+sin(angle)*radius*.25))
	coil.append(basket+Vector2(-39,-65));coil.append(basket+Vector2(-40,-47))
	v.draw_polyline(coil,Color("#4f4631"),4.7,true)
	v.draw_polyline(coil,Color("#c7ac78"),2.2,true)
	var foot:=basket if selected=="basket" else stool
	var ink:=Color("#efe1bd")
	v.draw_arc(foot+Vector2(0,2),15,.22,2.89,21,Color("#403a2e"),4,true)
	v.draw_arc(foot+Vector2(0,2),15,.22,2.89,21,ink,2,true)
	v.draw_rect(Rect2(0,479,960,61),Color("#293b33"))
	v.label_text(Vector2(33,504),feedback,17,ink)
	v.label_text(Vector2(34,528),"拖动绳篓、矮凳　/　Tab 换物　方向键挪动　E 放下",15,Color("#bfcebc"))
	v.label_text(Vector2(826,516),"Esc　起身",17,ink,true)
	v.draw_rect(GREET,Color("#293b33ed"))
	v.draw_key(GREET.position+Vector2(8,5),"P",24)
	v.label_text(GREET.position+Vector2(42,24),"给它闻闻手",16,ink)
