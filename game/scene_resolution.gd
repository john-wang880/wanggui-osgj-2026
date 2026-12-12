extends RefCounted

const FULL := "画面　清晰"
const LIGHT := "画面　流畅"
var lighter := false
var settings := ""

# One preference per player, shared by the story and every sample. Never
# write to a sample seed or invalidate an older save just to change scale.
func start(g) -> void:
	settings = g.main_save_path.get_basename()+".picture.cfg"
	var cfg := ConfigFile.new()
	lighter = cfg.load(settings)==OK and cfg.get_value("video","lighter",false)==true
	apply(g.get_window())

func switch(g) -> void:
	lighter=not lighter
	apply(g.get_window())
	var cfg := ConfigFile.new()
	cfg.set_value("video","lighter",lighter)
	if cfg.save(settings)!=OK: g.alert("本次已切换画面，下次打开时还需重选。")

func apply(window: Window) -> void:
	# Keep Godot's 960 x 540 logical canvas and coordinate conversion.
	# In light mode the final image is stretched only after drawing.
	window.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT if lighter else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
