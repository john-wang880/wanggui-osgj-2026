extends "res://tests/skiff_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wake-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	var w=b.wake
	glide(.8)
	check(w.points.is_empty(),"still water at departure")
	paddle_to(b.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);set_wide()
	click_book(Vector2(503,308));glide(2.05)
	var at:Vector2=b.pos
	var count:int=w.points.size()
	check(count>=16 and count<=w.CAP,"bounded trail even after a long run")
	var origin:Vector2=w.points[-1]
	var axis:Vector2=w.beams[-1]
	await turn_frame("before")
	click_book(Vector2(688,192));glide(.54)
	var n:int=w.points.find(origin)
	check(n>=0 and w.beams[n]==axis,"turning cannot drag the old wave around")
	check(w.beams[-1].dot(axis)<.95 and b.pos.distance_to(at)>30.,"new water follows the turn")
	await turn_frame("bend")
	tap(KEY_ESCAPE)
	var marks:PackedVector2Array=w.points.duplicate()
	glide(2.)
	check(w.points==marks,"the pause menu freezes the whole wake")
	tap(KEY_ESCAPE);tap(KEY_R);glide(.32)
	check(not w.points.is_empty(),"the last ripples ease out after braking")
	await turn_frame("slowing")
	glide(1.5)
	check(w.points.is_empty() and w.beams.is_empty() and w.born.is_empty(),"no trail remains under a stopped hull")
	await turn_frame("still")
	tap(KEY_F);click_book(b.gate());glide(1.)
	check(not w.points.is_empty(),"rowing also leaves a wake")
	b.enter_channel(g)
	check(w.points.is_empty() and not w.last.is_finite(),"no line across the change of scene")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_WAKE ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
