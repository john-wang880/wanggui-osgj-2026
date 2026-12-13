extends RefCounted

const FULL := "画面　清晰"
const LIGHT := "画面　流畅"
const LOW := "画面　轻量"
const CANVAS := Vector2i(960,540)
const SMALL := Vector2i(704,396)
const TITLE:=Rect2(794,12,146,42)
const BUTTON := Rect2(192,449,172,36)
var lighter := false
var compact := false
var settings := ""

# One preference per player, shared by the story and every sample. Never
# write to a sample seed or invalidate an older save just to change scale.
func start(g) -> void:
	settings = g.main_save_path.get_basename()+".picture.cfg"
	var cfg := ConfigFile.new()
	if cfg.load(settings)==OK:
		lighter = cfg.get_value("video","lighter",false)==true
		compact = lighter and cfg.get_value("video","compact",false)==true
	update_size(g)

func label() -> String:
	return LOW if compact else (LIGHT if lighter else FULL)

func selected(g) -> bool:
	if g.screen not in ["pause","skiff_pause"]:return false
	var options:Array=g.menu_items()
	return g.focus>=0 and g.focus<options.size() and options[g.focus]==label()

func button(g) -> Rect2:
	return Rect2(209,475,182,42) if g.screen=="skiff_pause" else BUTTON

func primary_button(g) -> Rect2:
	var box:=button(g)
	return Rect2(Vector2(32,box.position.y),Vector2(box.position.x-32,box.size.y))

# Before the first walk a single key can visit all three scales.
# The menu highlight, save slot and lamp on the water are independent.
func cycle(g)->void:
	switch(g,lighter)

func choose(g,at:Vector2) -> bool:
	if g.screen=="title" and TITLE.has_point(at):
		cycle(g)
		return true
	if not selected(g):return false
	var small:=button(g).has_point(at)
	if not small and not primary_button(g).has_point(at):return false
	switch(g,small)
	return true

func switch(g, small:=false) -> void:
	# E still switches between native and 960. F is an explicit opt-in
	# to softer text and returns to native if already in compact mode.
	lighter = not compact if small else not lighter
	compact = small and lighter
	update_size(g)
	var cfg := ConfigFile.new()
	cfg.set_value("video","lighter",lighter)
	cfg.set_value("video","compact",compact)
	if cfg.save(settings)!=OK: g.alert("本次已切换画面，下次打开时还需重选。")

func update_size(g) -> void:
	# Scale the common root once. Every canvas, including hit tests using
	# make_input_local, keeps the original 960 x 540 layout.
	g.scale = Vector2(SMALL)/Vector2(CANVAS) if compact else Vector2.ONE
	apply(g.get_window())

func apply(window: Window) -> void:
	window.content_scale_size = SMALL if compact else CANVAS
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if lighter else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
