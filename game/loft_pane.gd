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
const WALK:=Rect2(603,489,214,40)
const SELECT:=Rect2(314,489,133,40)
const LOOKS:=["dyer","xiaoman","swatch_table","south"]
const NAMES:=["去翻晾布","下楼找小满","去看小样","从后梯下楼"]
var choice:=0
var brushed:=false
var position:=0.
var dragging:=false
var along_sill:=false
var origin:=Vector2.ZERO
var hover:=Vector2(-1,-1)

func settle(g,side:int)->void:
	if side!=g.loft_look or side==0 and choice==3:choice=0
	if side==1:choice=3
	g.loft_look=side
	position=float(side)
	dragging=false
	g.renderer.queue_redraw()

const CAPTION:=["晾布架","小满","样桌","南埠后梯"]
const ANCHORS:=[Vector2(346,188),Vector2(276,228),Vector2(324,347),Vector2(140,715)]

func pointer()->Vector2:
	return screen(ANCHORS[choice])-Vector2(0,31)

func landmark(at:Vector2)->int:
	if (position==0. and choice<3 or position==1. and choice==3) and Rect2(pointer()-Vector2(50,17),Vector2(100,52)).has_point(at):return choice
	if position==0.:
		if Rect2(screen(Vector2(285,190)),Vector2(188,138)).has_point(at):return 0
		if Rect2(screen(Vector2(250,239)),Vector2(72,143)).has_point(at):return 1
		if Rect2(screen(Vector2(240,337)),Vector2(242,70)).has_point(at):return 2
	elif position==1. and at.distance_to(screen(Vector2(140,739)))<55.:return 3
	return -1

func walk_to(g,site:int)->void:
	if dragging or site<0:return
	leave(g)
	g.scene_walk.descend(g,LOOKS[site])

func turn(g)->void:
	if dragging or position!=0:return
	choice=(choice+1)%3;g.renderer.queue_redraw()

func leave(g)->void:
	settle(g,g.loft_look)
	g.screen="walk"

func key(g,k:Key)->void:
	match k:
		KEY_F:turn(g)
		KEY_T:walk_to(g,choice)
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
	if WALK.has_point(at):return 5
	if SELECT.has_point(at):return 6
	var site:=landmark(at)
	if site>=0:return site+10
	return 0

func input(g,e:InputEventMouse,at:Vector2)->void:
	if dragging or focus(hover)!=focus(at) or e is InputEventMouseButton:g.renderer.queue_redraw()
	hover=at
	if not dragging and e is InputEventMouseMotion:
		var site:=landmark(at)
		if site>=0 and choice!=site:
			choice=site
			g.renderer.queue_redraw()
	if dragging and origin.distance_to(at)>8.:brushed=true
	if e is InputEventMouseButton:
		if e.pressed:
			match e.button_index:
				MOUSE_BUTTON_RIGHT:leave(g)
				MOUSE_BUTTON_WHEEL_UP:settle(g,0)
				MOUSE_BUTTON_WHEEL_DOWN:settle(g,1)
				MOUSE_BUTTON_LEFT:
					if WALK.has_point(at):walk_to(g,choice)
					elif SELECT.has_point(at):turn(g)
					elif EXIT.has_point(at):leave(g)
					elif FRONT.has_point(at):settle(g,0)
					elif SOUTH.has_point(at):settle(g,1)
					elif SCALE.has_point(at) or WINDOW.has_point(at):
						dragging=true;origin=at;along_sill=SCALE.has_point(at);brushed=along_sill
						slide(g,at)
		elif dragging and e.button_index==MOUSE_BUTTON_LEFT:
			slide(g,at)
			settle(g,roundi(position))
			if not brushed and landmark(at)==landmark(origin):walk_to(g,landmark(at))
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
	if not dragging:
		var mark:=pointer()
		var wing:float=CAPTION[choice].length()*9.+13.
		Ink.wash(v,mark,Vector2(wing+50.,37.))
		v.center(mark+Vector2(0,6),CAPTION[choice],17,Frame.PALE,true)
		for signum in [-1,1]:
			Ink.drop(v,mark+Vector2(signum*wing,0),Frame.GOLD,4.)
		Ink.drop(v,mark+Vector2(0,23),Ink.SHADOW,9.)
		Ink.drop(v,mark+Vector2(0,23),Frame.GOLD,6.)
		if position==0:Ink.action(v,SELECT,"F","换一处",SELECT.has_point(hover),Frame.CELADON)
		Ink.action(v,WALK,"T",NAMES[choice],WALK.has_point(hover),Ink.HONEY)
	Ink.action(v,EXIT,"E","离窗",EXIT.has_point(hover),Frame.CELADON)
	var middle:=SCALE.get_center()
	v.draw_line(middle-Vector2(86,0),middle+Vector2(86,0),Color(Frame.CELADON,.64),1.,true)
	for s in [-1,1]:Ink.drop(v,middle+Vector2(86*s,0),Frame.CELADON,4.)
	var hand:=middle+Vector2(172*position-86,0)
	v.draw_circle(hand,10,Frame.NIGHT,true,-1,true)
	var color:=Ink.GREEN if dragging or SCALE.has_point(hover) else Ink.HONEY
	v.draw_arc(hand,9,0,TAU,32,color,1.7,true)
	Ink.drop(v,hand,color,5)
