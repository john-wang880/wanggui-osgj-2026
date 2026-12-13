extends RefCounted

# The loose end only previews a trip. Dropping on a named place hands it
# to the usual single-leg navigator, including its closed-gate checks.
const THREAD := Color("#ffe0a2")
const RED := Color("#b44b32")
const DARK := Color("#152e2c")
var held := false
var stretched := false
var previous := 0
var origin := Vector2.ZERO
var start := Vector2.ZERO
var end := Vector2.ZERO
var target := ""
var hover:=""
const ACTIONS:=["E","O","F","X"]

func over(g,p:Vector2)->String:
	var chart=g.Chart
	if chart.CONFIRM.has_point(p):return "E"
	if chart.DEPART.has_point(p):return "O" if chart.can_depart(g) else ""
	if chart.MARK_BUTTON.has_point(p):return "F"
	if chart.CLEAR_BUTTON.has_point(p):return "X" if g.Guide.choices(g)[g.chart_index]!="" else ""
	if chart.CLOSE.has_point(p):return "close"
	if chart.JOURNAL.has_point(p):return "journal"
	if not Rect2(12,62,636,388).has_point(p):return ""
	return chart.hit(g,p)

# While pulling, retain both the route on paper and the names above
# the moving thread. Neither needs to repaint between two landmarks.
var silk:Node2D
var names:Node2D

func mount(g)->void:
	if silk:return
	silk=Node2D.new()
	names=preload("res://notebook_view.gd").new()
	silk.hide()
	g.renderer.add_child(silk)
	silk.add_child(names)
	silk.draw.connect(draw.bind(silk,g))
	names.draw.connect(paint_names.bind(g))

func paint_names(g)->void:
	if not held:return
	var options:Array=g.Guide.choices(g)
	var id:String=options[clampi(g.chart_index,0,options.size()-1)]
	g.renderer.ChartArt.landmarks(names,g,options,id)

func enabled(g) -> bool:
	return g.came_from == "walk" and not g.punt.aboard(g) and g.Guide.choices(g).has(here(g))

func here(g) -> String:
	return g.Mark.chart_node(g.room,g.hero)

func begin(g, at: Vector2) -> bool:
	if not enabled(g): return false
	var hub := here(g)
	if not g.Guide.CHART.has(hub): return false
	origin = g.Guide.CHART[hub]
	if at.distance_to(origin) > 19 or g.Chart.hit(g,at) == g.Mark.ID: return false
	start = at
	end = at
	previous = g.chart_index
	mount(g)
	held = true
	silk.show()
	silk.queue_redraw()
	names.queue_redraw()
	stretched = false
	target = ""
	return true

func cancel(g) -> void:
	if not held: return
	g.chart_index = previous
	drop()
	g.renderer.queue_redraw()

func drop() -> void:
	if silk:silk.hide()
	held = false
	stretched = false
	target = ""

func preview(g, at: Vector2) -> void:
	end = at.clamp(Vector2(23,60), Vector2(636,448))
	if not stretched and at.distance_to(start) < 9: return
	stretched = true
	target = g.Chart.hit(g,at)
	if target == here(g): target = ""
	if target.is_empty():
		g.chart_index = g.Guide.choices(g).find(here(g))
		return
	g.chart_index = g.Guide.choices(g).find(target)

func finish(g, at: Vector2) -> void:
	preview(g,at)
	if not stretched:
		drop()
		g.Chart.click(g,at)
	elif not target.is_empty() and g.Chart.can_depart(g):
		drop()
		g.Chart.depart(g)
	else:
		cancel(g)

func handle(g, e: InputEvent) -> bool:
	if not held:
		if e is InputEventMouseMotion:
			var item:=over(g,g.renderer.make_input_local(e).position)
			if item!=hover:
				hover=item
				g.renderer.queue_redraw()
			return true
		if not hover.is_empty() and (e is InputEventKey or e is InputEventMouseButton) and e.pressed:
			hover=""
			g.renderer.queue_redraw()
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			return begin(g,g.renderer.make_input_local(e).position)
		return false
	if e is InputEventMouseMotion:
		var last:=target
		var choice:int=g.chart_index
		preview(g,g.renderer.make_input_local(e).position)
		if last!=target or choice!=g.chart_index:
			g.renderer.queue_redraw()
			names.queue_redraw()
		if last!=target or target.is_empty():silk.queue_redraw()
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			finish(g,g.renderer.make_input_local(e).position)
		elif e.pressed: cancel(g)
	elif e is InputEventKey and e.pressed and not e.echo:
		cancel(g)
		return e.keycode == KEY_ESCAPE or e.physical_keycode == KEY_ESCAPE
	else: return false
	return true

func tip(g) -> String:
	if not held:
		if enabled(g): return "从红点拖到地名出发　　 方向键选地点　 O 出发　 W / S 翻看"
		return "方向键或点图选地点　　 W / S 逐处翻看"
	if target.is_empty(): return "把线头拖到地名上　　 松在空处放回　 Esc 收线"
	if not g.Chart.can_depart(g): return "这一段已经走到了。先合上图，看看脚下。"
	return "松手去" + g.Chart.name_of(g,target) + "　　 青线是第一段路　 Esc 收线"

func draw(v,g) -> void:
	if not held: return
	var point := end
	var caught := not target.is_empty()
	if caught: point = g.Guide.CHART[g.Chart.physical_node(g,target)] + Vector2(20,-19)
	var segment := point-origin
	if segment.length() < 8: return
	var slack := minf(37, segment.length()*.18) if not caught else 18.
	var path := PackedVector2Array()
	for i in 25:
		var t := i/24.
		path.append(origin.lerp(point,t)+Vector2(0,sin(PI*t)*slack))
	v.draw_polyline(path,DARK,3.6,true)
	v.draw_polyline(path,THREAD,1.7,true)
	v.draw_circle(point,9,DARK,true,-1,true)
	v.draw_circle(point,7,THREAD,true,-1,true)
	v.draw_circle(point,5,RED,true,-1,true)
	if caught:
		v.draw_line(point+Vector2(0,-6),point+Vector2(0,-22),THREAD,2,true)
		v.draw_colored_polygon(PackedVector2Array([point-Vector2(0,22),point+Vector2(16,-17),point-Vector2(0,12)]),THREAD)
