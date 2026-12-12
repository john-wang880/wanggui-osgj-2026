extends SubViewport

# One opaque sheet only while mending. The hemp net moves when the player
# strains a lower knot. The red thread, shuttle and captions stay live.
const FIELD := Rect2(0,0,960,540)
const MAXIMUM := Vector2i(3840,2160)
var drawing:=Node2D.new()
var shape:=-1

func attach(g,m) -> void:
	disable_3d=true
	# Match the real window pixels once, even on high-density displays.
	oversampling=false
	render_target_update_mode=UPDATE_DISABLED
	drawing.draw.connect(func():
		drawing.draw_texture_rect(m.BOARD,FIELD,false)
		m.mesh(drawing))
	add_child(drawing)
	g.add_child(self)
	refresh(g,m)

func refresh(g,m) -> void:
	var window:Window=g.get_window()
	var scale_factor:=Vector2.ONE
	if window.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
		scale_factor=window.get_final_transform().get_scale()
	var output:=Vector2i((window.get_visible_rect().size*scale_factor).round())
	if output.x<=0 or output.y<=0:return
	output=output.min(MAXIMUM)
	var stretched:int=(m.stitches[1]*10+m.tension) if m.stitches.size()==3 and m.tension>4 else 0
	if shape==stretched and size==output:return
	shape=stretched
	size=output
	canvas_transform=Transform2D(0.,Vector2(size)/FIELD.size,0.,Vector2.ZERO)
	drawing.queue_redraw()
	render_target_update_mode=UPDATE_ONCE
	g.renderer.queue_redraw()
