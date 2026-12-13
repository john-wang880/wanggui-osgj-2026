extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const Frame:=preload("res://river_casement.gd")
const Scenery:=preload("res://room_paintings.gd")
static var TIMBER:Texture2D:
	get:return Scenery.fetch("loft")
const WOOD_GRAIN:=Rect2(274,86,214,17)
const FRONT:=Rect2(20,489,137,40)
const SOUTH:=Rect2(165,489,135,40)
const EXIT:=Rect2(831,489,120,40)
const SCALE:=Rect2(737,441,207,38)
const WINDOW:=Rect2(0,0,960,425)
const STREET:=Rect2(119,112,646,286)
const BACK:=Vector2(26,556)
var position:=0.
var dragging:=false
var along_sill:=false
var origin:=Vector2.ZERO
var hover:=Vector2(-1,-1)

func settle(g,side:int)->void:
	g.loft_look=side
	position=float(side)
	dragging=false
	g.renderer.queue_redraw()

func leave(g)->void:
	settle(g,g.loft_look)
	g.screen="walk"

func key(g,k:Key)->void:
	match k:
		KEY_A,KEY_LEFT:settle(g,0)
		KEY_D,KEY_RIGHT:settle(g,1)
		KEY_ESCAPE,KEY_R,KEY_E,KEY_ENTER:leave(g)

func slide(g,at:Vector2)->void:
	if along_sill:position=clampf((at.x-SCALE.get_center().x+86.)/172.,0.,1.)
	else:position=clampf(float(g.loft_look)+(origin.y-at.y)/224.,0.,1.)

func focus(at:Vector2)->int:
	if FRONT.has_point(at):return 1
	if SOUTH.has_point(at):return 2
	if EXIT.has_point(at):return 3
	if SCALE.has_point(at):return 4
	return 0

func input(g,e:InputEventMouse,at:Vector2)->void:
	if dragging or focus(hover)!=focus(at) or e is InputEventMouseButton:g.renderer.queue_redraw()
	hover=at
	if e is InputEventMouseButton:
		if e.pressed:
			match e.button_index:
				MOUSE_BUTTON_RIGHT:leave(g)
				MOUSE_BUTTON_WHEEL_UP:settle(g,0)
				MOUSE_BUTTON_WHEEL_DOWN:settle(g,1)
				MOUSE_BUTTON_LEFT:
					if EXIT.has_point(at):leave(g)
					elif FRONT.has_point(at):settle(g,0)
					elif SOUTH.has_point(at):settle(g,1)
					elif SCALE.has_point(at) or WINDOW.has_point(at):
						dragging=true;origin=at;along_sill=SCALE.has_point(at)
						slide(g,at)
		elif dragging and e.button_index==MOUSE_BUTTON_LEFT:
			slide(g,at)
			settle(g,roundi(position))
	elif dragging:slide(g,at)

func sample()->Rect2:
	return Rect2(STREET.position.lerp(BACK,position),STREET.size)

func screen(world:Vector2)->Vector2:
	return (world-sample().position)*WINDOW.size/STREET.size

func outside(v,g)->void:
	var scale:=WINDOW.size/STREET.size
	v.draw_texture_rect_region(Scenery.fetch("market"),WINDOW,sample())
	# The sample follows the same street. Both edges of the pan use
	# market coordinates so the rack, swatch and stair stay grounded.
	if screen(Vector2(276,337)).y>0:
		v.draw_rack(Rect2(screen(Vector2(304,215)),Vector2(85,61)*scale),g.world.get("dyeturn",false),g.Dye.veil(g))
		v.draw_person("xiaoman",screen(Vector2(276,326)),0,0,2*scale.y)
	if g.Dye.veil(g)=="table":v.gauze(Rect2(screen(Vector2(286,365)),Vector2(32,17)*scale))
	var point:=screen(g.Loft.BACK_STAIR)
	if point.y<455:
		var left:=point+Vector2(-16,-7)*scale
		v.draw_rect(Rect2(point+Vector2(-21,-8)*scale,Vector2(39,29)*scale),Color("#36241770"))
		for i in 5:
			var a:=left+Vector2(-1.5*i,5*i)*scale
			var b:=a+Vector2(34,0)*scale
			v.rack_timber(a,b,6*scale.y)
			v.draw_line(a-Vector2(0,3),b-Vector2(0,3),Color("#e4ac6a96"),1.,true)
		v.rack_timber(left+Vector2(2,-18)*scale,left+Vector2(-6,12)*scale,3*scale.x)
		for i in 3:v.draw_arc(point+Vector2(-23,10-i*2)*scale,(7-i)*scale.y,0,TAU,18,Color("#b49b6c"),2.1,true)

func draw(v,g)->void:
	outside(v,g)
	Mist.mist(v,Rect2(0,0,960,95),Color("#1d1714ba"),Color("#1d171400"))
	# The wooden returns are cut from the workshop. Keep the centre clear
	# for the dyed cloth and both ends of the narrow street.
	var wood:Texture2D=Scenery.fetch("loft")
	for x in [0.,932.]:
		v.draw_rect(Rect2(x+4,0,28,428),Color("#321c1170"))
		v.draw_texture_rect_region(wood,Rect2(x,0,28,425),Rect2(706,107,27,194))
		for y in [16.,393.]:
			v.draw_rect(Rect2(x,y,28,4),Color("#281605aa"))
			v.draw_line(Vector2(x,y),Vector2(x+28,y),Color("#eab77e99"),2)
	v.draw_texture_rect_region(wood,Rect2(0,0,960,18),WOOD_GRAIN)
	v.draw_texture_rect_region(wood,Rect2(0,414,960,26),WOOD_GRAIN,Color("#b08e70"))
	for y in [16.,415.,422.]:
		v.draw_rect(Rect2(0,y,960,1),Color("#eebe7f96"))
	Ink.wash(v,Vector2(103,44),Vector2(213,53),.94)
	Ink.drop(v,Vector2(29,42),Ink.HONEY,6)
	var lane:="坊前" if position<.15 else ("南埠" if position>.85 else "沿街")
	v.label_text(Vector2(45,49),"临街窗  ·  "+lane,21,Frame.PALE,true)
	var line:String=g.Loft.window_caption(g)
	if position>.01 and position<.99:line="顺着青石板往南，就是临水的后梯。"
	v.draw_rect(Rect2(0,440,960,100),Frame.NIGHT)
	Frame.ledge(v,self,line)
	Ink.action(v,FRONT,"A","坊前布架",FRONT.has_point(hover),Ink.HONEY if position<.5 else Frame.CELADON)
	Ink.action(v,SOUTH,"D","南埠后梯",SOUTH.has_point(hover),Ink.HONEY if position>=.5 else Frame.CELADON)
	Ink.action(v,EXIT,"E","离窗",EXIT.has_point(hover),Frame.CELADON)
	var middle:=SCALE.get_center()
	v.draw_line(middle-Vector2(86,0),middle+Vector2(86,0),Color(Frame.CELADON,.64),1.,true)
	for s in [-1,1]:Ink.drop(v,middle+Vector2(86*s,0),Frame.CELADON,4.)
	var hand:=middle+Vector2(172*position-86,0)
	v.draw_circle(hand,10,Frame.NIGHT,true,-1,true)
	var color:=Ink.GREEN if dragging or SCALE.has_point(hover) else Ink.HONEY
	v.draw_arc(hand,9,0,TAU,32,color,1.7,true)
	Ink.drop(v,hand,color,5)
