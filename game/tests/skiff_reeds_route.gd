extends "res://tests/skiff_sail_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("reeds-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat()
	var b=g.skiff
	var r=b.reeds
	paddle_to(r.PATCHES[0])
	check(r.count_mask(g)==0,"rowing under the tuft cannot raise it")
	paddle_to(b.BERTHS[1]);tap(KEY_E);start_boat();tap(KEY_F)
	click_book(r.PATCHES[0]);glide(.5)
	check(r.count_mask(g)==0 and b.sail.fullness(b)<.3,"a slack sail cannot catch it")
	set_wide();glide(.1)
	await capture("open")
	for i in 3:
		click_book(r.PATCHES[i])
		for frame in 240:
			glide(.025)
			if r.count_mask(g) & (1<<i):break
		check(r.count_mask(g)==(2<<i)-1,"one seed head at a time")
		if i>0:tap(KEY_R)
		if i==0:
			glide(.31)
			await capture("lift")
			tap(KEY_R);glide(.28)
			check(r.count_mask(g)==1 and not g.notes.has("sail_reeds"),"once per patch and no early page")
			tap(KEY_C);glide(.45)
			await capture("deck")
			tap(KEY_C);glide(.45)
			tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();spawn();g.set_process(false);tap(KEY_ENTER)
			b=g.skiff;r=b.reeds
			check(r.count_mask(g)==1 and b.sail.raised and r.burst==-1,"resume on water without replaying a burst")
	glide(.3)
	await capture("snow")
	check(g.notes.count("sail_reeds")==1 and not g.notes.has("skiff_swallow"),"the page is distinct from Xiaoman's embroidery")
	paddle_to(b.BERTHS[2]);tap(KEY_E)
	check(g.room=="marsh" and g.world.get("wind_to_reeds",false),"the optional detour still qualifies as a clean crossing")
	select_note("sail_reeds")
	await capture("page")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("SKIFF_REEDS ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
