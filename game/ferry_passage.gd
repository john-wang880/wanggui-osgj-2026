extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const DEFAULT := ["father","chengsu","douzi","basket"]
const NEXT := Rect2(765,477,179,42)
const DEPART := Vector2(1286,750)
const NIGHT := Color("#0a2224")
const FAMILY := ["father","chengsu","douzi"]
const UP := {"father":3.65,"chengsu":4.48,"douzi":4.60}
const DOWN := {"acheng":.85,"father":1.11,"chengsu":1.4,"douzi":1.52,"boatwoman":1.67}

# The same bench is occupied on both banks. The original walking coordinates
# belong to the save; only the on-screen figures follow the boat.
static func bench(order:Array,id:String)->Vector2:
	var index:=order.find(id)
	return Vector2(-73+index*36,7-index*1.9)

static func layout(g)->Array:
	var order:Array=g.world.get("ferry_seating",[])
	return order if g.ferry_seats.valid_layout(order) else DEFAULT

static func seated(g,id:String)->bool:
	if id=="basket":return true
	if g.screen=="arriving":return g.crossing_time<DOWN[id]
	return g.crossing_time>=UP[id] or (id=="father" and g.world.get("gangway_walked",false))

static func passengers(v,g,boat:Vector2)->void:
	var order:=layout(g)
	for id in order:
		if seated(g,id):
			g.ferry_seats.figure(v,order,id,boat+bench(order,id),.33)

static func stand(order:Array,id:String)->Vector2:
	if id=="acheng":return Vector2(-100,15)
	if id=="boatwoman":return Vector2(62,4)
	return bench(order,id)+Vector2(0,9)

static func board(start:Vector2,id:String,t:float,seat:Vector2)->Vector2:
	if id=="boatwoman":return start.lerp(seat,smoothstep(.2,1.2,t))
	if id=="acheng":
		var lip:=Vector2(1204,713)
		if t<4.15:return start.lerp(lip,smoothstep(3.1,4.15,t))
		return lip.lerp(seat,smoothstep(4.15,4.94,t))
	var helper:=id=="adu"
	var begin:=0. if helper or id=="father" else (.82 if id=="chengsu" else .94)
	var f:=clampf((t-begin)/3.65,0.,1.)
	var side:Vector2={"father":Vector2(-10,-2),"adu":Vector2(16,7),"chengsu":Vector2(-11,-7),"douzi":Vector2(15,5)}[id]
	var ramp:=Vector2(1108,616)+side
	var turn:=Vector2(1116,703)+side
	var tip:=Vector2(1220,711)+side
	if f<.53:return start.lerp(ramp,f/.53)
	if f<.67:return ramp.lerp(turn,(f-.53)/.14)
	if f<.87:return turn.lerp(tip,(f-.67)/.20)
	# A-Du steadies the board from the landing until the boat is clear.
	if helper:return tip.lerp(Vector2(1220,675),smoothstep(3.3,4.1,t))
	return tip.lerp(seat,(f-.87)/.13)

static func disembark(start:Vector2,id:String,t:float,finish:Vector2)->Vector2:
	var delay:float=DOWN[id]
	var duration:=1.98 if id=="boatwoman" else 2.15
	var f:=clampf((t-delay)/duration,0,1)
	var side:Vector2={"father":Vector2(-7,0),"chengsu":Vector2(-6,-8),"douzi":Vector2(17,4),"acheng":Vector2(-20,1),"boatwoman":Vector2(19,-2)}[id]
	var bank:=Vector2(515,706)+side
	var near:=Vector2(476,617)+side
	if f<.44:return start.lerp(bank,f/.44)
	if f<.76:return bank.lerp(near,(f-.44)/.32)
	return near.lerp(finish,(f-.76)/.24)

# Ease from the walking view to a closer shot of the deck. Only the
# world canvas moves, so dialogue and the first playable frame keep their
# usual camera even if the player skips halfway through.
static func camera(g)->Transform2D:
	var out:bool=g.screen=="crossing"
	var t:float=g.crossing_time
	var blend:=smoothstep(.25,4.55,t) if out else 1.-smoothstep(.61,3.72,t)
	var zoom:=lerpf(g.zoom_factor,1.42 if out else 1.51,blend)
	var close:=Vector2(1230,689) if out else Vector2(642,653)
	var viewport:=Vector2(960,540)
	var street:Vector2=g.cam+viewport*.5/g.zoom_factor
	var origin:Vector2=viewport*.5-street.lerp(close,blend)*zoom
	origin=origin.clamp(viewport-g.Map.SIZE[g.room]*zoom,Vector2.ZERO)
	return Transform2D(Vector2.RIGHT*zoom,Vector2.DOWN*zoom,origin)

static func skip(g)->void:
	if g.screen=="arriving":g.Mill.finish_arrival(g)
	elif g.world.get("own_mooring",false):g.mooring.open(g,true)
	else:g.Mill.land(g)

static func caption(g)->String:
	if g.screen=="arriving":
		if g.world.get("moored_family",false):return "缆绳绷住了。爹，踩着我的脚印上来。"
		return "船头轻轻碰上石阶。阿澄先迈上西渡，回过身来。"
	if g.crossing_time>4.9:return "沈娘轻轻一撑，船离了纸坊。"
	if g.crossing_time>2.5:return "程素牵住豆子的手，一步一步走下亮着的矮坡。"
	if g.world.get("gangway_walked",false):return "爹已经坐稳，隔着船沿，朝我们招了招手。"
	return "阿渡伸过胳膊。陈和借着他的肩，把伤脚放平。"

static func draw(v,g)->void:
	Art.mist(v,Rect2(0,392,960,148),Color(NIGHT,0),NIGHT)
	var action:="踏上西渡" if g.screen=="arriving" else ("到船头接缆" if g.world.get("own_mooring",false) else "直接靠岸")
	v.label_text(Vector2(42,495),caption(g),20,v.CREAM,true)
	Ink.action(v,NEXT,"E",action,false,Ink.HONEY)
