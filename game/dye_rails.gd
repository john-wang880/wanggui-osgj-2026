extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const Frame:=preload("res://river_casement.gd")
const Cache:=preload("res://painting_cache.gd")
const CLOTH:=Rect2(125,116,551,274)
const REAR:=Rect2(20,490,136,41)
const NEAR:=Rect2(164,490,136,41)
const TURN:=Rect2(350,490,156,41)
const CHECK:=Rect2(532,490,191,41)
const LEAVE:=Rect2(809,490,133,41)
const WOOD_GRAIN:=Rect2(67,24,219,17)
static var TIMBER:Texture2D:
	get:return preload("res://room_paintings.gd").fetch("home")
const MIDDLE:=342.
const SIDE:=723.
const SPAN:=SIDE-MIDDLE
var sliding:=false
var anchor:=0.
var offset:=0.
var hover:=Vector2.INF

func clear()->void:
	hover=Vector2.INF;sliding=false;offset=0.

func key(g,k:Key)->void:
	if sliding:
		if k in [KEY_ESCAPE,KEY_Q]:
			clear()
			g.renderer.queue_redraw()
		return
	match k:
		KEY_A,KEY_LEFT:g.cloth_station=0;g.cloth_line=""
		KEY_D,KEY_RIGHT:g.cloth_station=1;g.cloth_line=""
		KEY_E,KEY_ENTER:g.Dye.act(g,"flip" if g.cloth_station==0 else "slide")
		KEY_R:g.Dye.act(g,"inspect")
		KEY_ESCAPE,KEY_Q:g.screen="walk"
	g.renderer.queue_redraw()

func veil(g)->Rect2:
	return Rect2((MIDDLE if g.Dye.veil(g)=="middle" else SIDE)+offset,118,126,289)

func on_gauze(g,at:Vector2)->bool:
	return g.Dye.veil(g)!="table" and veil(g).grow_individual(2,27,2,0).has_point(at)

func pull(g,at:Vector2)->void:
	var direction:=1. if g.Dye.veil(g)=="middle" else -1.
	offset=direction*clampf(direction*(at.x-anchor),0.,SPAN)
	g.renderer.queue_redraw()

func hit(g,at:Vector2)->Key:
	if LEAVE.has_point(at):return KEY_ESCAPE
	if REAR.has_point(at):return KEY_A
	if NEAR.has_point(at):return KEY_D
	if TURN.has_point(at):return KEY_E
	if CHECK.has_point(at):return KEY_R
	if on_gauze(g,at):return KEY_D
	if CLOTH.grow_individual(0,43,0,0).has_point(at):return KEY_A
	return KEY_NONE

func input(g,e:InputEventMouse,at:Vector2)->void:
	if sliding:
		if e is InputEventMouseMotion:pull(g,at)
		elif e is InputEventMouseButton:
			if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
				clear();g.renderer.queue_redraw()
			elif not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
				pull(g,at)
				var seated:=absf(offset)>SPAN*.5
				clear()
				if seated:g.Dye.act(g,"slide")
		return
	var action:=hit(g,at)
	if hit(g,hover)!=action:g.renderer.queue_redraw()
	hover=at
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:key(g,KEY_ESCAPE)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			key(g,action)
			if on_gauze(g,at):
				sliding=true
				anchor=at.x

# Keep both rods in view. The darker one passes behind the indigo,
# while the bright one casts a narrow shadow across its top edge.
func bamboo(v,a:Vector2,b:Vector2,w:float)->void:
	var down:=(b-a).normalized().orthogonal()
	v.draw_line(a-down*3.,b-down*3.,Color("#210f0c83"),w+4.,true)
	v.rack_timber(a,b,w)
	v.draw_line(a+down*w*.28,b+down*w*.28,Color("#f9ca817d"),w*.14,true)
	for t in [.07,.26,.48,.72,.95]:
		var p:=a.lerp(b,t)
		v.draw_line(p-down*w*.5,p+down*w*.5,Color("#472519"),3.,true)
		v.draw_line(p-down*w*.47+Vector2.ONE,p+down*w*.47+Vector2.ONE,Color("#dfaa6a97"),1.7,true)

