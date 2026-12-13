extends "res://tests/thread_return_route.gd"

func along(id:String)->void:
	var progress:=travelled
	for i in 1000:
		tick_walk()
		if travelled>progress+14. or g.scene_walk.pin_id.is_empty():break
	check(g.scene_view.pin_steps.visible,"route visible "+id)
	var bird=g.scene_view.pin_steps.swallow
	check(bird.is_visible_in_tree() and bird.perch.distance_to(g.drawn_hero)<=bird.LEAD+.1,"bird leads on the path "+id)
	var delta:Vector2=bird.perch-g.drawn_hero
	if absf(delta.x)>3.:check(delta.x*bird.transform.x.x>0. and bird.transform.y.y>0.,"bird faces the next corner without flipping "+id)
	await capture(id)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wings-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");use("swatch_table")
	tap(KEY_E)
	for i in 5:tap(KEY_F)
	tap(KEY_T);tap(KEY_O)
	await along("market")
	if graphics:
		for i in 6:
			var bird=g.scene_view.pin_steps.swallow
			bird.wing=i
			bird.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
	leg("market","north_w")
	tap(KEY_E);tap(KEY_O);await along("street")
	await along("curve")
	tap(KEY_O);tick_walk()
	check(not g.scene_view.pin_steps.swallow.is_visible_in_tree(),"fold away when stopped")
	await capture("stop")
	tap(KEY_O);leg("street","home");tap(KEY_E)
	tap(KEY_G);tap(KEY_T);tap(KEY_O)
	leg("home","exit")
	tap(KEY_E);tap(KEY_O);await along("back")
	leg("street","south_w")
	tap(KEY_E);tap(KEY_O);await along("dyer")
	leg("market","dyer")
	check(not g.scene_view.pin_steps.is_visible_in_tree(),"bird lands")
	pick_place("tea");tap(KEY_O)
	for i in 12:tick_walk()
	check(not g.scene_view.pin_steps.swallow.is_visible_in_tree(),"an unrelated trip has no bird")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("WINGS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
