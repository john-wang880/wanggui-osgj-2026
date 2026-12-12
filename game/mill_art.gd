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
	signpost(Vector2(82,560),"后巷")
	mill_gate_sill()
	draw_texture_rect_region(MILL,Rect2(1082,662,279,30),Rect2(1033,824,279,30))
	draw_texture_rect_region(MILL,Rect2(1207,694,150,56),Rect2(1103,548,150,56))
	for post in [Vector2(922,717),Vector2(1007,718),Vector2(1118,715),Vector2(1217,716)]:
		timber(post+Vector2(0,16),post-Vector2(0,12),7)
	for i in 8:timber(Vector2(917,695+i*6),Vector2(1016,691+i*6),5)
	var raised:bool=not w.get("span",true) or w.get("clipped",false)
	if raised:
		board_between(Vector2(984,666),Vector2(1009,624),24)
		draw_arc(Vector2(981,685),7,-PI,PI,18,GOLD if w.get("clipped",false) else IRON,3,true)
	else:
		board_between(Vector2(965,678),Vector2(1018,672),26)
		timber(Vector2(1090,674),Vector2(1142,674),9)
	if w.get("span",true):board_between(Vector2(1115,646),Vector2(1119,715),36)
	else:board_between(Vector2(1028,657),Vector2(991,634),12)
	if w.get("slope",true):board_between(Vector2(1122,705),Vector2(1226,715),28)
	else:board_between(Vector2(963,648),Vector2(967,700),28)
	var top:=Vector2(1171,560);var low:=Vector2(1208,627)
	timber(Vector2(1171,649),top,6);timber(top,top+Vector2(14,0),4)
	timber(Vector2(1208,650),low,6)
	var seat:String=w.get("lamp_seat","bag")
	if seat!="bag":
		var lamp_at:=low if seat=="low" else top+Vector2(13,0)
		glow(lamp_at,40);draw_texture_rect(LAMP,Rect2(lamp_at-Vector2(8,0),Vector2(16,21)),false)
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

static func disembark_point(end:Vector2,id:String,t:float)->Vector2:
	var offset:Vector2={"father":Vector2(-36,-3),"chengsu":Vector2(-4,-10),"douzi":Vector2(14,-2)}[id]
	var start:=quay_boat(t)+offset
	var delay:float=.53 if id=="father" else (1.12 if id=="chengsu" else 1.23)
	var f:=clampf((t-delay)/2.35,0,1)
	var bank:=Vector2(515,706)+offset*.28
	var near:=Vector2(476,617)+offset*.38
	if f<.44:return start.lerp(bank,f/.44)
	if f<.76:return bank.lerp(near,(f-.44)/.32)
	return near.lerp(end,(f-.76)/.24)

static func departure_offset(t:float)->Vector2:
	return Vector2(128,30)*smoothstep(5.0,6.5,t)

static func boarding_point(start:Vector2,id:String,t:float,seats:Array=[])->Vector2:
	var wait_:float={"father":0.0,"adu":.06,"chengsu":1.0,"douzi":1.08}.get(id,0.0)
	var f:=clampf((t-wait_)/3.85,0,1)
	var seat:Vector2={"father":Vector2(1251,742),"adu":Vector2(1241,749),"chengsu":Vector2(1284,741),"douzi":Vector2(1299,747)}[id]
	if seats.size()==4:
		var index:=seats.find(id)
		if index>=0:seat=Vector2(1242+index*20,744-index)
		elif id=="adu":seat=Vector2(1317,748)
	var side:Vector2={"father":Vector2(-10,-2),"adu":Vector2(13,6),"chengsu":Vector2(-11,-7),"douzi":Vector2(15,5)}[id]
	var line:Array[Vector2]=[start,Vector2(1108,616)+side,Vector2(1116,703)+side,Vector2(1220,711)+side,seat]
	var spans:=[0.0,.53,.67,.87,1.0]
	for i in 4:
		if f<=spans[i+1]:
			var p:Vector2=line[i].lerp(line[i+1],inverse_lerp(spans[i],spans[i+1],f))
			if f>0 and f<1:p.y+=sin(t*15)*1.2
			return p+departure_offset(t)
	return seat+departure_offset(t)
