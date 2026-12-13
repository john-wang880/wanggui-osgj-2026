extends "res://tests/pin_walk_route.gd"

func leg(hub:String,id:String)->void:
	var start:Vector2=g.hero
	var distance:=travelled
	finish_leg(hub,id)
	var walked:=travelled-distance
	check(walked+.01>=start.distance_to(g.hero),"no jumps on the way to "+id)
	print("LEG ",hub," ",id," ",start," -> ",g.hero," ",walked)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("round-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");use("swatch_table")
	tap(KEY_E)
	for i in 5:tap(KEY_F)
	tap(KEY_ESCAPE);tap(KEY_G);tap(KEY_F);tap(KEY_G)
	var here:Dictionary=g.map_mark.duplicate(true)
	check(here.get("room")=="market","an independent pencil mark")
	tap(KEY_G);tap(KEY_T)
	check(not g.world.has("thread_bank"),"preview only")
	tap(KEY_O);leg("market","north_w")
	check(g.world.get("thread_bank")=="market","remember the correct bank")
	tap(KEY_E);tap(KEY_G);tap(KEY_T);tap(KEY_O);leg("street","home")
	check(g.world.get("thread_bank")=="market" and g.map_mark==here,"a second chart departure on the road does not replace the start")
	tap(KEY_E)
	check(g.room=="home","walk home through real doors")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.38).timeout
	spawn();tap(KEY_ENTER);tap(KEY_G);await capture("home")
	click_book(g.swatch.thread.RIBBON.get_center())
	check(g.Guide.choices(g)[g.chart_index]=="market" and g.map_mark==here,"second bird still knows the market after restart")
	await capture("south")
	tap(KEY_O);leg("home","exit")
	tap(KEY_E);tap(KEY_O);leg("street","south_w")
	tap(KEY_E);tap(KEY_O);leg("market","dyer")
	check(g.map_mark==here,"the pencil mark survived the whole trip")
	check(g.guide_target=="","the return route ends at the rack")
	check(travelled>0,"the guide walked")
	await capture("again")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("THREAD_RETURN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"walked":travelled}))
	quit(0 if failures.is_empty() else 1)
