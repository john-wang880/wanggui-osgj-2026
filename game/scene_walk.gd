extends RefCounted

var destination:=Vector2.INF
var person:=""
var points:=PackedVector2Array()
var next:=0

func stop()->void:
	destination=Vector2.INF
	person=""
	points.clear()
	next=0

func person_at(g,place:Vector2)->String:
	var found:=""
	var front:=-INF
	var scale_:float=2.0 if g.room in g.Map.OUTDOORS else 2.3
	for spot in g.hotspots:
		if not spot.person:continue
		var height:=33.0 if spot.id=="douzi" else 49.0
		var area:=Rect2(spot.p-Vector2(15,height)*scale_,Vector2(30,height+2)*scale_)
		if area.has_point(place) and spot.p.y>front:
			found=spot.id
			front=spot.p.y
	return found

func click(g,at:Vector2)->void:
	if g.hold or g.minimap.expanded:return
	if Rect2(847,492,95,30).has_point(at):
		stop();g.screen="keyboard";return
	if g.show_minimap and Rect2(g.minimap.position,g.minimap.SIZE).has_point(at):return
	stop()
	var place:Vector2=g.cam+at/g.zoom_factor
	person=person_at(g,place)
	if person=="" and not g.can_stand(place):
		g.alert("那儿落不了脚。",1.2)
		return
	var nav=g.minimap.walking_route
	nav.configure(g)
	destination=place if person=="" else g.local_spots[person].p
	if greet(g):return
	var foot:=destination
	if person!="":
		foot+=destination.direction_to(g.hero)*49
	if g.can_stand(foot):
		points=nav.links.short_path(g,g.hero,foot,nav.people)
	if not points.is_empty():next=1

func greet(g)->bool:
	if person=="" or not g.local_spots.has(person):return false
	var foot:Vector2=g.local_spots[person].p
	var gap:Vector2=foot-g.hero
	if gap.length_squared()>=g.REACH_SQUARED:return false
	var approach:Vector2=foot.move_toward(g.hero,23)
	var nav=g.minimap.walking_route
	if not nav.clear_line(g,g.hero,approach):return false
	if gap.length_squared()>1:
		g.facing=(2 if gap.x>0 else 1) if absf(gap.x)>absf(gap.y) else (0 if gap.y>0 else 3)
	g.chosen_spot=person
	stop()
	g.interact()
	return true

func step(g,travel:float)->Vector2:
	if not destination.is_finite() or greet(g):return Vector2.ZERO
	var nav=g.minimap.walking_route
	if points.is_empty():
		nav.configure(g)
		if not nav.built:
			nav.fill_slice(g)
			if not nav.built:return Vector2.ZERO
		points=nav.find_path(g,{"id":g.Mark.ID if person=="" else person,"p":destination})
		next=1
		if points.is_empty():
			stop();g.alert("从这边走不过去。",1.5)
			return Vector2.ZERO
	while next<points.size() and g.hero.distance_squared_to(points[next])<.04:next+=1
	if next>=points.size():
		g.renderer.queue_redraw()
		stop()
		return Vector2.ZERO
	return (points[next]-g.hero).limit_length(travel)

func draw(view,g)->void:
	if not destination.is_finite():return
	var place:Vector2=(destination-g.cam)*g.zoom_factor
	var ink:=Color("#433f35")
	var cream:=Color("#f9d697")
	var arc:=PackedVector2Array()
	for i in 29:
		var angle:=i*TAU/28
		arc.append(place+Vector2(cos(angle)*12,sin(angle)*4))
	view.draw_polyline(arc,ink,3.4,true)
	view.draw_polyline(arc,cream,1.6,true)
