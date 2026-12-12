extends "res://tests/stone_skip_route.gd"

func pose(name_:String)->void:
	if not graphics or not failures.is_empty():return
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name_+".png"))==OK,"photo "+name_)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sight-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("桥下打水漂")
	var s=g.skipping
	check(g.screen=="stone_skip","gallery opens at the arch")
	if not failures.is_empty():quit(1);return
	g._process(.016)
	g.set_process(false)
	await pose("ready")
	var target:=Vector2(590,206)
	mouse(s.SHELF[0],true)
	pointer_move(Vector2(780,267))
	check(s.show_aim and not s.under_arch(s.bearing_at(s.aim)),"bridge foot")
	await pose("wall")
	pointer_move(target)
	check(s.show_aim and s.under_arch(s.bearing_at(s.aim)) and not s.plunges(),"bridge interior")
	check(not g.notes.has("skipping_arch") and not g.world.has("skip_best") and s.ripples.is_empty(),"pointing earns nothing")
	await pose("aim")
	mouse(target,false)
	for i in 20:g._process(.016)
	await pose("bounce")
	settle()
	check(s.passed and s.skips>=4,"a real throw")
	await pose("arch")
	var best:int=g.world.skip_best
	for fps in [24,60,144]:
		for y in [101,164,201,330,428]:
			for stone in 3:
				s.ripples.clear()
				mouse(s.SHELF[stone],true)
				var spot:=Vector2(378,y)
				pointer_move(spot)
				var splash:Vector2=s.first_splash()
				var sink:bool=s.plunges()
				mouse(spot,false)
				for tick in fps:
					g._process(1./fps)
					if not s.ripples.is_empty():break
				check(not s.ripples.is_empty() and splash.distance_to(s.ripples[0].p)<.01,"first touch %s %s %s"%[fps,y,stone])
				check(sink==(s.skips==0),"sink or skip")
				settle()
	tap(KEY_2)
	tap(KEY_UP)
	check(s.show_aim and s.selected==1 and not s.flying,"keyboard sight")
	await pose("short")
	tap(KEY_G)
	check(s.boat.active and not s.show_aim,"switch to boat")
	await pose("boat")
	tap(KEY_ESCAPE)
	check(g.screen=="stone_skip" and not s.show_aim and not s.boat.active and int(g.world.skip_best)>=best,"keep best")
	tap(KEY_ESCAPE)
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.3).timeout
	print("SKIP_SIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
