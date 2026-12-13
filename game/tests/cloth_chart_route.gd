extends "res://tests/chart_thread_route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cloth-map-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w")
	var thread=g.swatch.thread
	var ribbon:Vector2=thread.RIBBON.get_center()
	tap(KEY_G);tap(KEY_T);click_at(ribbon)
	check(selected()=="market" and g.guide_target.is_empty(),"no invisible shortcut before sewing")
	await capture("old")
	tap(KEY_G);use("swatch_table");tap(KEY_E)
	for i in 5:tap(KEY_F)
	tap(KEY_ESCAPE);tap(KEY_G);click_at(g.Guide.CHART.tea);tap(KEY_E)
	check(g.guide_target=="tea","a trip already selected")
	tap(KEY_G);await capture("tea")
	click_at(ribbon)
	check(g.screen=="journal" and selected()=="home" and g.guide_target=="tea","a preview leaves the other pin alone")
	await capture("back")
	tap(KEY_G);tap(KEY_G)
	check(selected()=="tea","closing the map does not spend a route")
	tap(KEY_T)
	check(selected()=="home" and g.Chart.can_depart(g),"take the road back on foot")
	click_at(g.Chart.DEPART.get_center())
	check(g.screen=="walk" and g.guide_target=="home" and g.scene_walk.pin_id=="north_w","first travel leg is to the west bank")
	await capture("first")
	tap(KEY_O);tap(KEY_G)
	click_at(g.Guide.CHART.tea);tap(KEY_HOME)
	check(selected()=="home","home key")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("CLOTH_CHART ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
