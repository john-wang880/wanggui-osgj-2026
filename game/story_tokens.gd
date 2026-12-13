extends RefCounted

# Reuse the objects themselves so their shapes and materials on the
# album cover match what the player will pick up in the scene.
const Light:=preload("res://room_light.gd")
const Fish:=preload("res://carp_knot_art.gd")
const Moon:=preload("res://tea_moon_art.gd")
const Plates:=preload("res://painting_cache.gd")

static func draw(v,id:String) -> void:
	match id:
		"gangway":
			var boat:=Plates.fetch("res://assets/newboat.png")
			v.draw_texture_rect(boat,Rect2(616,153,465,172),false)
			v.draw_set_transform(Vector2(425,210),.17)
			v.draw_texture_rect(preload("res://assets/boarding_plank.webp"),Rect2(-4,-9,290,27),false)
			v.draw_set_transform(Vector2.ZERO)
			v.draw_person("father",Vector2(517,224),2,0,1.93)
			v.draw_person("acheng",Vector2(588,236),1,0,1.92)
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
		"solo","duet":
			var solo:=id=="solo"
			var child:=Vector2(564,320) if solo else Vector2(476,307)
			player(v,v.g.jianzi.KICK,child,294. if solo else 205.,true)
			if not solo:player(v,v.g.jianzi.partner.KICK,Vector2(818,308),228.,false)
			var feather:=Vector2(751,112) if solo else Vector2(658,120)
			Light.wash(v,feather,Vector2(88,75),0,Color("#ffebb586"))
			v.g.jianzi.plume(v,feather,.48 if solo else -.59,2.4 if solo else 1.75)
		"stones":
			for i in 3:
				var p:=Vector2(530+108*i,238-i*31)
				v.g.skipping.ring(v,p,86.-i*18.,.92)
				v.g.skipping.ring(v,p,54.-i*16.,.65)
			v.g.skipping.stone(v,0,Vector2(815,125),87.,false)
			for i in 5:
				v.draw_circle(Vector2(756+7*i,164-12*sqrt(i)),4-i*.57,Color("#ecffffd0"),true,-1,true)
		"kite":
			Fish.cord(v,PackedVector2Array([Vector2(427,353),Vector2(522,293),Vector2(597,222),Vector2(661,128)]),.53)
			Light.wash(v,Vector2(692,134),Vector2(253,158),-.14,Color("#fff9d588"))
			v.g.kite.body(v,Vector2(661,128),368.,-.21)
		"hoop":
			Light.wash(v,Vector2(644,284),Vector2(142,22),.1,Color("#112424a0"))
			v.draw_texture_rect(v.g.hoop.IRON,Rect2(519,34,251,255),false)
			Fish.cord(v,PackedVector2Array([Vector2(756,102),Vector2(781,117),Vector2(852,116)]),.73)
		"flower":
			Light.wash(v,Vector2(690,293),Vector2(136,25),0.,Color("#241f13ce"))
			for at in [Vector2(450,85),Vector2(580,140)]:
				v.draw_set_transform(at,.24)
				v.draw_texture_rect(v.g.garden.BAMBOO,Rect2(-82,-11,225,22),false)
				v.draw_set_transform(Vector2.ZERO)
			for i in 6:
				v.draw_circle(Vector2(577.,17.+i*17.),2.+i*.47,Color("#d4f6fdc2"))
			v.g.garden.plant(v,Rect2(646,47,181,251),.96)

static func player(v,sprite:Texture2D,foot:Vector2,h:float,flip:bool)->void:
	Light.wash(v,foot,Vector2(73,12),0.,Color("#27231194"))
	var size:=sprite.get_size()*h/sprite.get_height()
	v.draw_set_transform(foot,0.,Vector2(-1 if flip else 1,1))
	v.draw_texture_rect(sprite,Rect2(-size*Vector2(.51,1),size),false)
	v.draw_set_transform(Vector2.ZERO)