func peg(v,pt:Vector2,tilt:float)->void:
	var top:=pt-Vector2(tilt,19.)
	var tip:=pt+Vector2(tilt,30.)
	v.draw_line(top+Vector2(2,5),tip+Vector2(2,5),Color("#1e130ea8"),18.,true)
	v.rack_timber(top,tip,16.)
	v.draw_line(top-Vector2(4,0),tip-Vector2(4,0),Color("#e2b77999"),2.,true)
	v.draw_circle(pt,7.,Color("#57381f"),true,-1,true)
	v.draw_circle(pt,5.,Color("#c28b41"),true,-1,true)
	v.draw_circle(pt-Vector2(1,1),3.,Color("#ffdf91"),true,-1,true)

# Let the billow follow the printed flower all the way to the hem.
# Each pair of top and bottom points shares one horizontal textile UV.
func indigo(v,front:bool)->void:
	var print_tex:Texture2D=v.FLOWER_CLOTH
	var edge:=PackedVector2Array()
	var prev:=Vector2.ZERO
	var prev_uv:=0.
	var prev_lit:=Color.WHITE
	for i in 41:
		var t:=i/40.
		var phase:=t*TAU
		var uv:=t if front else 1.-t
		var fall:=9.*sin(phase*.5)+2.*sin(phase*4.)+1.5*sin(phase*9.)
		var bottom:=CLOTH.position+Vector2(t*CLOTH.size.x+3.*sin(phase*3.),CLOTH.size.y+fall)
		var light:=.93+.063*sin(phase*5.)+.04*sin(phase*8.-.4)-.06*t
		var lit:=Color(light,light,light)
		if i>0:
			var x:=CLOTH.position.x+t*CLOTH.size.x
			var top:=Vector2(x,CLOTH.position.y)
			var quad:=PackedVector2Array([top-Vector2(CLOTH.size.x/40.,0),top,bottom,prev])
			var tex:=PackedVector2Array([Vector2(prev_uv,0),Vector2(uv,0),Vector2(uv,1),Vector2(prev_uv,1)])
			var shades:=PackedColorArray([prev_lit,lit,lit.darkened(.05),prev_lit.darkened(.05)])
			v.draw_polygon(quad,shades,tex,print_tex)
		edge.append(bottom)
		prev=bottom;prev_uv=uv;prev_lit=lit
	v.draw_polyline(edge,Color("#edcd9175"),1.5,true)
	if not front:
		edge.append(Vector2(CLOTH.end.x,CLOTH.position.y));edge.append(CLOTH.position)
		v.draw_colored_polygon(edge,Color("#a39d8892"))
		for i in 18:
			var a:=Vector2(154.+sin(.6*i),131.+i*14.4)
			v.draw_line(a,a+Vector2(-1,17),Color("#5447356b"),7.,true)
			v.draw_line(a,a+Vector2(-1,16),Color("#cdc0a2"),3.5,true)
			v.draw_line(a-Vector2(2,0),a+Vector2(3,6),Color("#503e29c2"),1.25,true)

func rack(v,g)->void:
	for x in [74,888]:
		bamboo(v,Vector2(x,67),Vector2(x,455),27)
	bamboo(v,Vector2(31,95),Vector2(937,95),17.)
	v.draw_rect(Rect2(CLOTH.position+Vector2(6,10),CLOTH.size),Color("#10212854"))
	indigo(v,g.world.get("dyeturn",false))
	for x in [171.,629.]:peg(v,Vector2(x,97),1. if x<380 else -2.)
	if g.skiff.post.stage(g)=="hung":
		v.draw_texture_rect(g.skiff.post.CLOTH,Rect2(692,107,169,186),false)
	bamboo(v,Vector2(16,125),Vector2(947,125),14.)
	for x in [74.,888.]:
		for i in 6:
			var p:=Vector2(x-16.,103.+i*4.8)
			v.draw_line(p,p+Vector2(34,-5.+sin(i)*2.),Color("#4b2c1d"),5.,true)
			v.draw_line(p,p+Vector2(34,-5.+sin(i)*2.),Color("#b39262"),3.,true)
	if g.Dye.veil(g)!="table":
		var gauze:=veil(g)
		v.draw_rect(Rect2(gauze.position+Vector2(9,10),gauze.size),Color("#06171c59"))
		v.gauze(gauze)
		peg(v,Vector2(gauze.get_center().x,124),-2.)

