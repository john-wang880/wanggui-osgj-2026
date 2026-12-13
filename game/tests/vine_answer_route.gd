extends "res://tests/mothers_hand_route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for i in 2:
		chapter_file=dest.path_join("vine-%d.cfg"%Time.get_ticks_usec())
		spawn();tap(KEY_ENTER);walk_time(.25)
		approach("mother");tap(KEY_U);use("exit");walk_time(.35);tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
		for step in 640:
			g._physics_process(1./60.);g._process(1./60.)
			if g.scene_walk.pin_id=="":break
		tap(KEY_E);walk_time(.5)
		check(g.guide_target=="market" and not g.greeting.reply.at_dyer(g),"the route has priority")
		tap(KEY_O)
		for step in 350:
			g._physics_process(1./60.);g._process(1./60.)
			if g.scene_walk.pin_id=="":break
		walk_time(.62)
		var talk=g.greeting
		var reply=talk.reply
		print("CUE ",g.room," ",g.Guide.cue(g)," ",talk.words," ",g.hero," ",g.chosen_spot)
		check(g.Guide.cue(g).contains("样桌") and talk.words==reply.VINE_LINE,"talk about the dyer's table here")
		if not failures.is_empty():break
		if i==0:
			await capture("question")
			click_book(reply.say_box(g.renderer,g).get_center())
			check(reply.opened and reply.actions(g)==["sew","hang"],"ask about either side")
			await capture("reply")
			tap(KEY_ESCAPE);walk_time(6.3)
			check(not reply.opened and talk.speaker.is_empty(),"look around before answering")
			tap(KEY_Y);tap(KEY_1)
			check(g.scene_walk.spot_id=="swatch_table","approach without teleporting")
			key(KEY_D,true);g._physics_process(.04);key(KEY_D,false)
			check(g.screen=="walk" and not g.scene_walk.destination.is_finite(),"change direction")
			tap(KEY_Y);tap(KEY_1)
		else:
			tap(KEY_Y);click_book(reply.row(g,1).get_center())
		arrive();walk_time(.38)
		print("AT ",g.room," ",g.screen," ",g.source," ",g.hero," ",g.mother_walk.mode)
		check(g.mother_walk.hand.joined(g),"arrive hand in hand")
		if i==0:
			check(g.screen=="swatch","at the samples")
			if g.screen=="swatch":
				tap(KEY_E);tap(KEY_U);tap(KEY_F);tap(KEY_F);tap(KEY_F)
				check(g.notes.has("paired_thread") and not reply.at_dyer(g),"finish sewing")
				await capture("knot")
				tap(KEY_ESCAPE);walk_time(.44);tap(KEY_Y)
				check(not reply.opened and g.Guide.cue(g).contains("红线"),"no stale questions")
				await capture("after")
		else:
			check(g.screen=="cloth" and g.cloth_station==0,"directly handle the cloth on the rack")
			await capture("rack")
		g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("VINE_ANSWER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
