extends "res://tests/ferry_seats_route.gd"

func advance(seconds:float)->void:
	for i in ceili(seconds/.025):g._process(.025)

func lead_to(x:float)->void:
	var bridge=g.gangway
	click_serving(Vector2(x,bridge.floor_y(x)))
	advance(1.65)

func reopen_sample()->void:
	spawn();pick("水街片段");pick("接一家人回西渡")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("gangway-%d.cfg"%Time.get_ticks_usec())
	reopen_sample();choose_at("father","我来搀爹走跳板")
	var bridge=g.gangway
	check(g.screen=="mill_gangway","open the boarding plank from father's conversation")
	var initial:float=bridge.father
	click_serving(Vector2(450,47))
	check(bridge.words.contains("踩在板上"),"the water and sky aren't walkable")
	lead_to(initial+128);tap(KEY_E);advance(.2)
	check(bridge.father==initial and bridge.words.contains("差一截"),"the daughter cannot reach back across a wide gap")
	lead_to(initial+73);click_serving(Vector2(initial,bridge.floor_y(initial)-28))
	advance(.4);check(bridge.father>initial and bridge.supporting,"father takes his own steps towards her")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stopped:float=bridge.father
	advance(.8);check(bridge.father==stopped and bridge.resting,"losing focus stops both actors")
	tap(KEY_E);advance(.2)
	check(bridge.father==stopped and not bridge.resting,"resuming does not pull father unexpectedly")
	tap(KEY_E);advance(.9)
	lead_to(bridge.father+70);tap(KEY_E)
	await capture("回身搭住爹的手")
	tap(KEY_ESCAPE)
	var saved:Vector2=Vector2(bridge.daughter,bridge.father)
	tap(KEY_ESCAPE);pick("存档并回标题");g.writer.poll(true);g.hush()
	await create_timer(.28).timeout;cleanup();reopen_sample()
	choose_at("father","接着搀爹上船");bridge=g.gangway
	check(g.screen=="mill_gangway" and saved.distance_to(Vector2(bridge.daughter,bridge.father))<.01,"both sets of feet survive reopening the chapter")
	for i in 12:
		var distance:float=bridge.JOIN.x-bridge.father
		if distance<.02:break
		var stride:float=minf(56,distance-28) if distance>56 else distance
		lead_to(bridge.father+stride+22);tap(KEY_E);advance(1.35)
	check(is_equal_approx(bridge.father,bridge.JOIN.x),"father waits at the end of the timber")
	lead_to(bridge.JOIN.x+70)
	for i in 100:
		if absf(bridge.wave())>12:break
		advance(.025)
	tap(KEY_E);advance(.06)
	check(bridge.father==bridge.JOIN.x and bridge.words.contains("还在荡"),"the heaving bow interrupts his next step")
	await capture("等船沿与板头齐平")
	for i in 130:
		if absf(bridge.wave())<3:break
		advance(.025)
	tap(KEY_E);advance(1.3)
	check(bridge.father>bridge.JOIN.x,"matching the height opens the step onto the ferry")
	lead_to(bridge.FINISH+22);tap(KEY_E);advance(1.4)
	check(g.screen=="ferry_seats" and g.world.get("gangway_walked",false) and g.notes.has("gangway_walked"),"reach the actual departure seats with one memory")
	check(g.ferry_seats.seats==["father","chengsu","basket","douzi"],"father is seated at the bow")
	tap(KEY_ESCAPE)
	check(g.local_spots.has("father") and g.local_spots.father.p==Vector2(1242,744),"leaving the seating view keeps him at the boat")
	choose_at("boatwoman","我来安排船上的座位")
	swap_seats(1,3);swap_seats(2,3);tap(KEY_F)
	check(g.screen=="crossing","arranging the family releases the real ferry")
	g._process(2);g._process(4);finish_talk()
	check(g.room=="street" and g.world.get("rescued",false),"the family arrives at West Ferry")
	g.hush();g.writer.poll(true);await create_timer(.32).timeout;cleanup();await create_timer(.28).timeout
	print("MILL_GANGWAY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
