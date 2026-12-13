extends RefCounted

static var SILK: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/egret_flags.svg")

# Anchor the bamboo feet to the quay and bridge parapets. Both colours
# live in one small print so a whole course can be drawn in one batch.
static func flag(v,at:Vector2,left:bool,bridge:bool) -> void:
	var box:=Rect2(at-Vector2(13,84),Vector2(100,100))
	if left:
		box.position.x=at.x-87
		box.size.x=-100
	v.draw_texture_rect_region(SILK,box,Rect2(300 if bridge else 0,0,300,300))

static func dress(v) -> void:
	flag(v,Vector2(410,708),true,false)
	flag(v,Vector2(603,493),true,true)
	flag(v,Vector2(878,493),false,true)
	flag(v,Vector2(1311,440),false,false)
	flag(v,Vector2(241,426),true,false)
