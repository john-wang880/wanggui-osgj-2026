extends RefCounted

# Polygon and rectangle edges are shared by all link tests until a room's
# collision changes. Partition a segment at boundary crossings; one midpoint
# then decides the entire interval, including gaps shorter than a footstep.
var edges:=PackedVector2Array()

func configure(g)->void:
	edges.clear()
	for shape in g.Map.floor_boundaries(g.room,g.world):
		var polygon:PackedVector2Array
		if shape is Rect2:
			var r:Rect2=shape
			polygon=PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
		else:
			polygon=shape
		for i in polygon.size():
			edges.append(polygon[i-1])
			edges.append(polygon[i])

func clear(g,a:Vector2,b:Vector2,people:PackedVector2Array)->bool:
	if edges.is_empty() or not g.Map.on_floor(g.room,a,g.world) or not g.Map.on_floor(g.room,b,g.world):return false
	var delta:=b-a
	var length_sq:=delta.length_squared()
	for person in people:
		var t:=clampf((person-a).dot(delta)/length_sq,0.0,1.0) if length_sq>0.0 else 0.0
		if (a+delta*t).distance_squared_to(person)<21.0*21.0:return false
	if length_sq==0.0:return true
	var left:=minf(a.x,b.x)
	var right:=maxf(a.x,b.x)
	var top:=minf(a.y,b.y)
	var bottom:=maxf(a.y,b.y)
	var cuts:=PackedFloat64Array([0.0,1.0])
	for i in range(0,edges.size(),2):
		var c:=edges[i]
		var d:=edges[i+1]
		if maxf(c.x,d.x)<left or minf(c.x,d.x)>right or maxf(c.y,d.y)<top or minf(c.y,d.y)>bottom:continue
		var edge:=d-c
		var relative:=c-a
		var denominator:=delta.cross(edge)
		if denominator==0.0:
			if relative.cross(delta)==0.0:
				cuts.append(clampf(relative.dot(delta)/length_sq,0.0,1.0))
				cuts.append(clampf((d-a).dot(delta)/length_sq,0.0,1.0))
			continue
		var t:=relative.cross(edge)/denominator
		var u:=relative.cross(delta)/denominator
		if t>0.0 and t<1.0 and u>=0.0 and u<=1.0:cuts.append(t)
	cuts.sort()
	var previous:=0.0
	for cut in cuts:
		if cut<=previous:continue
		if not g.Map.on_floor(g.room,a.lerp(b,(previous+cut)*0.5),g.world):return false
		if cut<1.0 and not g.Map.on_floor(g.room,a.lerp(b,cut),g.world):return false
		previous=cut
	return true

func one_bend(g,a:Vector2,bend:Vector2,b:Vector2,people:PackedVector2Array)->PackedVector2Array:
	if bend!=a and bend!=b and clear(g,a,bend,people) and clear(g,bend,b,people):
		return PackedVector2Array([a,bend,b])
	return PackedVector2Array()

func short_path(g,a:Vector2,b:Vector2,people:PackedVector2Array)->PackedVector2Array:
	if clear(g,a,b,people):return PackedVector2Array([a,b])
	# Try to reach the destination's walking lane early, or leave the
	# starting lane late. These handle diagonals clipped by bridge abutments.
	var delta:=b-a
	if delta.x!=0.0 and delta.y!=0.0:
		var near:=a+delta*0.28
		var far:=b-delta*0.28
		for elbow in [Vector2(near.x,b.y),Vector2(b.x,near.y),Vector2(a.x,far.y),Vector2(far.x,a.y),
				Vector2(far.x,b.y),Vector2(b.x,far.y),Vector2(a.x,near.y),Vector2(near.x,a.y),
				Vector2(a.x,b.y),Vector2(b.x,a.y)]:
			var line:=one_bend(g,a,elbow,b,people)
			if not line.is_empty():return line
	# A short parallel lane can pass a person, a corner or two adjacent
	# obstacles when neither endpoint's own lane is clear.
	var along:=delta.normalized()
	var span:=minf(32.0,delta.length()*0.25)
	for width in [30.0,-30.0,58.0,-58.0]:
		var offset:=along.orthogonal()*float(width)
		var first:=a+along*span+offset
		var last:=b-along*span+offset
		if clear(g,a,first,people) and clear(g,first,last,people) and clear(g,last,b,people):
			return PackedVector2Array([a,first,last,b])
	return PackedVector2Array()
