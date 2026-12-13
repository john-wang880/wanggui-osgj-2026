extends Node2D

# Space the impressions from the far end. As the walker moves, the marks
# stay on the same stones even when the first stretch of the route shrinks.
const STRIDE := 31.0
const REACH := 225.0
var swallow:=preload("res://way_swallow.gd").new()
var revision := -1
var trail := PackedVector2Array()

# Reuse the path the walker actually chose, including corners around
# people and objects. A click must not replace a pinned destination.
func show_crossing(g) -> bool:
	var walk = g.scene_walk
	if (walk.folded_visit.is_empty() and not walk.Waypost.visible(g,walk.spot_id)) or not g.glance.available(g): return false
	visible = walk.next < walk.points.size()
	if not visible: return true
	var to_go: PackedVector2Array = walk.points.slice(walk.next)
	to_go.insert(0,g.hero)
	if revision != -1 or trail != to_go:
		revision = -1
		trail = to_go
		queue_redraw()
	return true

func _ready()->void:
	swallow.visible=false
	add_child(swallow)

func sync(g) -> void:
	if show_crossing(g):
		swallow.visible=false
		return
	var nav = g.minimap.walking_route
	visible = not g.guide_target.is_empty() and (g.show_minimap or g.minimap.fold.on_trip(g)) and g.glance.available(g) \
			and nav.area == g.room and nav.points.size() > 1 and not g.scene_walk.at_pin(g, nav.target)
	if not visible:return
	swallow.sync(g)
	if nav.revision == revision:return
	revision = nav.revision
	trail = nav.points
	queue_redraw()

# One small sole stamp, sampled in local coordinates. Alpha fades out at
# either end of the trail without cutting a new stamp at each opacity.
static var sole:Texture2D
const EXTENT:=Vector2(9.,5.)
const UV:=[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]

static func make_sole()->Texture2D:
	var image:=Image.create(54,30,false,Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var p:=Vector2(x+.5,y+.5)/3.-EXTENT
			var heel:=p.distance_to(Vector2(-4.5,0))
			var toe:=p.distance_to(Vector2(3.5,0))
			var edge:=minf(minf(heel-2.95,toe-3.65),p.distance_to(Vector2(clampf(p.x,-4.5,3.5),0))-2.5)
			var print_edge:=minf(minf(heel-1.55,toe-2.15),p.distance_to(Vector2(clampf(p.x,0,3.5),0))-1.65)
			var base:=Color("#173d3c",.85*(1.-smoothstep(-.6,.6,edge)))
			image.set_pixel(x,y,base.blend(Color("#ffe7a5",1.-smoothstep(-.5,.5,print_edge))))
	return ImageTexture.create_from_image(image)

func _draw() -> void:
	var points:=PackedVector2Array()
	var uvs:=PackedVector2Array()
	var colors:=PackedColorArray()
	var indices:=PackedInt32Array()
	var remaining := 0.0
	for i in range(1, trail.size()):
		remaining += trail[i-1].distance_to(trail[i])
	var step := floori((remaining - 15) / STRIDE)
	var along := remaining - step * STRIDE
	var start := 0.0
	for i in range(1, trail.size()):
		var length := trail[i-1].distance_to(trail[i])
		var forward := trail[i-1].direction_to(trail[i])
		while along < start + length and along < REACH:
			var side := 1.0 if step % 2 else -1.0
			var p := trail[i-1] + forward * (along - start) + forward.orthogonal() * side * 4
			var opacity := smoothstep(14, 39, along) * (1.0 - smoothstep(112, REACH, along))
			if opacity>.001:
				var axis:=forward.rotated(-side*.115)
				var base:=points.size()
				for uv in UV:
					var offset:Vector2=(uv*2.-Vector2.ONE)*EXTENT
					points.append(p+axis*offset.x+axis.orthogonal()*offset.y)
					uvs.append(uv)
					colors.append(Color(1,1,1,opacity))
				indices.append_array(PackedInt32Array([base,base+1,base+2,base,base+2,base+3]))
			along += STRIDE
			step -= 1
		start += length
		if start >= REACH: break
	if points.is_empty():return
	if not sole:sole=make_sole()
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,points,colors,uvs,PackedInt32Array(),PackedFloat32Array(),sole.get_rid())
