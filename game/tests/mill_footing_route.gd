extends "res://tests/mill_gangway_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("footing-%d.cfg"%Time.get_ticks_usec())
	reopen_sample();choose_at("father","我来搀爹走跳板")
	var bridge=g.gangway
	await capture("start")
	lead_to(bridge.father+74.)
	await capture("reach")
	tap(KEY_E);advance(1.2)
	check(bridge.father>bridge.BEGIN,"a pair of short steps leaves the post")
	bridge.father=bridge.JOIN.x
	bridge.daughter=bridge.father+73.
	bridge.clock=PI/2./1.48
	for i in 64:
		var edge:float=bridge.floor_y(bridge.JOIN.x)
		var hull:float=bridge.floor_y(bridge.JOIN.x+12.)
		check(absf(edge-bridge.JOIN.y-bridge.wave()*.25)<.01,"the last step rises with the board")
		check(absf(hull-bridge.JOIN.y-bridge.wave()+.348)<.01,"the forward foot follows the boat")
		check(absf(edge-bridge.floor_y(bridge.JOIN.x+.01))<.02,"no vertical jump at the lip")
		bridge.clock+=TAU/64./1.48
	tap(KEY_E);advance(.05)
	check(not bridge.supporting and bridge.father==bridge.JOIN.x,"the higher boat still blocks a step")
	await capture("wait")
	bridge.clock=PI/1.48
	bridge.resting=true
	await capture("rest")
	tap(KEY_E)
	check(not bridge.resting and not bridge.supporting,"one tap only wakes the pair")
	if graphics:
		g.renderer.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dest.path_join("match.png"))
	tap(KEY_E);advance(.12)
	check(bridge.father>bridge.JOIN.x,"a steady hand can cross when the two markers line up")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.45).timeout
	print("MILL_FOOTING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
