extends "res://southern_art.gd"

static var MILL: Texture2D:
	get: return Scenery.fetch("mill")
static var SKIFF: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")

func boat_at(p:Vector2)->void:
	draw_texture_rect(SKIFF,Rect2(p-Vector2(132,40),Vector2(264,91)),false)

func board_between(a:Vector2,b:Vector2,width:float)->void:
	timber(a,b,width)
	draw_set_transform(a,(b-a).angle(),Vector2.ONE)
	draw_texture_rect_region(MILL,Rect2(0,-width*.48,a.distance_to(b),width*.96),Rect2(1035,555,256,32))
	draw_set_transform(Vector2.ZERO)
	var normal:=a.direction_to(b).orthogonal()
	for i in 6:
		var p:=a.lerp(b,(i+.5)/6)
		draw_line(p-normal*width*.41,p+normal*width*.41,Color("#66513890"),1.3,true)

func mill_field()->void:
	var w:Dictionary=g.world
	# Paper racks flank the service stair and give its solid sides a visible outline.
	for row in [466,652]:
		for i in 2:
			var p:=Vector2(269+i*48,row)
			timber(p+Vector2(0,-71),p,6)
			timber(p-Vector2(4,61),p+Vector2(57,-61),3)
			draw_rect(Rect2(p+Vector2(2,-57),Vector2(44,46)),Color("#d9cba7"))
			draw_line(p+Vector2(3,-18),p+Vector2(44,-17),Color("#b7a983"),2)
	var frame:=Vector2(319,491) if w.get("frame_dry",false) else Vector2(321,566)
	var height:=56.0 if w.get("frame_dry",false) else 23.0
	for i in 8:draw_line(frame+Vector2(-31,i*height/8),frame+Vector2(31,i*height/8),Color("#baa784"),2)
	draw_rect(Rect2(frame.x-32,frame.y,65,height),WOOD,false,5)
	Waypost.draw(self,"mill_exit")
	mill_gate_sill()
	draw_texture_rect_region(MILL,Rect2(1082,662,279,30),Rect2(1033,824,279,30))
	draw_texture_rect_region(MILL,Rect2(1207,694,150,56),Rect2(1103,548,150,56))
	for post in [Vector2(922,717),Vector2(1007,718),Vector2(1118,715),Vector2(1217,716)]:
		timber(post+Vector2(0,16),post-Vector2(0,12),7)
	for i in 8:timber(Vector2(917,695+i*6),Vector2(1016,691+i*6),5)
	var raised:bool=not w.get("span",true) or w.get("clipped",false)
	if raised:
		board_between(Vector2(984,666),Vector2(1009,624),24)
	else:
		board_between(Vector2(965,678),Vector2(1018,672),26)
		timber(Vector2(1090,674),Vector2(1142,674),9)
	for id in g.Mill.Planks.BOARDS:
		g.Mill.Planks.draw(self,g.Mill.Planks.rest(w,id))
	g.scene_walk.clasp.hardware(self,w)
	g.sight.carry.paint_posts(self,w)
	if w.get("crew",false) and not w.get("rescued",false) and g.screen!="crossing":boat_at(Vector2(1286,750))

# The low timber and the two iron pieces are also visible when standing on the bank.
func mill_gate_sill()->void:
	var top:=PackedVector2Array([Vector2(535,637),Vector2(585,630),Vector2(598,637),Vector2(548,645)])
	draw_colored_polygon(top,Color("#80664b"))
	draw_polyline(PackedVector2Array([top[2],top[3],top[0]]),Color("#594934"),3,true)
	draw_line(Vector2(543,636),Vector2(569,633),Color("#564d3e"),2.6,true)
	draw_line(Vector2(549,640),Vector2(576,636),Color("#ad946e"),1.4,true)
	timber(Vector2(576,632),Vector2(575,609),7)
	timber(Vector2(600,634),Vector2(598,594),8)
	var broken:=PackedVector2Array([Vector2(575,617),Vector2(579,621),Vector2(583,621)])
	draw_polyline(broken,IRON,3,true)
	draw_polyline(PackedVector2Array([Vector2(580,621),Vector2(582,625),Vector2(585,627)]),Color("#bdab79"),1.6,true)
	var upper:=PackedVector2Array([Vector2(598,599),Vector2(602,602),Vector2(605,601),Vector2(606,596)])
	draw_polyline(upper,IRON,3,true)
	draw_polyline(upper,Color("#ada18a"),1.1,true)

static func quay_boat(t:float)->Vector2:
	return Vector2(661,686)+Vector2(72,9)*(1.0-smoothstep(0,.85,t))

static func departure_offset(t:float)->Vector2:
	return Vector2(128,30)*smoothstep(5.0,6.5,t)
