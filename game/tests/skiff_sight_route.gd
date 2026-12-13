extends "res://tests/skiff_deck_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("moon-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	var s=b.sight
	click_book(s.DIAL.get_center())
	var start:Vector2=b.pos
	check(s.reading and b.anchored,"turn over the compass at the red post")
	await capture("start")
	tap(KEY_E)
	check(not s.solved(g) and s.reading and s.words.contains("屋顶"),"wait for a genuine alignment")
	mouse(s.tips[0],true);motion(s.ROOF);mouse(s.ROOF,false)
	tap(KEY_E)
	check(s.reading and s.words.contains("铅坠") and b.pos==start,"one line does not move the boat")
	await capture("roof")
	mouse(s.tips[1],true);motion(Vector2(399,392))
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(s.grip<0,"release the sight on focus loss")
	tap(KEY_ESCAPE)
	check(g.screen=="river_skiff" and not s.reading,"back out to the same stretch of water")
	tap(KEY_X)
	for i in 3:tap(KEY_RIGHT)
	check(s.tips[1]==s.PLUMB and s.tips[0]==s.ROOF,"use the keyboard to drop the final plumb line")
	await capture("cross")
	click_book(s.SEAL.get_center());glide(.1)
	check(not s.reading and s.solved(g) and b.pos==start and not g.notes.has("moon_cup"),"a remembered position is not the cup")
	await capture("glint")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();spawn();g.set_process(false);tap(KEY_ENTER)
	b=g.skiff;s=b.sight
	check(s.solved(g) and not s.reading and not g.notes.has("moon_cup"),"keep the sight, not the overlay")
	click_book(s.crosspoint());glide(6.)
	check(s.close_by(b) and b.anchored and not g.notes.has("moon_cup"),"row to the sight before reaching in")
	await capture("reach")
	tap(KEY_X);tap(KEY_X)
	check(g.notes.count("moon_cup")==1 and not s.can_read(g,b),"recover the missing half once")
	await capture("found")
	paddle_to(b.BERTHS[0]);tap(KEY_E);select_note("moon_cup")
	await capture("page")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_SIGHT ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
