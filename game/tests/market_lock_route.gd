extends "res://tests/mother_walk_route.gd"

func invite_aboard()->void:
	wait_for_boat(0);tap(KEY_C);walk_time(2.9);tap(KEY_C);finish_talk()
	check(g.market_lock.offer(g),"vegetable seller holds her boat after testimony")
	click_book(g.mother_walk.ACTION.get_center())
	check(g.screen=="market_lock" and g.world.has("market_passage"),"board from the actual low steps")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("market-lock-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit")
	walk(Vector2(469,548));walk_time(1.5);walk(Vector2(503,683));walk_time(3)
	invite_aboard()
	var lock=g.market_lock
	click_book(lock.GATE_BOX.get_center());walk_time(2.2);tap(KEY_E)
	check(lock.nearby()=="hoist" and lock.lift==0 and lock.words.contains("水劲"),"differential pressure holds the gate shut")
	click_book(lock.VALVE_BOX.get_center());walk_time(3.2)
	check(lock.nearby()=="inlet" and lock.admission==1 and lock.level>0,"walk to the painted screw and let water in")
	tap(KEY_E);var still:float=lock.level
	walk_time(.5);check(is_equal_approx(still,lock.level),"the pilot valve can stop halfway")
	tap(KEY_R);walk_time(.4);check(lock.level<still,"bleed water back out and visibly lower the boat")
	tap(KEY_E);walk_time(1.8)
	await capture("菜船随水涨到白痕")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var saved:float=lock.level
	walk_time(.9);check(lock.paused and is_equal_approx(saved,lock.level),"focus pauses the chamber and player together")
	click_book(lock.TITLE.get_center());check(g.screen=="title","save the actual main game mid-lock")
	g.hush();g.writer.poll(true);await create_timer(.30).timeout;cleanup();spawn();tap(KEY_ENTER);lock=g.market_lock
	check(g.screen=="market_lock" and absf(lock.level-saved)<.01 and lock.admission==1,"resume the water and valve at the saved height")
	key(KEY_RIGHT,true);walk_time((lock.HOIST-lock.INLET)/162.0);key(KEY_RIGHT,false)
	check(lock.nearby()=="hoist" and lock.level==1,"walk along the bank as the basin fills")
	var knob:=Vector2(lock.ROPE_X,218)
	mouse(knob,true);walk_time(1.2);await capture("阿澄沿岸收起闸绳");mouse(knob,false)
	check(lock.lift>.30 and lock.lift<.65 and lock.crossing==0,"lifting by hand ratchets the door while the boat waits")
	var middle:float=lock.lift
	walk_time(.5);check(lock.lift==middle,"the rope pawl holds when the mouse is released")
	key(KEY_E,true);walk_time(2);key(KEY_E,false);walk_time(2.4)
	await capture("菜船从木闸下过")
	click_book(lock.STAIRS_BOX.get_center());walk_time(1.6)
	check(g.screen=="market_lock" and lock.crossing>0 and not g.world.get("met_father",false),"reaching the ladder early does not award the story meeting")
	walk_time(5);tap(KEY_E)
	check(g.room=="mill" and g.screen=="walk" and g.hero.distance_to(lock.Reach.MILL_FOOT)<2,"arrive on the mill's real ladder")
	check(g.world.get("market_berthed",false) and g.skiff.dock(g.world)==0 and not g.world.has("market_passage") and g.notes.has("market_lock"),"seller waits while the borrowed skiff remains at home")
	await capture("菜船系在纸坊梯下")
	choose_at("father","爹，脚还疼吗？")
	check(g.world.get("met_father",false) and not g.world.get("rescued",false),"meet father in person on the ordinary story path")
	walk(lock.Reach.MILL_FOOT)
	click_book(g.mother_walk.ACTION.get_center())
	check(g.room=="street" and not g.world.has("market_berthed") and not g.world.get("rescued",false),"the return ride takes only the daughter back to West Ferry")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("MARKET_LOCK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
