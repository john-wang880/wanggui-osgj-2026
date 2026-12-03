extends "res://tests/scene_walk_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("knock-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");approach("ferry_board");tap(KEY_E)
	tap(KEY_R)
	var sound=g.ferry_knock
	check(g.screen=="ferry_knock" and sound.phase=="listen","raise the real ferry board and listen")
	tap(KEY_SPACE);check(sound.taps.is_empty(),"the call cannot be answered before it plays")
	g._process(2.25);tap(KEY_SPACE);g._process(.38);tap(KEY_SPACE);g._process(.38);tap(KEY_SPACE)
	check(sound.phase=="retry" and not g.told.has("ferry_knock"),"three even strokes do not produce the ferryman's answer")
	tap(KEY_R);g._process(.84)
	check(sound.heard==2 and sound.taps.is_empty(),"replay clears the attempt and the first two knocks appear close together")
	await capture("柳桥边听船声")
	g._process(1.4);click_book(sound.board_at(g));g._process(.34);click_book(sound.HAND.get_center());g._process(.92);tap(KEY_SPACE)
	check(sound.phase=="done" and g.told.get("ferry_knock",false) and not g.world.lamp,"answer the audible and visible pattern by either input")
	await capture("隔水应声")
	tap(KEY_E);tap(KEY_ESCAPE);pick("存档并回标题");tap(KEY_ENTER)
	approach("boatwoman");tap(KEY_E)
	check(g.menu_items().has("问刚才那三下船声"),"the shared rhythm is remembered after loading")
	tap(KEY_ESCAPE);approach("ferry_board");ground(g.local_spots.ferry_board.p-Vector2(0,51));arrive()
	check(g.screen=="ferry_knock" and sound.phase=="listen","the raised flag itself opens the call by mouse")
	tap(KEY_ESCAPE);tap(KEY_E)
	check(not g.world.get("ferry_board_up",false) and g.told.get("ferry_knock",false),"lowering the sign retains the conversation")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("FERRY_KNOCK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
