extends "res://tests/skiff_deck_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("compass-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	var h=b.atlas.heading
	var hold:Vector2=b.atlas.HOLD.get_center()
	var actions:=[b.atlas.ATLAS,b.deck.SWITCH,b.PAUSE,b.atlas.HOLD,g.fieldbook.READY]
	for i in actions.size():
		for j in i:check(not actions[i].intersects(actions[j]),"deck controls have independent targets")
		check(actions[i].end.y<=55,"tools clear the water")
	check(h.expanded==1.,"tool names shown when borrowing a boat")
	await capture("pier")
	click_book(b.BERTHS[1]);glide(.5)
	check(h.expanded==0. and b.aim==b.BERTHS[1],"let the banks show through")
	motion(hold);glide(.2)
	check(h.expanded==1. and not b.anchored,"hover shows names without taking the helm")
	await capture("tools")
	click_book(hold);glide(.3)
	check(h.expanded==1. and b.anchored and not b.aim.is_finite(),"the brake is available before borrowing a sail")
	paddle_to(b.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);set_wide()
	click_book(b.BERTHS[2]);glide(.9)
	check(h.expanded==0. and b.sail.raised and b.aim==b.BERTHS[2],"travel under canvas with the tools folded")
	await capture("sail")
	click_book(hold);glide(.38)
	check(h.expanded==1. and b.anchored,"same brake under sail")
	click_book(b.atlas.ATLAS.get_center());glide(.3)
	check(b.atlas.showing and h.expanded==1.,"see the bank and the map action together")
	await capture("map")
	tap(KEY_ESCAPE);click_book(b.deck.SWITCH.get_center());glide(.5)
	check(b.deck.close,"close view is reachable from its illustrated boat")
	click_book(b.PAUSE.get_center())
	check(g.screen=="skiff_pause","rest by the bank")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_HEADING ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
