extends "res://tests/walk_prompt_route.gd"

func doorway(label_:String)->void:
	chapter_file=dest.path_join(label_+"-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");g._process(.6)
	check(g.screen=="walk" and g.greeting.door_box(g).has_area(),"first trip")

func rest()->void:
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	doorway("call")
	var where:Rect2=g.greeting.door_box(g)
	var board:Vector2=(g.local_spots.ferry_board.p-Vector2(14,70)-g.cam)*g.zoom_factor
	check(not where.intersects(Rect2(board,Vector2(48,57)*g.zoom_factor)),"leave the signal board clickable")
	print("BUTTON ",where)
	await capture("invite")
	lift_at(where.get_center())
	check(g.greeting.doorstep_hover and not g.scene_walk.destination.is_finite(),"hover only")
	await capture("near")
	var start:Vector2=g.hero
	click_book(where.get_center())
	check(g.hero==start and g.scene_walk.spot_id=="boatwoman" and not g.greeting.door_box(g).has_area(),"walk normally")
	arrive()
	check(g.hero.distance_to(g.local_spots.boatwoman.p)<78 and g.source=="boatwoman","ask on arrival")
	print("ARRIVED ",g.screen," ",g.source)
	await capture("shen")
	await rest()
	doorway("keys")
	tap(KEY_Y)
	check(g.scene_walk.spot_id=="boatwoman","call by key")
	key(KEY_A,true);g._physics_process(.016);key(KEY_A,false)
	check(not g.scene_walk.destination.is_finite() and g.screen=="walk","cancel with movement")
	await rest()
	doorway("alone")
	g._process(10.)
	check(not g.greeting.door_box(g).has_area(),"fades")
	use("home");use("exit");g._process(.6)
	check(not g.greeting.door_box(g).has_area(),"returning does not retrigger it")
	await capture("quiet")
	await rest()
	print("ASK_SHEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
