extends Node2D

const Yoke:=preload("res://caltrop_yoke.gd")
var g
var loose:=false
var last_fall:=-1.
var bag:Dictionary={}
var on_shoulder:=false
var angle:=0.0
var sway:=0.0
var factor:=1.0
var last_weight:=-1
var on_stand := false

func _init()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	self_modulate=Color("#fff3dc")

func sync(game,fruit:bool)->void:
	g=game;loose=fruit;bag=Yoke.record(g.world)
	if loose:
		visible=bag.get("loose_room","")==g.room
		if visible:
			position=bag.loose
			if last_fall!=g.chestnuts.airborne:
				last_fall=g.chestnuts.airborne
				queue_redraw()
		else:last_fall=-1.
		return
	on_shoulder=bag.state=="carried"
	visible=on_shoulder or bag.room==g.room
	if not visible:return
	factor=1.08 if g.room=="home" else .94
	var bob:float=sin(g.chestnuts.strides*2)*1.5 if on_shoulder and g.moving else 0.0
	position=g.drawn_hero+Vector2(0,1) if on_shoulder else bag.at
	angle=g.chestnuts.imbalance(bag)*.8+g.chestnuts.swing*.13 if on_shoulder else 0.0
	sway=g.chestnuts.swing*.55 if on_shoulder else 0.0
	if on_shoulder:position.y+=bob
	var stand: bool = not on_shoulder and g.room == "home" and bag.at == Yoke.START
	if stand:
		# On the short indoor rack only the heavier basket reaches the floor.
		angle = clampf(g.chestnuts.imbalance(bag) * .73, -.135, .135)
	if stand != on_stand:
		on_stand = stand
		queue_redraw()
	var weight:=int(bag.left)*10+int(bag.right)
	if on_shoulder or last_weight!=weight:queue_redraw()
	last_weight=-1 if on_shoulder else weight

func fallen()->void:
	var y=g.chestnuts
	if last_fall>0.:
		var t:=1.-last_fall/Yoke.FALL
		var p:Vector2=(y.departed-position)*(1.-t)
		if t<.69:
			p.y-=sin(PI*t/.69)*17.
		else:
			p.y-=sin(PI*(t-.69)/.31)*5.
		draw_texture_rect(Yoke.SHADOW,Rect2(p.x-12,-3,24,6),false,Color(1,1,1,t))
		draw_set_transform(p,TAU*(t-1.)*.67*signf(position.x-y.departed.x),Vector2.ONE)
		draw_texture_rect(Yoke.FRUIT,Rect2(-11,-13,22,16),false)
		draw_set_transform(Vector2.ZERO)
		return
	Yoke.Light.wash(self,Vector2(0,-3),Vector2(26,17),0.,Color("#ffcc6280"))
	draw_texture_rect(Yoke.SHADOW,Rect2(-15,-4,30,8),false)
	draw_set_transform(Vector2.ZERO,0.,Vector2(1.,.4))
	draw_arc(Vector2.ZERO,15,.18,PI-.18,23,Yoke.GOLD,1.3,true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(Yoke.FRUIT,Rect2(-11,-13,22,16),false)
	Yoke.Ink.drop(self,Vector2(-10,-12),Color("#fffab2"),3.)

func _draw()->void:
	if bag.is_empty():return
	if loose:
		fallen()
		return
	var h:=(-66.0 if on_shoulder else -29.0)*factor
	if not on_shoulder:
		if on_stand:
			h = -48.0 * factor
			draw_texture_rect(Yoke.SHADOW, Rect2(-26, -5, 52, 13), false)
			draw_texture_rect(preload("res://assets/yoke_stand.webp"), Rect2(-10, h - 5, 20, 61), false)
		for side in [-1,1]:
			var x := 53.0 * factor * cos(angle) * float(side)
			var contact := clampf(.50 + sin(angle) * float(side) * 4.0, .05, 1.0) if on_stand else 1.0
			draw_texture_rect(Yoke.SHADOW, Rect2(x - 27, -4, 54, 15), false, Color(1,1,1,.52 + contact * .48))
			if on_stand:
				draw_texture_rect(Yoke.SHADOW, Rect2(x - 20, -2, 40, 10), false, Color(1,1,1,contact))
	Yoke.rig(self,Vector2(0,h),factor,angle,sway,bag)
