extends RefCounted

# Progress belongs to the paper from the instant of recognition. This
# brief impression is disposable, so closing the paper never costs a seal.
const Ink:=preload("res://glance_ink.gd")
const GOLD:=Color("#ffdb88")
const LAND:=.93
const END:=1.22
var id:=-1
var slot:=-1
var age:=0.
var origin:=Vector2.ZERO

func lift(g,s,site:int,index:int)->void:
	var box:Rect2=s.view_box(g,site)
	if not box.has_area():
		id=-1
		return
	id=site
	slot=index
	age=0.
	origin=box.get_center().clamp(Vector2(44,57),Vector2(916,480))

func in_flight(site:int)->bool:
	return site==id and age<LAND

func tick(g,s,dt:float)->void:
	# A busy frame (especially while writing a Web save) must not skip the lift.
	age+=minf(dt,.16)
	if age>=END or not s.available(g) or not s.opened(g) or g.room!=s.ROOMS[id] or not s.prints.earned(g,id):
		id=-1
	g.renderer.queue_redraw()

func arc(stop:Vector2,time:float)->Vector2:
	var t:=smoothstep(.29,LAND,time)
	var rise:=minf(86.,minf(origin.y,stop.y)-32.)
	return origin.lerp(stop,t)-Vector2(0,4.*rise*t*(1.-t))

func draw(v,g,s)->void:
	if g.room!=s.ROOMS[id] or not s.prints.earned(g,id):return
	var stop:Vector2=s.prints.center(slot)+s.drawn_offset
	if age<LAND:
		var at:=arc(stop,age)
		var size:=lerpf(1.95,1.,smoothstep(.37,LAND,age))*(.76+.24*smoothstep(.0,.12,age))
		for i in range(1,11):
			var dot:=arc(stop,age-.016*i)
			if dot.distance_squared_to(at)>180.*size*size:
				Ink.drop(v,dot,Color(GOLD,1.-.085*i),3.6-.23*i)
		Ink.Light.wash(v,at,Vector2(33,33)*size,0.,Color("#ffbb537e"))
		s.prints.seal(v,at,id,size)
	var t:=age/.48 if age<LAND else (age-LAND)/(END-LAND)
	if t>=1.:return
	var p:=origin if age<LAND else stop
	var radius:=(21.+t*32.) if age<LAND else (12.+t*18.)
	for i in 8:
		var ray:=Vector2.RIGHT.rotated(i*PI/4.+.23*t)
		Ink.drop(v,p+ray*radius,Color(GOLD,1.-t),4.-2.*t)
