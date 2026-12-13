extends "res://tests/skiff_sight_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("saucer-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	var s=b.sight
	tap(KEY_X);click_book(s.ROOF);click_book(s.PLUMB);tap(KEY_E);tap(KEY_X);glide(7.);tap(KEY_X)
	check(g.notes.has("moon_cup") and not g.notes.has("cup_mate"),"the river only gives up half")
	paddle_to(b.BERTHS[0]);tap(KEY_E);select_note("moon_cup")
	await capture("leaf")
	tap(KEY_T);arrive()
	check(g.screen=="interact" and g.source=="teaman" and g.talk_fold=="cup_witness" and not g.notes.has("cup_mate"),"wait to show the porcelain at the counter")
	await capture("offer")
	tap(KEY_F)
	check(g.screen=="talk" and g.notes.count("cup_mate")==1,"lift the short leg of the tray")
	await capture("plate")
	finish_talk();select_note("cup_mate");tap(KEY_R)
	check(g.pair_index>=0,"put two broken edges side by side")
	await capture("pair")
	tap(KEY_R)
	check(not g.journal_leaf.can_ask(g,"moon_cup"),"do not present the same shard twice")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("CUP_WITNESS ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
