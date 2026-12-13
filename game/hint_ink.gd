extends RefCounted

# The three views are the same landmarks as the mother's route, but
# reading about them neither issues a paper nor credits a sighting.
const Supper:=preload("res://supper_sketch.gd")
const ROW:=Rect2(344,258,473,115)
const FIRST:=Rect2(468,233,225,134)
const PATH:=Color("#875830b3")
const SEPIA:=Color("#654f34")
const CAPTIONS:=["挂网的门","白花下的瓮","西渡乌篷","柳桥","布篷边的壶","茶铺小炉"]

static func route(topic:String)->String:
	if topic=="west":return "west"
	if topic=="tea":return "east"
	return ""

static func link(v,at:Vector2,hot:bool)->void:
	var ink:=Color("#a5321b") if hot else PATH
	for i in 3:
		v.draw_circle(at+Vector2(-12.+6.*i,0),1.4,ink,true,-1,true)
	var stroke:=PackedVector2Array([at+Vector2(1,-4),at+Vector2(11,0),at+Vector2(3,3)])
	v.draw_polyline(stroke,ink,1.7,true)

static func picture(topic:String,level:int)->Rect2:
	if topic=="home":return Supper.AREA
	if route(topic).is_empty():return Rect2()
	return FIRST if level==1 else ROW

static func draw(v,g,topic:String,level:int,hover:Rect2)->void:
	if topic=="home":
		Supper.draw(v,level)
		return
	var name_:=route(topic)
	if name_.is_empty():return
	var s=g.wayslip
	var views:Array=s.ROUTES[name_]
	var hot:=hover==ROW
	if level==1:
		s.vignette(v,views[2],FIRST)
		for j in [-1,1]:
			for i in 3:
				var at:=Vector2(581+j*(103.+9*i),319+i*4)
				v.draw_line(at,at+Vector2(j*(69-i*17),0),Color(PATH,.5-i*.08),1.,true)
		return
	var total:int=s.stage(g,name_)
	for i in 3:
		var mid:=Vector2(414+166*i,300)
		var id:int=views[i]
		s.vignette(v,id,Rect2(mid-Vector2(70,42),Vector2(140,84)))
		if i<2:link(v,mid+Vector2(83,0),hot)
		if i<total:s.prints.seal(v,mid+Vector2(53,-28),id,.95)
		if level==3:
			v.center(mid+Vector2(0,62),CAPTIONS[id],16,SEPIA,true)
