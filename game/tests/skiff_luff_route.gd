extends "res://tests/skiff_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wind-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	var help=b.luff
	paddle_to(b.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();paddle_to(Vector2(540,282));tap(KEY_F)
	for j in 2:
		var aim:Vector2=b.pos-b.sail.wind(b.pos)*110.
		click_book(aim)
		glide(.41)
		check(not help.visible(g,b) and b.aim==aim,"a brief turn leaves the target alone")
		glide(3.4)
		check(help.visible(g,b) and help.courses.size()>0,"show at least one heading on open water")
		if help.courses.is_empty():break
		await turn_frame("wind"+str(j))
		var next:Vector2=help.courses[0]
		for tip in help.courses:
			for i in 12:check(b.valid_water(b.pos.lerp(tip,i/11.),false),"room to steer")
		tap(KEY_TAB);check(not help.visible(g,b),"no offer on the chart");tap(KEY_ESCAPE)
		if j==0:click_book(next)
		else:tap(KEY_Z)
		check(b.aim==next and not help.visible(g,b),"change heading only by request")
		glide(.87)
		await turn_frame("free"+str(j))
		glide(6.)
		check(b.anchored and b.pos.distance_to(next)<10.,"reach the suggested point without rowing")
	tap(KEY_F)
	check(not help.visible(g,b),"lowering the sail clears the offer")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_LUFF ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
