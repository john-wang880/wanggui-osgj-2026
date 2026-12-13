extends RefCounted

const Plank:=preload("res://waypost.gd")
const LOFT:=preload("res://dye_loft.gd")
const SHADOW:=Color("#38241a")
const GRAIN:=Color("#e8ba79")
const TOP:=Vector2(-30,-65)
const RUN:=Vector2(3.5,7.5)

static func hit(at:Vector2)->String:
	for place in ["up_front","up_back"]:
		var foot:=LOFT.FRONT_STAIR if place=="up_front" else LOFT.BACK_STAIR
		var delta:=at-foot
		if delta.y>=TOP.y-16. and delta.y<=6. and absf(delta.x-delta.y*.46)<25.:return place
	return ""

static func steps(v,foot:Vector2,scale:Vector2,front:bool)->void:
	var start:=foot+TOP*scale
	var toe:=start+RUN*8*scale
	var span:=Vector2(23*scale.x,0)
	var shade:=Vector2(9,9)*scale
	v.draw_colored_polygon(PackedVector2Array([start-span,start+span,toe+span+shade,toe-span+shade]),Color("#30221d6c"))
	v.draw_line(toe-span,toe+span,Color("#30170cd1"),15.*scale.y,true)
	for i in 9:
		var p:=start+RUN*i*scale
		var plank:=Rect2(p-span,Vector2(span.x*2,8.3*scale.y))
		v.draw_texture_rect_region(Plank.PLANK,plank,Rect2(190+i%3*12,7,92,42),Color("#d4ac7a"))
		v.draw_line(p-span+Vector2(0,6)*scale,p+span+Vector2(0,6)*scale,SHADOW,3.4*scale.y,true)
		v.draw_line(p-span,p+span,Color(GRAIN,.85),1.6*scale.y,true)
		for side in [-1,1]:v.draw_circle(p+span*side*.77+Vector2(0,2)*scale,scale.x,SHADOW,true,-1,true)
	for side in [-1,1]:
		var top:Vector2=start+span*side
		var base:Vector2=toe+span*side
		var rise:=Vector2(0,18)*scale
		v.timber(top,base,4*scale.x)
		for step in [top,top.lerp(base,.5),base]:
			v.timber(step,step-rise,4.5*scale.x)
			v.draw_circle(step-rise,3.*scale.x,GRAIN,true,-1,true)
		v.timber(top-rise,base-rise,4.*scale.x)
		v.draw_line(top-rise-Vector2(0,1),base-rise-Vector2(0,1),Color(GRAIN,.76),1.2*scale.x,true)
	var post:=toe-span
	if front:
		# A little offcut tied to the rail uses the same print as the rack.
		var pattern:Texture2D=v.FLOWER_CLOTH
		var flap:=Rect2(post-Vector2(14,15)*scale,Vector2(17,16)*scale)
		v.draw_texture_rect_region(pattern,flap,Rect2(pattern.get_size()*Vector2(.02,.05),pattern.get_size()*Vector2(.31,.49)))
		v.draw_line(post-Vector2(5,16)*scale,post+Vector2(4,-16)*scale,GRAIN,2.1*scale.y,true)
	else:
		for i in 3:
			v.draw_arc(post+Vector2(-5,4-i*2)*scale,(8-i)*scale.x,0,TAU,21,SHADOW,3*scale.x,true)
			v.draw_arc(post+Vector2(-5,4-i*2)*scale,(8-i)*scale.x,0,TAU,21,GRAIN,1.7*scale.x,true)
