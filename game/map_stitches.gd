extends Node2D

# A temporary thread on the unfolded chart. Hovering must never retarget
# a saved pin, the walking guide or a route already in progress.
var id:=""
var origin:=Vector2.INF
var room:=""
var layout:=-1
var people:=PackedVector2Array()
var points:=PackedVector2Array()
var waiting:=false
var blocked:=false

func sync(m)->void:
	var choice:String=m.fold.preview(m) if m.cached_expanded else ""
	var g=m.g
	if choice==m.fold.confirmed(m):choice=""
	if choice.is_empty() or not g.local_spots.has(choice) or m.picker.pending or g.punt.aboard(g) or g.hold:
		if not id.is_empty():
			id="";points.clear();waiting=false;blocked=false
			m.queue_redraw()
		visible=false
		return
	var nav=m.walking_route
	if id==choice and room==g.room and layout==nav.layout and people==nav.people \
			and origin==g.hero and not (waiting and nav.built):return
	id=choice;room=g.room;layout=nav.layout
	origin=g.hero;people=nav.people
	var spot:Dictionary=g.local_spots[id]
	var path:PackedVector2Array=m.picker.quick_path(g,nav,spot.p,id)
	if path.is_empty() and nav.built:path=nav.find_path(g,spot)
	waiting=path.is_empty() and not nav.built
	blocked=path.is_empty() and nav.built
	points.clear()
	for p in path:points.append(m.map_point(p))
	visible=true
	queue_redraw()
	m.queue_redraw()

func _draw()->void:
	# Carry the gap across corners, even on a path with short links.
	var phase:=6.
	var dashes:=PackedVector2Array()
	for i in range(1,points.size()):
		var start:=points[i-1]
		var length:=start.distance_to(points[i])
		if length<.001:continue
		var delta:=(points[i]-start)/length
		var t:=0.
		while t<length:
			var span:=minf(length-t, (6. if phase<6. else 10.)-phase)
			if phase<6.:
				dashes.append(start+delta*t)
				dashes.append(start+delta*(t+span))
			phase=fposmod(phase+span,10.)
			t+=span
	if not dashes.is_empty():
		draw_multiline(dashes,Color("#352820ea"),3.35,true)
		draw_multiline(dashes,Color("#ffe09a"),1.65,true)
