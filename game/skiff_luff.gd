extends RefCounted

# Only offer a way out after the boat has really stalled. A normal turn
# through the wind should not light up the water or capture a click.
const INK:=preload("res://glance_ink.gd")
const WAIT:=.68
const GOLD:=Color("#ffe3a1")
const DARK:=Color("#123934ca")
var slow:=0.
var courses:=PackedVector2Array()

func clear()->void:
	slow=0.
	courses.clear()

func visible(g,b)->bool:
	return not courses.is_empty() and stalled(g,b)

func stalled(g,b)->bool:
	return b.sail.raised and not b.anchored and not b.deck.close and not b.atlas.showing \
		and b.aim.is_finite() and not b.sail.dragging and not b.course.tracing and not b.course.pinned \
		and not b.tack.available(g,b) and b.velocity.length_squared()<26.*26. and b.sail.from_bow(b)<37.

func update(g,b,dt:float)->void:
	if not stalled(g,b):
		clear()
		return
	slow=minf(slow+dt,WAIT)
	if slow<WAIT:return
	# Look for room across the wind. Recheck a whole leg as the current
	# drifts the boat. Even a tip on open water can hide a bank between.
	courses.clear()
	var ahead:Vector2=-b.sail.wind(b.pos)
	for side in [-1.,1.]:
		var dir:=ahead.rotated(side*deg_to_rad(63.))
		var target:Vector2=b.pos
		for step in range(1,10):
			var p:Vector2=b.pos+dir*(12.*step)
			if p.y<86. or p.y>414. or not b.valid_water(p,b.inside_reach):break
			target=p
		if b.pos.distance_squared_to(target)<72.*72.:continue
		if courses.size()==1 and b.pos.distance_squared_to(courses[0])<b.pos.distance_squared_to(target)-1.:
			courses.insert(0,target)
		else:courses.append(target)

func take(g,b,p:=Vector2.INF)->bool:
	if not visible(g,b):return false
	for target in courses:
		if p.is_finite() and p.distance_squared_to(target)>24.*24.:continue
		b.head_for(target)
		clear()
		return true
	return false

func draw(v,g,b)->void:
	if not visible(g,b):return
	var swell:=sin(g.age*4.)
	for target in courses:
		var dir:Vector2=b.pos.direction_to(target)
		var cross:=dir.orthogonal()
		var tip:Vector2=target+dir*(3.*swell)
		var path:=PackedVector2Array([tip-dir*14.+cross*8.,tip,tip-dir*14.-cross*8.])
		for n in 4:
			var spark:Vector2=b.pos.lerp(target,.43+n*.104+.026*swell)
			INK.drop(v,spark,DARK,3.4)
			INK.drop(v,spark,GOLD,2.3)
		v.draw_polyline(path,DARK,5.,true)
		v.draw_polyline(path,GOLD,2.,true)
		v.draw_arc(target,17.,dir.angle()+.79,dir.angle()+TAU-.79,30,Color(GOLD,.66),1.1,true)
