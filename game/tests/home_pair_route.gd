extends "res://tests/wings_route.gd"

func walk_with_ma()->void:
	for i in 20:
		g._physics_process(.025);g._process(.025)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("pair-home-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	approach("mother");tap(KEY_U);use("exit");walk_with_ma()
	tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
	for i in 600:
		g._physics_process(1./60.);g._process(1./60.)
		if g.scene_walk.pin_id=="":break
	tap(KEY_E);walk_with_ma();use("swatch_table")
	tap(KEY_E);tap(KEY_U)
	for i in 3:tap(KEY_F)
	tap(KEY_T);tap(KEY_O)
	await along("market")
	leg("market","north_w")
	tap(KEY_E);tap(KEY_O);await along("street")
	leg("street","home")
	await capture("threshold")
	for target in ["mother","home"]:
		for i in g.hotspots.size():
			if g.closest().get("id","")==target:break
			tap(KEY_F)
		check(g.closest().get("id","")==target,"cycling still reaches "+target)
	tap(KEY_E);walk_with_ma()
	print("HOME ",g.room," ",g.mother_walk.mode," ",g.mother_walk.foot," ",g.hero," ",g.guide_target)
	await capture("back")
	check(g.room=="home" and g.mother_walk.hand.joined(g),"walk all the way back through the door with Ma")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("HOME_PAIR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
