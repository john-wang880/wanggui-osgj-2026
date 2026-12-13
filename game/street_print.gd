extends Node2D

# Sustained slow frames on the street warrant an extra render target. The
# world, actors and water stay live. Only dry scenery goes on this sheet.
const ORIGIN := Vector2(0,216)
const DENSITY := 4.0/3.0
const COMPACT_RATIO := .75
var ratio := 1.
const SHEET := Vector2i(2048,960)
# Sheet pixels, with transparent gutters for filtering. Cover ordinary
# traffic, the returned boat, and the five flags used for the race.
# Keep rectangles disjoint so premultiplied shadows never stack twice.
const PATCHES := [
	Rect2(0,234,248,284),      # net, basket and signs
	Rect2(224,154,126,80),     # high flag
	Rect2(248,234,102,90),     # foot of high flag
	Rect2(438,236,402,326),    # ferry board, western moorings and prints
	Rect2(426,562,414,266),    # west landing, rail and step
	Rect2(840,556,300,170),    # returned bow and back of the reed pen
	Rect2(960,726,180,60),     # foreground posts and red latch
	Rect2(1140,164,340,488),   # flag and stones below the tea shop
	Rect2(1232,716,228,170),   # south bank
	Rect2(1708,160,148,176),   # east flag
	Rect2(1920,44,122,216)     # alley gate
]
var texture: Texture2D
const SAMPLE := 10
const RETURN_SAMPLE := 4
var needed_before := false
var page: SubViewport
var slow_frames := 0
# An unusually slow device can spend over a second waiting for ten
# samples, or never produce a frame inside the ordinary sample window.
const HEAVY_FRAME := .1
const HEAVY_SAMPLE := 4
var consecutive := 0

func _ready() -> void:
	visible = false
	position = ORIGIN
	scale = Vector2.ONE / DENSITY
	texture_filter = TEXTURE_FILTER_LINEAR
	var ink := CanvasItemMaterial.new()
	ink.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = ink

func observe(fixtures: Node2D, dt: float, compact:=false) -> void:
	if page:
		if compact != (ratio < 1.0): resize_sheet(compact)
		return
	if dt <= 0.0: return
	consecutive = consecutive + 1 if dt >= HEAVY_FRAME else 0
	if consecutive >= HEAVY_SAMPLE:
		needed_before = true
		capture(fixtures, compact)
		return
	if dt >= .24: return
	# Ignore single stutters from loading a new room or opening a menu.
	if dt < 1.0/28.0:
		slow_frames = maxi(0, slow_frames-2)
		return
	slow_frames += 1
	# Recheck on each return so a faster session never pays for the texture.
	if slow_frames >= (RETURN_SAMPLE if needed_before else SAMPLE):
		needed_before = true
		capture(fixtures, compact)

# Keep the patch geometry and hit targets in full sheet coordinates.
# The compact texture covers exactly the same section of the world.
func resize_sheet(compact: bool) -> void:
	ratio = COMPACT_RATIO if compact else 1.
	page.size = Vector2i(Vector2(SHEET) * ratio)
	var density := DENSITY * ratio
	page.canvas_transform = Transform2D(Vector2.RIGHT*density, Vector2.DOWN*density, -ORIGIN*density)
	refresh()
	queue_redraw()

func capture(fixtures: Node2D, compact:=false) -> void:
	if page: return
	page = SubViewport.new()
	page.disable_3d = true
	page.transparent_bg = true
	add_child(page)
	resize_sheet(compact)
	fixtures.reparent(page, false)
	texture = page.get_texture()
	queue_redraw()
	show()

func _draw() -> void:
	if texture:
		for area in PATCHES:
			var source := Rect2(area.position * ratio, area.size * ratio)
			draw_texture_rect_region(texture, area, source, Color.WHITE, false, false)

func refresh() -> void:
	if page: page.render_target_update_mode = SubViewport.UPDATE_ONCE

func release(fixtures: Node2D) -> void:
	slow_frames = 0
	consecutive = 0
	if not page: return
	hide()
	texture = null
	queue_redraw()
	fixtures.reparent(get_parent(), false)
	get_parent().move_child(fixtures, get_index())
	page.queue_free()
	page = null
