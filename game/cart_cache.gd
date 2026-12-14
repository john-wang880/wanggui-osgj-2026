extends Sprite2D

# The wheels are the y-sort origin, even while the handle follows a drag.
# Keep the shadow inside the margins, with room for the antialiased ends.
const Table := preload("res://measure_cart_art.gd")
const AREA := Rect2(-108,-84,216,100)
const DENSITY := 2.
var sheet: SubViewport

func _ready() -> void:
	centered = false
	offset = AREA.position * DENSITY
	scale = Vector2.ONE / DENSITY
	texture_filter = TEXTURE_FILTER_LINEAR
	var ink := CanvasItemMaterial.new()
	ink.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = ink

func set_loft(active: bool) -> void:
	visible = active
	if not active:
		if sheet:
			texture = null
			sheet.queue_free()
			sheet = null
		return
	if sheet: return
	sheet = SubViewport.new()
	sheet.disable_3d = true
	sheet.transparent_bg = true
	sheet.size = Vector2i(AREA.size * DENSITY)
	sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(sheet)
	var table := Table.new()
	table.position = -offset
	table.scale = Vector2.ONE * DENSITY
	table.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sheet.add_child(table)
	texture = sheet.get_texture()
