extends RefCounted

const Frame:=preload("res://river_casement.gd")
const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const Cache:=preload("res://painting_cache.gd")
static var TABLE:Texture2D:
	get:return Cache.fetch("res://assets/dye_table.png")
const TURN:=Rect2(23,486,170,43)
const LIFT:=Rect2(217,486,191,43)
const EXIT:=Rect2(804,486,129,43)
var fold:=preload("res://dye_fold.gd").new()
var thread:=preload("res://swallow_thread.gd").new()
var hover:=Vector2.INF

func clear()->void:
	hover=Vector2.INF;thread.clear()

func layer(g)->bool:return g.Dye.veil(g)=="table"

func sample(g)->Rect2:
	return Rect2(161 if layer(g) else 200,118,550,261)

func veil(g)->Rect2:
	return Rect2(743 if g.swatch_lift else 375,133,120,267)

func key(g,k:Key)->void:
	if k==KEY_U:thread.invite(g);return
	if k==KEY_F:thread.sew(g);return
	if k==KEY_T:thread.home(g);return
	if (thread.active() or thread.paired) and k in [KEY_ESCAPE,KEY_Q]:
		clear();g.renderer.queue_redraw();return
	if k not in [KEY_E,KEY_ENTER,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_ESCAPE,KEY_Q,KEY_R]:return
	thread.clear()
	match k:
		KEY_E,KEY_ENTER,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT:
			g.swatch_face=not g.swatch_face
			g.fact("cloth_swatch")
			g.persist()
		KEY_R:
			if layer(g):g.swatch_lift=not g.swatch_lift
		KEY_ESCAPE,KEY_Q:g.screen="walk"
	g.renderer.queue_redraw()

func hit(g,p:Vector2)->Key:
	if EXIT.has_point(p):return KEY_ESCAPE
	if thread.PAIR.has_point(p) and thread.beside(g):return KEY_U
	if thread.STITCH.has_point(p):return KEY_T if thread.made(g) and not thread.paired else KEY_F
	if layer(g) and (veil(g).has_point(p) or LIFT.has_point(p)):return KEY_R
	if TURN.has_point(p) or sample(g).has_point(p):return KEY_E
	return KEY_NONE

func input(g,e:InputEventMouse,at:Vector2)->void:
	if thread.input(g,e,at):return
	var focus:=hit(g,at)
	if hit(g,hover)!=focus:g.renderer.queue_redraw()
	hover=at
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:key(g,focus)
		if e.button_index==MOUSE_BUTTON_RIGHT:key(g,KEY_ESCAPE)

func draw(v,g)->void:
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false,Color("#ded6cc"))
	var piece:=sample(g)
	for i in [9.,5.,2.]:
		v.draw_rect(Rect2(piece.position+Vector2(-i*.35,8.-i*.18),piece.size+Vector2(i,4.+i*.6)),Color("#1a0e0d3b"))
	fold.sheet(v,piece,g.swatch_face)
	if layer(g):
		var cloth:=veil(g)
		v.draw_rect(Rect2(cloth.position+Vector2(7,8),cloth.size),Color("#1c17154d"))
		v.gauze(cloth)
	Ink.wash(v,Vector2(113,39),Vector2(225,57),.95)
	Ink.drop(v,Vector2(32,38),Frame.GOLD,6)
	v.label_text(Vector2(48,46),"染坊　·　样桌",21,Frame.PALE,true)
	Mist.mist(v,Rect2(0,392,960,60),Color("#081d2100"),Ink.SHADOW)
	v.draw_rect(Rect2(0,452,960,88),Ink.SHADOW)
	var words:="针脚都伏在靛蓝面里。" if g.swatch_face else "线头留在浅色这面，沿边有一道凸起的针脚。"
	Ink.drop(v,Vector2(33,456),Frame.GOLD,5.)
	v.label_text(Vector2(48,463),thread.caption(g,words),20,Frame.PALE,true)
	thread.draw(v,g)
	var hot:=hit(g,hover)
	Ink.action(v,TURN,"E","翻一面",hot==KEY_E,Frame.GOLD)
	if layer(g):Ink.action(v,LIFT,"R","放回薄纱" if g.swatch_lift else "掀起薄纱",hot==KEY_R,Frame.CELADON)
	Ink.action(v,EXIT,"Esc","放下",hot==KEY_ESCAPE,Frame.CELADON)
