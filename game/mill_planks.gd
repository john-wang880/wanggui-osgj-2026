extends RefCounted

# Each board has two possible rests, and a safe place on shore to lift it.
# Hit testing and the hover marker follow the board, not the old socket.
const WOOD := preload("res://assets/boarding_plank.webp")
const LONG := "longboard"
const SHORT := "shortboard"
const BOARDS := [LONG, SHORT]
const SPAN := [Vector2(1115,643),Vector2(1119,719),36.,Vector2(1103,643)]
const BRACE := [Vector2(1037,662),Vector2(988,632),16.,Vector2(1035,638)]
const RAMP := [Vector2(1122,705),Vector2(1226,715),28.,Vector2(1152,649)]
const SIDE := [Vector2(963,644),Vector2(967,703),28.,Vector2(951,631)]

static func rest(w:Dictionary,id:String,other:=false)->Array:
	if id==LONG:return SPAN if w.get("span",true)!=other else BRACE
	return RAMP if w.get("slope",true)!=other else SIDE

static func centre(board:Array)->Vector2:
	return board[0].lerp(board[1],.5)

static func contains(board:Array,p:Vector2)->bool:
	var a:Vector2=board[0]
	var b:Vector2=board[1]
	var local:Vector2=(p-a).rotated(-(b-a).angle())
	return Rect2(0,-board[2]*.5,a.distance_to(b),board[2]).grow(4.).has_point(local)

static func hit(w:Dictionary,p:Vector2)->String:
	for id in [SHORT,LONG]:
		if contains(rest(w,id),p):return id
	return ""

static func draw(v,board:Array,preview:=false)->void:
	var a:Vector2=board[0]
	var b:Vector2=board[1]
	var width:float=board[2]
	var size:=Vector2(a.distance_to(b),width)
	var theta:float=(b-a).angle()
	var frame:=Rect2(Vector2(0,-width*.5),size)
	# A cut of two or three wooden treads from the boarding scene.
	var run:=354. if board==SPAN or board==RAMP else 236.
	var grain:=Rect2(4,2,run,84)
	v.draw_set_transform(a+Vector2(2,5),theta)
	v.draw_rect(frame.grow(.7),Color("#10232c45") if preview else Color("#10232c93"))
	v.draw_set_transform(a,theta)
	v.draw_rect(frame.grow(1.1),Color("#33241a") if not preview else Color("#ffdd91"),not preview,1.4 if preview else -1.,preview)
	var tint:=Color("#ffeed4") if board==SPAN or board==BRACE else Color.WHITE
	v.draw_texture_rect_region(WOOD,frame,grain,Color("#fff4c0bb") if preview else tint)
	v.draw_line(frame.position,Vector2(size.x,-width*.5),Color("#ffdc94c9"),1.3,true)
	v.draw_set_transform(Vector2.ZERO)
