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

func mill_landing(rect:Rect2)->void:
	var a:=rect.position
	var w:=rect.size.x
	var h:=rect.size.y
	draw_rect(Rect2(a+Vector2(-3,7),Vector2(w+6,h)),Color("#101b1c77"))
	for x in [6.,w-7.]:
		draw_texture_rect_region(MILL,Rect2(a+Vector2(x-4,h-5),Vector2(9,27)),Rect2(1028,660,10,42),Color("#998c76"))
		draw_line(a+Vector2(x-10,h+23),a+Vector2(x+10,h+23),Color("#c6d598ab"),1.3,true)
	draw_rect(rect.grow(1.),Color("#3a2518"))
	draw_texture_rect_region(MILL,rect,Rect2(1102,552,w,h),Color("#d8c6b1"))
	draw_line(a,a+Vector2(w,0),Color("#f1d09f"),1.5,true)
	draw_line(a+Vector2(0,h),a+Vector2(w,h),Color("#3c281bd1"),5.,true)
	draw_line(a+Vector2(0,h-3),a+Vector2(w,h-3),Color("#ca9d6b"),1.6,true)
	for dx in [6.,w-7.]:
		var base:=a+Vector2(dx,h-6)
		draw_circle(base+Vector2(2,1),7,Color("#1c17167a"),true,-1.,true)
		draw_texture_rect_region(MILL,Rect2(base-Vector2(4,26),Vector2(9,28)),Rect2(1028,662,10,34),Color("#c9bba7"))
		draw_line(base-Vector2(4,26),base+Vector2(5,-26),Color("#f4d399"),3.,true)
		for k in 2:draw_line(base-Vector2(5,11+3*k),base+Vector2(6,-10-3*k),Color("#b89361"),1.5,true)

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
	# Use the same wood, posts and worn lip for both low landings. The
	# stone wall between them is visible when the two planks are away.
	var quays=g.Mill
	for edge in [quays.PLATFORM,quays.PIER]:
		mill_landing(edge)
	# The front beam of the upper pier shows the drop to the service walk.
	draw_line(Vector2(1045,662),Vector2(1311,662),Color("#35201494"),6.,true)
	draw_line(Vector2(1045,659),Vector2(1311,659),Color("#e8ca91a8"),1.4,true)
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
