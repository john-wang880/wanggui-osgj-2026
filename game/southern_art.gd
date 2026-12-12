extends "res://waterside.gd"
const MARKET=preload("res://assets/market.png")
const MARSH=preload("res://assets/marsh.png")

func signpost(at:Vector2,words:String)->void:
	var foot := at - Vector2(0,36)
	var half := maxf(22, 6.5*words.length()+10)
	timber(at-Vector2(0,2),foot-Vector2(0,14),5)
	var edge := PackedVector2Array([foot+Vector2(-half,-10),foot+Vector2(half-4,-11),
		foot+Vector2(half,-8),foot+Vector2(half-1,10),foot+Vector2(-half+3,11),foot+Vector2(-half,8)])
	draw_colored_polygon(edge,Color("#68432b"))
	draw_polyline(edge,Color("#3d291d"),1.5,true)
	draw_line(edge[0]+Vector2(2,1),edge[1]+Vector2(-1,1),Color("#e9bc78"),1.5,true)
	draw_line(edge[4]-Vector2(0,1),edge[3]-Vector2(0,1),Color("#ae8054"),1,true)
	for side in [-1,1]:
		var nail := foot+Vector2((half-4)*side,0)
		draw_circle(nail,1.8,Color("#382e21"),true,-1,true)
		draw_circle(nail-Vector2(0,.7),1,Color("#d8b581"),true,-1,true)
	center(foot+Vector2(0,6),words,13,Color("#321e17"),true)
	center(foot+Vector2(0,5),words,13,Color("#ffe7b8"),true)

func stair_sign(at:Vector2,s:String)->void:
	var left:=at+Vector2(-16,-7)
	for i in 5:
		var start:=left+Vector2(-i*1.5,5*i)
		rack_timber(start,start+Vector2(34,0),6)
	rack_timber(left+Vector2(2,-18),left+Vector2(-6,12),3)
	signpost(at+Vector2(-24,7),s)
	if s=="上楼廊":
		draw_texture_rect_region(FLOWER_CLOTH,Rect2(at.x-41,at.y-16,21,25),Rect2(0,0,240,260))
	else:
		for i in 3:draw_arc(at+Vector2(-23,10-i*2),7-i,0,TAU,18,Color("#b49b6c"),1.6,true)

func loft_field()->void:
	var crossing:Vector2=g.Loft.ACROSS.get_center()
	var parked:Vector2=g.Loft.PARKED.get_center()
	for width in [-76,76]:
		var shift:=Vector2(width,10)
		var marks:=PackedVector2Array([crossing+shift,Vector2(crossing.x,parked.y-15)+shift,Vector2(crossing.x-10,parked.y)+shift,parked+shift])
		draw_polyline(marks,Color("#705e494e"),2.8,true)
		draw_arc(parked+shift,5,0,TAU,12,Color("#947746"),1.7,true)
	signpost(Vector2(146,725),"坊前梯")
	signpost(Vector2(1391,714),"南埠后梯")

func market_field()->void:
	stair_sign(g.Map.Loft.FRONT_STAIR,"上楼廊");stair_sign(g.Map.Loft.BACK_STAIR,"染坊后梯")
	for id in ["north_w","north_e","reed_w","reed_e"]:
		var b:Dictionary=g.local_spots[id]
		signpost(b.p+Vector2(28,0),{"north_w":"西岸","north_e":"东岸","reed_w":"芦湾西口","reed_e":"芦湾东口"}[id])
	draw_circle(Vector2(1057,654),3.5,Color("#4c4e47"),true,-1,true)
	draw_arc(Vector2(1057,653),2.7,2.7,5.8,8,Color("#ddb570"),1.4,true)
	draw_polyline(PackedVector2Array([Vector2(1045,674),Vector2(1052,673),Vector2(1058,675),Vector2(1067,673)]),Color("#615a48"),1.7,true)
	draw_rack(Rect2(304,215,85,61),g.world.get("dyeturn",false),g.Dye.veil(g))
	if g.Dye.veil(g)=="table":gauze(Rect2(286,365,32,17))

func pontoon()->void:
	var top:=469.0
	for i in 8:
		var x:=506.0+i*75.0
		var y:=top+sin(i*.9)*1.8
		draw_rect(Rect2(x+1,y+6,76,33),Color("#203d37b8"))
		for j in 7:
			var p:=Vector2(x,y+j*4.8)
			draw_line(p,p+Vector2(76,0),Color("#6b6142"),4.4,true)
			draw_line(p-Vector2(0,1),p+Vector2(75,-1),Color("#bdac76") if j%2==0 else Color("#ae9962"),1,true)
		# Worn planks share the same painted grain as the two landing stages.
		draw_texture_rect_region(MARSH,Rect2(x+1,y+1,74,26),Rect2(323+(i%3)*5,475,67,18))
		for n in [9,64]:draw_line(Vector2(x+n,y-2),Vector2(x+n-1,y+30),Color("#67543a"),3,true)
		if i%2==0:
			timber(Vector2(x+10,y+1),Vector2(x+10,y-16),4)
			draw_line(Vector2(x+10,y-16),Vector2(x+157,y-14),Color("#9b8156"),1.7,true)
	if g.world.get("gangway",false):
		for i in 2:
			draw_texture_rect_region(MARSH,Rect2(409+i*49,470,50,30),Rect2(326+i*5,474,59,21))
		for x in [414,501]:draw_line(Vector2(x,471),Vector2(x+1,499),WOOD,3,true)
	else:
		for i in 6:timber(Vector2(411+i*3,454),Vector2(411+i*3,480),4)
		draw_line(Vector2(425,459),Vector2(511,482),Color("#9e8b60"),1.7,true)

func marsh_field()->void:
	pontoon()
	var gate:=Vector2(1231,161)
	if not g.world.get("towpath",false):
		for i in 5:timber(gate+Vector2(-12+5*i,-21),gate+Vector2(-12+5*i,0),4)
		draw_line(gate+Vector2(-15,-8),gate+Vector2(14,-6),EDGE,2,true)
	signpost(Vector2(122,67),"南市西埠")
	signpost(Vector2(1450,131),"南市东埠")
	if g.notes.has("egret") and g.bird_time<=0:egret(Vector2(1320,438),0.25,true)

func egret(p:Vector2,phase:float,perched:bool)->void:
	var ivory:=Color("#eeeada")
	var shadow:=Color("#a9b6a7")
	var rise:=7.0 if perched else 15*cos(phase)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-14,4),p+Vector2(-4,-2),p+Vector2(6,-2),p+Vector2(3,4)]),ivory)
	draw_polyline(PackedVector2Array([p+Vector2(-8,2),p+Vector2(-15,-rise),p+Vector2(-25,-rise-2)]),shadow,2.8,true)
	draw_polyline(PackedVector2Array([p+Vector2(-4,1),p+Vector2(0,-rise-3),p+Vector2(9,-rise-7)]),ivory,3,true)
	draw_polyline(PackedVector2Array([p+Vector2(3,0),p+Vector2(5,-6),p+Vector2(10,-8)]),ivory,2.6,true)
	draw_line(p+Vector2(10,-8),p+Vector2(16,-7),Color("#c49b56"),1.5,true)
	if perched:
		draw_line(p+Vector2(-4,4),p+Vector2(-3,12),WOOD,1.3,true)

func bird_flight()->void:
	var t:float=clampf(1-g.bird_time/3.2,0,1)
	var p:=Vector2(1250,492).lerp(Vector2(1320,438),t)+Vector2(-117*sin(PI*t),-84*sin(PI*t))
	egret(p,t*TAU*7,false)

