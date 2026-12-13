extends "res://tests/hailing_scarf_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("wake-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit");walk_time(3)
	walk(Vector2(469,548));walk_time(1);walk(Vector2(503,683));walk_time(3)
	var trip=g.mother_walk;var scarf=g.hailing_scarf
	check(trip.mode=="watch" and scarf.available(g),"on the steps")
	tap(KEY_J);await capture("far")
	at_passing_boat(0);flow(2.3);await capture("pass")
	mouse(scarf.cloth_box().get_center(),true);pointer_move(Vector2(394,205))
	await capture("high")
	pointer_move(Vector2(513,195));await capture("turn")
	pointer_move(Vector2(406,195))
	check(trip.mode=="listens","the pilot hears the scarf")
	await capture("ask")
	pointer_move(Vector2(232,181))
	await capture("across")
	check(trip.mode=="listens" and not g.notes.has("greens_boat"),"the wave still needs a landing")
	pointer_move(Vector2(412,176))
	pointer_move(Vector2(173,395));mouse(Vector2(173,395),false)
	flow(.92);await capture("coming")
	flow(2.1);await capture("tied")
	click_book(scarf.boat_box(g).get_center())
	check(g.screen=="talk" and g.notes.has("greens_boat"),"speak to the boatwoman")
	finish_talk();g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("HAIL_WAKE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
