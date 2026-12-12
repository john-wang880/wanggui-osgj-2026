extends RefCounted

# Reuse the objects themselves so their shapes and materials on the
# album cover match what the player will pick up in the scene.
const Light:=preload("res://room_light.gd")
const Fish:=preload("res://carp_knot_art.gd")
const Moon:=preload("res://tea_moon_art.gd")
const Plates:=preload("res://painting_cache.gd")

static func draw(v,id:String) -> void:
	match id:
		"shuttle":
			var eye:=Vector2(522,209)
			var path:=PackedVector2Array()
			for i in 33:
				var t:=i/32.
				path.append(Vector2(850,182).lerp(eye,t)+Vector2(50.,96.)*sin(t*PI))
			Fish.cord(v,path,1.)
			var wood:=preload("res://assets/netting_needle.webp")
			var box:=Rect2(-87,-27,387,78)
			Light.wash(v,Vector2(627,172),Vector2(349,139),-.36,Color("#ffd2815e"))
			v.draw_set_transform(eye+Vector2(6,11),-.36)
			v.draw_texture_rect(wood,box,false,Color("#041821aa"))
			v.draw_set_transform(eye,-.36)
			v.draw_texture_rect(wood,box,false)
			v.draw_set_transform(Vector2.ZERO)
		"carp":
			var hook:=Vector2(574,138)
			Light.wash(v,Vector2(659,169),Vector2(258,158),0,Color("#ffca5a63"))
			Fish.cord(v,PackedVector2Array([Vector2(554,-12),Vector2(566,72),hook]),.8)
			Fish.fish(v,Vector2(637,173),263,.49)
			v.draw_circle(hook,7,Color("#542213"),true,-1,true)
			v.draw_circle(hook,4,Color("#f69241"),true,-1,true)
		"moon":
			var center:=Vector2(643,150)
			Light.wash(v,center,Vector2(219,219),0.,Color("#ffe2a6b3"))
			Fish.cord(v,PackedVector2Array([Vector2(632,-9),Vector2(643,38),Vector2(657,-9)]),.72)
			Moon.prepare_weave()
			v.draw_circle(center+Vector2(3,7),130,Color("#27151187"),true,-1,true)
			v.draw_set_transform(center,0.,Vector2(.57,.57))
			v.draw_polygon(Moon.disc,PackedColorArray([Color("#ffe4b4")]),Moon.tex,Moon.WEAVE)
			v.draw_set_transform(Vector2.ZERO)
			for r in [84.,114.,127.]:
				v.draw_arc(center,r,0,TAU,100,Color("#853919"),7,true)
				v.draw_arc(center-Vector2(0,1),r,0,TAU,100,Color("#ffcd7e"),3,true)
			Moon.marble(v,center+Vector2(78,60))
			Moon.rabbit(v,center,149)
		"egret":
			Light.wash(v,Vector2(720,159),Vector2(256,197),0,Color("#ffe0a15f"))
			var bird:=Plates.fetch("res://assets/egret_flying.webp")
			v.draw_texture_rect(bird,Rect2(566,26,286,268),false)
			for at in [Vector2(859,135),Vector2(891,99),Vector2(824,189)]:
				v.g.egret_run.Paint.plume(v,at,-.38,Color("#d7fcf2"))
