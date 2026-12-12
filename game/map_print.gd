extends Sprite2D

# A second, much smaller sheet for the fixed part of the street map.
# The moving pointer, pin and walking trail remain on the parent canvas.
const BORDER := Vector2(10,10)
var page: SubViewport
var paper: Node2D

func _ready() -> void:
	hide()
	centered = false
	texture_filter = TEXTURE_FILTER_NEAREST
	var ink := CanvasItemMaterial.new()
	ink.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = ink

func sync(map, active: bool, changed: bool) -> void:
	if not active:
		if page:
			hide()
			texture = null
			page.queue_free()
			page = null
			paper = null
			map.queue_redraw()
		return
	# Match physical pixels including the fractional origin at 4:3 scaling.
	var basis: Transform2D = map.get_global_transform_with_canvas()
	if map.get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
		basis = map.get_viewport_transform() * map.global_transform
	var origin := (basis * -BORDER).floor()
	var extent := Vector2i((basis * (map.SIZE+BORDER)).ceil()-origin)
	basis.origin -= origin
	if not page:
		page = SubViewport.new()
		page.disable_3d = true
		page.transparent_bg = true
		add_child(page)
		paper = Node2D.new()
		paper.texture_filter = map.texture_filter
		paper.draw.connect(map.paint.bind(paper))
		page.add_child(paper)
		texture = page.get_texture()
		show()
		map.queue_redraw()
		changed = true
	if changed or page.size != extent or page.canvas_transform != basis:
		page.size = extent
		page.oversampling_override = map.get_viewport().get_oversampling()
		page.canvas_transform = basis
		transform = basis.affine_inverse()
		page.render_target_update_mode = SubViewport.UPDATE_ONCE
		paper.queue_redraw()
