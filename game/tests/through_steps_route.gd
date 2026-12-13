extends "res://tests/mothers_hand_route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("walk-market-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.3)
	approach("mother");tap(KEY_U);use("exit");walk_time(.4)
	var trip=g.mother_walk
	check(trip.hand.joined(g),"together by the door")
	await capture("outside")
	tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
	for i in 640:
		g._physics_process(1./60.);g._process(1./60.)
		if g.scene_walk.pin_id=="" or trip.mode!="hand":break
	print("SOUTH ",g.hero," ",trip.foot," ",trip.mode," ",g.scene_walk.pin_id)
	check(trip.hand.joined(g) and g.closest().get("id","")=="south_w","together beyond the ferry step")
	check(not g.notes.has("hand_to_ferry"),"a walk through the ferry does not start the boat")
	g._process(.6)
	print("MARKET ",g.room," ",trip.location," ",trip.mode," ",trip.foot," ",g.hero," ",g.world.get("mother_walk",{}))
	await capture("steps")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("THROUGH_STEPS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
