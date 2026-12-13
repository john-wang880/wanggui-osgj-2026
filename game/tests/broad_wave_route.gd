extends "res://tests/hail_wake_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("sweep-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit");walk_time(3)
	walk(Vector2(469,548));walk_time(1);walk(Vector2(503,683));walk_time(3)
	var trip=g.mother_walk;var scarf=g.hailing_scarf
	tap(KEY_J);at_passing_boat(0)
	# A low sweep, a lift with only its tip above the line and a
	# single upward diagonal are not the outward-and-back signal.
	for apex in [Vector2(530,314),Vector2(530,261),Vector2(530,178)]:
		mouse(scarf.cloth_box().get_center(),true)
		pointer_move(apex)
		if apex.y>250:pointer_move(Vector2(410,191))
		mouse(Vector2(171,391),false)
		check(trip.mode=="watch" and not scarf.held,"no complete high wave yet")
	mouse(scarf.cloth_box().get_center(),true)
	pointer_move(Vector2(530,178))
	check(scarf.swing_dir==1 and trip.mode=="watch","one sweep above the wall")
	await capture("out")
	pointer_move(Vector2(410,191))
	await capture("return")
	check(trip.mode=="listens","wait for the separate point to the step")
	mouse(Vector2(171,391),false)
	await capture("letgo")
	check(trip.mode=="coming" and g.notes.has("scarf_berth"),"one wide lift, return and release on the step")
	check(not scarf.held and not g.notes.has("greens_boat"),"no pilot testimony for giving a signal")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("BROAD_WAVE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
