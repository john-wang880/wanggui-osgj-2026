extends Node2D

const Yoke:=preload("res://caltrop_yoke.gd")
var g
var loose:=false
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
		if visible:position=bag.loose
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

func _draw()->void:
	if bag.is_empty():return
	if loose:
		draw_texture_rect(Yoke.SHADOW,Rect2(-11,-3,22,5),false)
		draw_texture_rect(Yoke.FRUIT,Rect2(-10,-12,21,15),false)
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