func draw(v,g)->void:
	v.draw_texture_rect(Cache.fetch("res://assets/cat_dyer_eye.webp"),Rect2(0,0,960,540),false,Color("#b8b5ad"))
	rack(v,g)
	Mist.mist(v,Rect2(0,0,960,96),Color("#071919ec"),Color("#0b171900"))
	Ink.wash(v,Vector2(97,35),Vector2(236,55),.96)
	Ink.drop(v,Vector2(29,35),Frame.GOLD,6.)
	v.label_text(Vector2(45,43),"南市　·　染坊",21,Frame.PALE,true)
	var front:bool=g.cloth_station==1
	var at_table:bool=g.Dye.veil(g)=="table"
	var x:=629.
	if front:x=786. if at_table else veil(g).get_center().x
	var mark:=Vector2(x,52.)
	Ink.wash(v,mark,Vector2(98,35))
	v.center(mark+Vector2(0,5),("前杆 · 空" if at_table else "前杆 · 浅纱") if front else "后杆 · 花布",17,Frame.GOLD,true)
	Ink.drop(v,mark+Vector2(0,21),Ink.SHADOW,8.)
	Ink.drop(v,mark+Vector2(0,21),Frame.GOLD,5.)
	Mist.mist(v,Rect2(0,396,960,44),Color("#0a222300"),Frame.NIGHT)
	v.draw_rect(Rect2(0,440,960,100),Frame.NIGHT)
	var line:String=g.cloth_line
	if sliding:
		if absf(offset)>SPAN*.5:line="松手，木夹就能留在这儿了。"
		elif g.Dye.veil(g)=="middle":line="捏着木夹，往右边空着的地方拉。"
		else:line="捏着木夹，往左边的花枝拉。"
	elif line=="":
		if front:line="浅纱在样桌上，前杆空出来了。" if at_table else "浅纱只挂了一只木夹，顺着前杆能挪动。"
		else:line="布边的线头在这面。翻过来看一眼？" if not g.world.get("dyeturn",false) else "两只燕子相对而飞，翅膀底下是一枝花。"
	Frame.ledge(v,self,line)
	if sliding:
		var tip:=Vector2(SIDE+63. if g.Dye.veil(g)=="middle" else MIDDLE+63.,124.)
		var tint:=Frame.GOLD if absf(offset)>SPAN*.5 else Frame.CELADON
		var from:=Vector2(x,124)
		v.draw_line(from,tip,Color(tint,.57),1.,true)
		v.draw_arc(tip,14.,0.,TAU,32,tint,1.75,true)
		Ink.action(v,LEAVE,"Esc","松手",false,Frame.CELADON)
		return
	var hot:=hit(g,hover)
	Ink.action(v,REAR,"A","后杆",hot==KEY_A,Frame.CELADON if front else Frame.GOLD)
	Ink.action(v,NEAR,"D","前杆",hot==KEY_D,Frame.GOLD if front else Frame.CELADON)
	var pull:="挂回浅纱" if at_table else ("移开浅纱" if g.Dye.veil(g)=="middle" else "拉回浅纱")
	Ink.action(v,TURN,"E",pull if front else "翻过花布",hot==KEY_E,Frame.GOLD)
	Ink.action(v,CHECK,"R","看木夹" if front else "摸缝边",hot==KEY_R,Frame.CELADON)
	Ink.action(v,LEAVE,"Esc","离开",hot==KEY_ESCAPE,Frame.CELADON)
