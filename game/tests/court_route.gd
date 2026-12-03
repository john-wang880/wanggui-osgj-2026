extends "res://tests/loft_route.gd"

func reload()->void:
	g.persist();g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("court-branch.cfg");spawn();tap(KEY_ENTER)
	use("exit");use("south_w")
	approach("xiaoman")
	var other:Dictionary=g.next_spot(g.closest())
	check(not other.is_empty(),"multiple objects around the apprentice")
	if not other.is_empty():
		tap(KEY_F);check(g.closest().id==other.id,"F picks the previewed object")
		await capture("00_染架与小满之间切换")
		for i in g.hotspots.size():
			if g.closest().id=="xiaoman":break
			tap(KEY_F)
	await capture("01_染坊互动提示")
	tap(KEY_E);tap(KEY_E)
	check(g.screen=="talk" and g.speaker=="小满","nearby speaker")
	await capture("02_小满说话");finish_talk()
	use("market_court")
	check(g.room=="court" and g.hero.x>1200,"physical curtain from market")
	walk(Vector2(852,408));checkpoint(".sample")
	var origin:Vector2=g.hero
	tap(KEY_F1);key(KEY_A,true);ticks(24);key(KEY_A,false)
	check(g.screen=="keyboard" and g.hero==origin,"help freezes walking")
	await capture("03_按键页");tap(KEY_ESCAPE)
	check(g.screen=="walk" and g.hero==origin,"help returns without closing the route")
	await capture("04_晒廊的两条路")
	check(not g.can_stand(Vector2(743,390)) and not g.can_stand(Vector2(777,720)),"both passages blocked")
	use("yard_hem");check(g.world.get("yard_load","")=="cloth","real cloth in hand")
	walk(Vector2(1020,386));check(not g.world.has("yard_load") and not g.notes.has("court_cloth"),"tether stretches and returns without reward")
	use("yard_hem");checkpoint(".carrying");reload()
	check(g.world.get("yard_load","")=="cloth","carrying cloth after normal reload")
	await capture("05_托着湿布")
	use("yard_hook1");check(g.world.get("court_cloth",-1)==1 and g.notes.has("court_cloth"),"hung on east wall")
	check(g.can_stand(Vector2(743,390)) and not g.can_stand(Vector2(777,720)),"only back path opened")
	walk(Vector2(594,396));await capture("06_布靠墙后走过去")
	use("court_loft");use("loft_court");check(g.room=="court" and g.hero.x<250,"reverse entry from gallery")
	use("yard_hamper");checkpoint(".basket");check(g.world.get("yard_load","")=="basket","lifted wicker baskets")
	use("yard_nest0");check(g.world.get("court_basket",-1)==0 and g.notes.has("court_basket"),"nested on dry west side")
	walk(Vector2(918,712));await capture("07_染缸前的空道")
	check(g.can_stand(Vector2(777,720)) and not g.can_stand(Vector2(777,530)),"front path stays clear, vat remains solid")
	tap(KEY_TAB);await capture("08_晒廊见闻");tap(KEY_TAB);use("court_market");check(g.room=="market","returned to original street")
	cleanup();chapter_file=dest.path_join("basket-only.cfg");spawn();tap(KEY_ENTER)
	use("exit");use("south_w");use("up_front");use("loft_court")
	use("yard_hamper");use("yard_nest0");walk(Vector2(930,708));use("court_market")
	check(g.room=="market" and not g.world.has("court_cloth"),"basket-only route reaches market before investigating cloth")
	g.hush();await create_timer(.21).timeout;cleanup();await create_timer(.18).timeout
	print("COURT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}));quit(0 if failures.is_empty() else 1)
