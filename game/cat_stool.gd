extends RefCounted

const Shed:=preload("res://net_shed_ink.gd")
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
var tapping:=false
var start:=Vector2.ZERO
var feedback:=""

static func on_stones(p:Vector2)->Vector2:
	return (p-SOURCE.position)*FIELD.size/SOURCE.size

func open(g)->void:
	if g.world.get("cat_home",false):return
	dragging=false;tapping=false
	selected="stool" if g.world.get("basket_aside",false) else "basket"
	restore(g)
	feedback="它刚才伸爪够过这边。凳脚正让绳篓压着。" if g.notes.has("cat_hopper_shelf") else "橘子在看凳子。绳篓压着一只凳脚。"
	if g.world.get("basket_aside",false):feedback="把凳脚挪到石板上磨白的地方。"
	if g.world.get("stool_at","")=="marks":feedback="橘子已经探出爪子。起身，往旁边退几步。"
	g.screen="cat_stool"
	g.moving=false

func restore(g)->void:
	tapping=false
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
		dragging=false;restore(g);g.screen="walk";return
	if dragging:return
	if k in [KEY_Y,KEY_P]:restore(g)
	if k==KEY_Y:g.cat_pounce.open(g,"cat_stool");return
	if k==KEY_P:g.cat_greeting.open(g,"cat_stool");return
	match k:
		KEY_TAB:
			restore(g)
			selected="stool" if selected=="basket" else "basket"
		KEY_ENTER,KEY_SPACE,KEY_E:drop(g)
		KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:
			tapping=false
			var dir:=Vector2.DOWN
			if k in [KEY_UP,KEY_W]:dir=Vector2.UP
			elif k in [KEY_A,KEY_LEFT]:dir=Vector2.LEFT
			elif k in [KEY_RIGHT,KEY_D]:dir=Vector2.RIGHT
			move(g,(basket if selected=="basket" else stool)+dir*16)

func target()->Vector2:
	return on_stones(Wharf.BASKET_DRY if selected=="basket" else Wharf.STOOL)

func foot()->Vector2:
	return basket if selected=="basket" else stool

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if dragging and (not tapping or at.distance_to(start)>8.):move(g,at-grip)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if not dragging:return
		dragging=false
		if at.distance_to(start)<9.:
			if tapping:
				restore(g)
			elif selected=="stool" and not g.world.get("basket_aside",false):
				feedback="凳腿还卡在篓底。先把绳篓搬开。"
			elif selected=="basket" and g.world.get("basket_aside",false):
				feedback="绳篓已经搁在干地上。"
			else:
				restore(g);tapping=true
			return
		move(g,at-grip);drop(g)
		return
	if g.cat_pounce.BUTTON.has_point(at):key(g,KEY_Y);return
	if GREET.has_point(at):key(g,KEY_P);return
	if BACK.has_point(at):key(g,KEY_ESCAPE);return
	# The stool covers the right pair of scuffs when first lifted.
	# Prefer taps on those marks to re-selecting its front edge.
	if tapping and (not Rect2(foot()-Vector2(53,94),Vector2(106,97)).has_point(at) or
			(selected=="stool" and absf(at.y-target().y)<25. and absf(at.x-target().x)<=48.)):
		var place:=target()
		var far:=on_stones(Wharf.FAR_STOOL)
		if ((at-place)/Vector2(78,42)).length_squared()<=1.:
			move(g,place)
		elif selected=="stool" and at.distance_to(far)<49.:move(g,far)
		else:move(g,at)
		drop(g)
		return
	if Rect2(basket-Vector2(53,94),Vector2(106,97)).has_point(at):selected="basket"
	elif Rect2(stool-Vector2(60,74),Vector2(120,79)).has_point(at):selected="stool"
	else:return
	start=at
	grip=at-foot()
	dragging=true

func draw(v,g)->void:
	var freed:bool=g.world.get("basket_aside",false)
	var moving:=tapping or dragging
	var close:=foot().distance_to(target())<(49. if selected=="basket" else 34.)
	Shed.shelf(v,g,on_stones(Wharf.PERCH))
	Shed.plait(v,on_stones(Wharf.BASKET_DRY))
	if g.world.get("basket_aside",false):
		var marks:=on_stones(Wharf.STOOL)
		for off:Vector2 in [Vector2(-47,-6),Vector2(46,-8),Vector2(-34,-24),Vector2(35,-24)]:
			v.draw_line(marks+off-Vector2(4,-2),marks+off+Vector2(5,-2),Color("#584d3d"),5,true)
			v.draw_line(marks+off-Vector2(4,-1),marks+off+Vector2(4,-3),Color("#eddbac"),2,true)
	var lift:=Vector2(0,-11) if moving else Vector2.ZERO
	Shed.shadow(v,stool-Vector2(23,2),Vector2(99,18))
	for side in [-1,1]:
		Shed.shadow(v,stool+Vector2(51*side,0),Vector2(17,6))
	v.draw_texture_rect(BENCH,Rect2(stool-Vector2(60,72)+(lift if selected=="stool" and freed else Vector2.ZERO),Vector2(120,74)),false)
	var base:=basket+(lift if selected=="basket" and not freed else Vector2.ZERO)
	Shed.shadow(v,basket+Vector2(-19,3),Vector2(82,20))
	Shed.shadow(v,basket,Vector2(57,14))
	Props.draw_hamper(v,base,2.47)
	var coil:=PackedVector2Array()
	for i in 65:
		var angle:=i*TAU/26
		var radius:=12.0+i*.36
		coil.append(base+Vector2(cos(angle)*radius,-76+sin(angle)*radius*.25))
	coil.append(base+Vector2(-39,-65));coil.append(base+Vector2(-40,-47))
	v.draw_polyline(coil,Color("#4f4631"),4.7,true)
	v.draw_polyline(coil,Color("#c7ac78"),2.2,true)
	var can_move:bool=(selected=="stool")==freed
	if moving and can_move:Shed.guide(v,target(),close,82. if selected=="basket" else 63.)
	elif can_move and not close:
		Shed.Ink.drop(v,foot()+Vector2(0,10),Shed.GOLD,5.)
		v.draw_arc(foot()+Vector2(0,-3),19,.26,PI-.26,24,Shed.GOLD,1.6,true)
	var words:=feedback
	var how:="点一下再点落处，或拖动　　Tab 换物　方向键挪动　E 放下"
	if not moving and g.world.get("stool_at","")=="marks":how="起身后退到干席旁，等橘子跳下来。"
	if moving and can_move:
		words="松手，正合适。" if close else ("把绳篓搬到门边那张干席上。" if not freed else "四只凳脚，对准石板上的浅印。")
		if tapping:how="点亮起的落处放下　　再点一次原物取消"
	Shed.trim(v,self,words,how)
