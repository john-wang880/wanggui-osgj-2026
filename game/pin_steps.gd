extends Node2D

# Space the impressions from the far end. As the walker moves, the marks
# stay on the same stones even when the first stretch of the route shrinks.
const STRIDE := 31.0
const REACH := 225.0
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

func sync(g) -> void:
	if show_crossing(g): return
	var nav = g.minimap.walking_route
	visible = not g.guide_target.is_empty() and (g.show_minimap or g.minimap.fold.on_trip(g)) and g.glance.available(g) \
			and nav.area == g.room and nav.points.size() > 1 and not g.scene_walk.at_pin(g, nav.target)
	if not visible or nav.revision == revision: return
	revision = nav.revision
	trail = nav.points
	queue_redraw()

func _draw() -> void:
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
			impression(p, forward.rotated(-side * .115), opacity)
			along += STRIDE
			step -= 1
		start += length
		if start >= REACH: break

func impression(p: Vector2, forward: Vector2, opacity: float) -> void:
	var shadow := Color("#173d3c")
	shadow.a = opacity * .80
	var glint := Color("#ffe7a5")
	glint.a = opacity
	var heel := p - forward * 4.5
	var toe := p + forward * 3.5
	draw_line(heel, toe, shadow, 5, true)
	draw_circle(toe, 3.65, shadow, true, -1, true)
	draw_circle(heel, 2.95, shadow, true, -1, true)
	draw_line(p, toe, glint, 3.3, true)
	draw_circle(toe, 2.15, glint, true, -1, true)
	draw_circle(heel, 1.55, glint, true, -1, true)
