extends "res://tests/chart_thread_route.gd"

func hover(p:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*p
	e.global_position=e.position
	root.push_input(e,true)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("glimmer-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);tap(KEY_G)
	var chart=g.Chart
	var cursor=g.chart_thread
	click_at(g.Guide.CHART.loft)
	var caption:Vector2=g.Guide.CHART.tea+Vector2(4,20)
	hover(caption)
	check(cursor.hover=="tea" and selected()=="loft","looking at the cup leaves the pin alone")
	await capture("cup")
	hover(chart.DEPART.get_center());check(cursor.hover=="O","light the walking action");await capture("start")
	hover(chart.MARK_BUTTON.get_center())
	check(cursor.hover=="F" and g.map_mark.is_empty(),"do not mark by hovering")
	await capture("pencil")
	click_at(chart.MARK_BUTTON.get_center())
	hover(chart.CLEAR_BUTTON.get_center());await capture("erase")
	check(cursor.hover=="X" and not g.map_mark.is_empty(),"hover does not spend an action")
	hover(Vector2(909,369));check(cursor.hover=="","disabled action has no lamp");await capture("off")
	tap(KEY_X);tap(KEY_W);tap(KEY_G);tap(KEY_G)
	hover(g.Guide.CHART.home);await capture("knot")
	point(g.Guide.CHART.home,1);point(g.Guide.CHART.loft)
	check(cursor.hover=="" and cursor.held,"pulling uses a single highlight")
	await capture("line")
	point(g.Guide.CHART.loft,0)
	check(g.guide_target=="loft" and g.screen=="walk","let the normal thread carry on")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("CHART_GLOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
