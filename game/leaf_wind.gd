extends RefCounted

const WIND:=preload("res://assets/willow_wind.wav")
const HEAR:=Rect2(334,319,147,40)
const LENGTH:=3.
var ink:Node2D
var age:=-1.
var trace:=PackedVector3Array()

func entry(g)->bool:
	return g.screen=="journal" and g.journal_page==0 and not g.reading_hint and g.pair_index<0 and g.current_note()=="kite_willow"

func toggle(g)->void:
	if age>=0.:
		stop(g)
		return
	if not entry(g):return
	# The book, its type and the pressed leaf don't move. Let the small
	# flight keep its own canvas and reuse it when listening again.
	if not is_instance_valid(ink):
		ink=Node2D.new()
		ink.draw.connect(draw.bind(ink,g))
		g.renderer.add_child(ink)
	ink.show()
	ink.queue_redraw()
	trace=g.kite.memory.saved_path(g)
	age=0.
	g.play_foley(WIND)
	g.renderer.queue_redraw()

func stop(g)->void:
	if age<0.:return
	if g.sound.stream==WIND:g.sound.stop()
	ink.hide()
	age=-1.
	trace=PackedVector3Array()
	g.renderer.queue_redraw()

func tick(g,dt:float)->void:
	if not entry(g) or age+dt>=LENGTH:
		stop(g)
		return
	# The notebook is otherwise still. Re-ink just 24 frames per second.
	var frame:=floori(age*24.)
	age+=dt
	if floori(age*24.)!=frame:ink.queue_redraw()

func point(sample:Vector3)->Vector2:
	var dx:=clampf((sample.x-trace[-1].x)*.94,-279.,5.)
	return Vector2(782.+dx,351.-clampf(sample.y,0.,144.)*.36)

func draw(v,g)->void:
	if age<0. or trace.size()<2:return
	var tick:=clampf(age/2.55,0.,1.)*(trace.size()-1)
	var i:=mini(floori(tick),trace.size()-2)
	var now:=trace[i].lerp(trace[i+1],tick-i)
	var at:=point(now)
	var ink:=PackedVector2Array()
	for j in i+1:ink.append(point(trace[j]))
	ink.append(at)
	if ink.size()>2:
		v.draw_polyline(ink,Color("#a24a32b8"),1.6,true)
	for j in range(0,i,3):
		v.draw_circle(ink[j],2.1,Color("#804331"),true,-1,true)
	for side in [-1,1]:
		var tail:=at+Vector2(side*18,0).rotated(now.z)
		v.draw_polyline(PackedVector2Array([tail,tail+Vector2(-7,11),tail+Vector2(-17,16+sin(age*8+side)*3)]),Color("#b74126"),2.3,true)
	g.kite.body(v,at,55.,now.z)
