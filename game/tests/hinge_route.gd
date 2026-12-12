extends "res://tests/loft_route.gd"

func fresh(tag:String)->void:
	chapter_file=dest.path_join("lane-"+tag+"-%d.cfg"%Time.get_ticks_usec());spawn();tap(KEY_ENTER)

func reload_here()->void:
	g.persist();g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER)

func to_lane()->void:
	use("exit");use("to_quay");use("quay_board")
	check(g.room=="hinge" and g.hero.x<g.board.WEST,"walk to the tea bank")

func push_pin(assisted:bool)->void:
	use("board_pin");check(g.screen=="board_pin","kneel at the hinged side")
	tap(KEY_D);tap(KEY_D)
	if not assisted:
		check(not g.board.locked(g.world) and g.board.pin_step==1,"iron lip stops a high board")
		tap(KEY_A);check(g.board.pin_step==0,"pin and chain can be pulled back")
		tap(KEY_D);tap(KEY_S);tap(KEY_W);tap(KEY_D);check(not g.board.locked(g.world),"letting go separates the holes")
		tap(KEY_S);tap(KEY_D)
	check(g.board.locked(g.world) and g.notes.has("hinge_pin"),"pin went through both eyes")
	tap(KEY_E)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	if args.size()>1 and args[1]!="graphics":
		chapter_file=dest.path_join("sample-verified.cfg");check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"packaged start");spawn();tap(KEY_ENTER)
	else:
		fresh("rope");to_lane();approach("board_rim")
	check(not g.world.hook and not g.board.down(g.world) and g.closest().get("id","")=="board_rim","start empty handed beside raised board")
	checkpoint(".sample");await capture("后渠北廊 · 踏板竖起")
	use("board_rim");use("board_pin");check(not g.can_stand(Vector2(778,514)) and not g.world.get("board_crossed",false),"raised board has no collision deck")
	use("board_rope");use("board_post");check(g.board.rattling>0 and g.world.board_line,"loose post gives visible feedback and keeps rope")
	use("board_ring");check(g.world.board_method=="rope" and g.board.down(g.world),"wall stairs reach the fixed ring without the hook")
	g._process(1.1);walk(Vector2(665,513));key(KEY_D,true);ticks(32);key(KEY_D,false)
	check(g.hero.x<=g.board.WEST and g.board.spring>0 and not g.board.locked(g.world),"unsecured board springs when stepped on and blocks running")
	approach("board_pin");checkpoint(".loose");reload_here();check(g.board.down(g.world) and not g.board.locked(g.world),"independent save of unpinned board")
	tap(KEY_E);tap(KEY_D);await capture("板脚高了半指");tap(KEY_S);await capture("两个铁耳齐平");tap(KEY_ESCAPE)
	check(not g.board.locked(g.world),"leaving an unfinished pin does not open passage");push_pin(false)
	check(g.can_stand(Vector2(778,514)) and not g.can_stand(Vector2(778,555)),"only real plank width is walkable")
	approach("board_rim");walk(Vector2(766,514));checkpoint(".midway");reload_here()
	check(g.hero.x>g.board.WEST and g.hero.x<g.board.EAST and not g.notes.has("hinge_cross"),"reload on deck without inventing a crossing")
	verify(draw_path(g.local_spots.board_socket),g.local_spots.board_socket)
	walk(Vector2(920,514));check(g.notes.has("hinge_cross") and not g.notes.has("water"),"first crossing is physical and independent of water puzzle")
	await capture("从染坊岸回望踏板");use("hinge_east");check(g.room=="market","covered path enters the real dye court")
	use("market_board");walk(Vector2(610,514));use("hinge_west");check(g.room=="quay" and g.board.locked(g.world),"return crossing needs no new pin");cleanup()

	fresh("tea");use("exit");use("tea");choose_at("teaman","请茶伯到后渠扶绳")
	check(g.board.helping(g.world) and not g.local_spots.teaman.person,"tea shop has his empty chair")
	use("tea_quay");use("quay_board");approach("board_helper");checkpoint(".tea");tap(KEY_E)
	check(g.world.board_method=="tea" and not g.world.hook,"tea keeper lowers the board without fetching a tool")
	g._process(1.1);await capture("茶伯在西岸扶绳");push_pin(true)
	check(not g.board.helping(g.world) and not g.local_spots.has("board_helper"),"tea keeper releases the handle after pinning")
	use("hinge_west");use("quay_tea");check(g.local_spots.teaman.person,"tea keeper returned home")
	cleanup();fresh("hook");use("exit");choose_at("rack","拿起借用台上的长钩");equip("长钩")
	use("to_quay");use("quay_board");approach("board_rim");checkpoint(".hook");tap(KEY_E)
	check(g.world.board_method=="hook" and not g.world.get("board_line",false),"the hook works from the paving")
	g._process(1.2);push_pin(false);use("hinge_east");use("market_board")
	walk(Vector2(625,516));check(g.world.get("board_crossed",false),"west and east both register a crossing")
	cleanup();fresh("other-bank");use("exit");use("south_w");use("market_board")
	check(g.hero.x>g.board.EAST and not g.board.down(g.world),"dye side available before the puzzle")
	use("board_socket");check(not g.world.get("board_line",false) and not g.notes.has("hinge_cross"),"view across the water grants no passage")
	use("hinge_east");use("north_w");use("to_quay");use("quay_board");use("board_rope")
	check(g.room=="hinge" and g.world.board_line,"ordinary streets loop round a raised bridge")
	# Let the mixer release the last footsteps and music after several
	# consecutive scene reloads, even when no companion fixture follows.
	g.hush()
	await process_frame
	await create_timer(.25).timeout
	cleanup()
	if args.size()>2 and args[2]!="graphics":
		chapter_file=dest.path_join("father-crossing.cfg");check(DirAccess.copy_absolute(args[2],chapter_file)==OK,"older genuine travelling companion save")
		spawn();tap(KEY_ENTER);use("to_quay");use("quay_board");use("board_rope");use("board_ring");g._process(1.1);push_pin(false)
		walk(Vector2(774,515));checkpoint(".together");reload_here()
		check(g.walking_with_father() and g.Map.on_floor("hinge",g.follow_foot,g.world),"companion loads on the same connected bridge")
		walk(Vector2(998,515));check(g.follow_foot.x>g.board.EAST and g.notes.has("hinge_cross"),"father follows the planted deck")
		g.hush();await create_timer(.18).timeout;cleanup()
	await create_timer(.18).timeout
	print("HINGE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}));quit(0 if failures.is_empty() else 1)
