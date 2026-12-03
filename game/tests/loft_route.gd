extends "res://tests/guide_route.gd"

func checkpoint(suffix:String)->void:
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+suffix)==OK,"checkpoint "+suffix)

func finish_roll()->void:
	check(g.screen=="roll_cart","measuring table started to move")
	for i in 96:
		if g.screen!="roll_cart":break
		g._process(1.0/60)
		for rack:Rect2 in g.Loft.RACKS:check(not rack.has_point(g.hero),"player clears the fixed tables")
	check(g.screen=="walk" and g.can_stand(g.hero),"measuring table settled, player standing clear")
	check(g.local_spots.measure_cart.p==g.Loft.cart(g.world).get_center(),"handle moves in world")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("loft-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);pick_place("loft");use("exit");use("south_w")
	check(g.guided_spot().id=="up_front","front stair suggested at the dye yard")
	approach("up_front");checkpoint(".front_stair");tap(KEY_E)
	check(g.room=="loft" and g.can_stand(g.hero) and not g.world.hook,"accessible indoor gallery before any story errand")
	check(not g.can_stand(g.Loft.ACROSS.get_center()) and g.can_stand(g.Loft.PARKED.get_center()),"first collision layout")
	walk(Vector2(764,634))
	var window:Dictionary=g.local_spots.loft_window
	var around:=verify(draw_path(window),window)
	g._process(.5);await capture("两道布案间")
	use("loft_window");check(g.screen=="loft_window" and g.Loft.window_caption(g).contains("缝边") and g.notes.has("loft_view"),"upper window shows initial cloth")
	await capture("开窗望坊前");tap(KEY_D);check(g.loft_look==1,"window looks toward southern staircase")
	await capture("南埠后梯");tap(KEY_E)
	use("down_back");check(g.room=="market" and g.hero.y>700 and g.can_stand(g.hero),"front-to-back full gallery traverse with bench closed")
	pick_place("loft");check(g.guided_spot().id=="up_back","nearer southern stair suggested")
	choose_at("gauze_clip","拉开薄纱");choose_at("dyer","翻一下晾布");choose_at("xiaoman","把小纱样放在样桌上")
	use("up_back");approach("measure_cart");checkpoint(".at_cart")
	var original:Vector2=g.hero
	tap(KEY_E);g._process(.72)
	check(g.screen=="roll_cart" and g.hero.distance_to(original)>32,"feet move alongside the bench")
	g.persist();cleanup();spawn();tap(KEY_ENTER)
	check(g.hero==original and not g.world.get("measure_parked",false) and g.can_stand(g.hero),"interrupted roll returns to secured starting spot")
	tap(KEY_E);finish_roll()
	check(g.world.get("measure_parked",false) and g.can_stand(g.Loft.ACROSS.get_center()) and not g.can_stand(g.Loft.PARKED.get_center()),"table opened straighter passage")
	walk(Vector2(764,634))
	pick_place("loft");window=g.local_spots.loft_window
	var direct:=verify(draw_path(window),window)
	check(around>direct+700,"new route takes the centre between tables")
	await capture("挪案后直通临街窗")
	use("loft_window")
	check(g.Loft.window_caption(g).contains("两只白燕") and g.Loft.window_caption(g).contains("样桌"),"the real lower-floor arrangement seen from the upper window")
	await capture("楼窗望见自己摆好的布");tap(KEY_R)
	tap(KEY_ESCAPE);cleanup();spawn();tap(KEY_ENTER)
	check(g.room=="loft" and g.world.get("measure_parked",false) and g.Dye.veil(g)=="table","both floors resume together")
	approach("measure_cart");tap(KEY_E);finish_roll()
	check(not g.world.get("measure_parked",false) and not g.can_stand(g.Loft.ACROSS.get_center()),"return table to its original spot")
	use("down_front");check(g.room=="market" and g.hero.y<370,"back-to-front return with same unmodified story")
	g.hush();await create_timer(.2).timeout;cleanup();await create_timer(.16).timeout
	print("LOFT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters),"around_px":roundi(around),"through_px":roundi(direct)}))
	quit(0 if failures.is_empty() else 1)
