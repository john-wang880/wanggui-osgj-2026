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
		for side in [-1,1]:
			draw_texture_rect(Yoke.SHADOW,Rect2(53*factor*side-21,0,43,8),false)
	Yoke.rig(self,Vector2(0,h),factor,angle,sway,bag)
