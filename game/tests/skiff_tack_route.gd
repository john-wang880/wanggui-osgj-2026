extends "res://tests/skiff_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tack-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	paddle_to(b.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);set_wide();paddle_to(b.BERTHS[2]);tap(KEY_E)
	start_boat()
	check(b.words.contains("南市"),"hint at the return before raising the sail")
	tap(KEY_UP);glide(.25);tap(KEY_F);tap(KEY_G)
	check(not b.tack.available(g,b) and not b.aim.is_finite(),"rowing breaks the challenge")
	tap(KEY_F);paddle_to(b.BERTHS[1]);tap(KEY_E)
	check(not g.notes.has("skiff_tack"),"a rowed return gets no page")
	start_boat();tap(KEY_F);set_wide();paddle_to(b.BERTHS[2]);tap(KEY_E)
	start_boat();tap(KEY_F)
	var t=b.tack
	check(t.available(g,b) and t.leg==0,"a clean return starts from the reeds")
	await turn_frame("homeward")
	click_book(b.BERTHS[1]);glide(1.65)
	check(b.sail.fullness(b)<.1 and not g.notes.has("skiff_tack"),"the suggestion does not capture a direct heading")
	await turn_frame("wind")
	for i in 4:
		var goal:Vector2=t.target(b)
		if i%2==0:click_book(goal-Vector2(0,21))
		else:tap(KEY_G)
		check(b.aim==goal,"steer one course at a time")
		for frame in 280:
			glide(.025)
			if b.anchored:break
		check(b.anchored and b.pos.distance_to(goal)<=10. and t.leg==mini(i+1,3),"complete course %s on the wind"%i)
		await turn_frame("leg%d"%i)
		if i==1:
			tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();spawn();g.set_process(false);tap(KEY_ENTER)
			b=g.skiff;t=b.tack
			check(t.leg==2 and t.available(g,b) and b.sail.clean_leg,"keep the tack and the sail on a mid-river save")
	check(not g.notes.has("skiff_tack") and not t.available(g,b),"no credit until landing")
	tap(KEY_E)
	check(g.room=="market" and g.screen=="walk" and b.sail.clean_leg and g.notes.count("skiff_tack")==1,"land under wind alone")
	choose_at("xiaoman","告诉小满，风把船送到了芦湾")
	select_note("skiff_tack");tap(KEY_R)
	check(g.pair_index==0,"compare the outward and homeward crossings")
	await turn_frame("pair")
	tap(KEY_R);tap(KEY_TAB)
	start_boat();tap(KEY_F);set_wide();paddle_to(b.BERTHS[2]);tap(KEY_E)
	start_boat();tap(KEY_F)
	check(not b.tack.available(g,b) and b.tack.leg==0,"the swallow leaves the water clear on later trips")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_TACK ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
