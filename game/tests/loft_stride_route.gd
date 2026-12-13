extends "res://tests/pin_walk_route.gd"

var paints:=0

func capture(id:String)->void:
	# Align stills to the same physics tick even on a slow software renderer.
	g.previous_hero=g.hero
	g.cam=g.camera_target(g.hero)
	await super.capture(id)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stride-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");use("up_front")
	g.set_process(false)
	g.renderer.draw.connect(func():paints+=1)
	tap(KEY_G);click_book(g.Guide.CHART.loft);tap(KEY_O)
	for i in 480:
		tick_walk()
		if travelled>95.:break
	check(g.scene_walk.pin_id=="loft_window" and g.scene_view.pin_steps.visible,"a visible walk across the loft")
	await capture("start")
	var counts:=[]
	for run_id in ["aisle","turn"]:
		paints=0
		for i in 18:
			tick_walk()
			if graphics:
				await process_frame
				await RenderingServer.frame_post_draw
		counts.append(paints)
		if graphics:
			var actual:=root.get_texture().get_image().get_data()
			g.renderer.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			check(actual==root.get_texture().get_image().get_data(),"same picture as a forced redraw at "+run_id)
		await capture(run_id)
		if run_id=="aisle":
			for i in 84:tick_walk()
			await capture("middle")
	print("Loft draws ",counts)
	if graphics:check(counts==[0,0],"only footsteps and map move on a steady leg")
	tap(KEY_O);tick_walk()
	check(g.scene_walk.pin_id=="" and g.scene_walk.can_follow(g),"stop")
	await capture("stop")
	tap(KEY_O)
	finish_leg("loft","loft_window")
	await capture("there")
	tap(KEY_E);check(g.screen=="loft_window","at the real window")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("LOFT_STRIDE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
