extends "res://tests/skiff_deck_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("trim-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F)
	var b=g.skiff
	var s=b.sail
	var shore:Vector2=b.BERTHS[2]
	click_book(shore);glide(.7)
	await capture("flat")
	key(KEY_DOWN,true);glide(1.19);key(KEY_DOWN,false)
	check(b.aim==shore and s.sheet>62. and s.fullness(b)>.8,"ease the sheet while following the marked bank")
	await capture("full")
	click_book(shore);tap(KEY_C);glide(.45)
	draw_blade(2,9)
	check(b.aim==shore and s.sheet<60. and b.deck.grip==0,"grab and release the clew without losing the bank")
	await capture("knot")
	tap(KEY_C);glide(.45);tap(KEY_LEFT)
	check(not b.aim.is_finite(),"manual steering still takes the helm")
	click_book(shore);key(KEY_UP,true);glide(.35);key(KEY_UP,false)
	check(b.aim==shore and s.sheet<36.,"take in the sheet without unlatching")
	set_wide()
	check(b.aim==shore,"a pointer on the rope also preserves the route")
	tap(KEY_R)
	check(b.anchored and not b.aim.is_finite(),"braking releases the route")
	click_book(shore);glide(9.)
	check(b.nearby()==2 and s.clean_leg,"reach the reeds entirely by wind")
	await capture("moored")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("TRIM ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
