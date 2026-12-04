extends "res://tests/duck_duet_route.gd"

func gallery()->void:
	spawn();pick("水街片段");pick("跟沈娘赛木鸭")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("ferrier-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段")
	while g.focus<g.menu_items().find("跟沈娘赛木鸭"):tap(KEY_S)
	await capture("水街画册里的木鸭陪练")
	tap(KEY_E)
	var d=g.duck_duet
	check(g.screen=="duck_duet" and d.solo_rival and d.stage=="ready" and d.racers[1].ready,"open the match straight from the first gallery page")
	click_book(d.racers[1].pos);flow(.4);check(d.stage=="ready","only the child decides when to start")
	tap(KEY_ENTER);flow(2.7);tap(KEY_UP);key(KEY_ENTER,true);flow(.3);key(KEY_ENTER,false)
	check(d.racers[0].strokes==1 and d.racers[0].speed.y<0. and d.racers[1].strokes==0,"arrows and return steer the solo player's own duck")
	for i in 110:
		flow(.06)
		if d.racers[1].strokes>0 and d.racers[1].held:break
	check(d.racers[1].strokes>0 and d.racers[1].held,"the ferrier independently chooses, holds and releases her pole")
	await capture("沈娘自己举竿带白头鸭过苇门")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var held:Vector2=d.racers[1].pos;var seconds:float=d.seconds
	flow(.6);check(d.racers[1].pos==held and d.seconds==seconds,"focus loss freezes the entire water course")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);g.persist();g.writer.poll(true);cleanup()
	gallery();d=g.duck_duet
	check(g.screen=="duck_duet" and d.racers[1].pos.distance_to(held)<.1 and absf(d.seconds-seconds)<.01,"reopen the same sample at the saved current and coordinates")
	for i in 600:
		flow(.23)
		if d.racers[1].finish>=0.:break
	check(d.racers[1].finish>=0. and d.racers[1].gates==2 and d.stage=="running" and not g.notes.has("duck_ferrier"),"the ferrier can win and waits on the bank for the child")
	for i in 500:
		drive(0);flow(.27)
		if d.stage=="done":break
	check(d.stage=="done" and g.notes.has("duck_ferrier") and not g.notes.has("duck_ferrier_win") and not g.notes.has("duck_pair") and not g.world.has("duck_fastest"),"race facts match the actual result and leave solo records independent")
	await capture("沈娘等到枣木鸭也上岸")
	tap(KEY_ESCAPE);tap(KEY_B)
	var layout=g.duck_course.layout
	for course in 9:
		if course==layout.ORIGINAL:continue
		for j in 2:
			click_book(Vector2(layout.LANES[j]-30,layout.LEVELS[layout.level(course,j)]))
		tap(KEY_C)
		check(d.stage=="ready" and d.layout.course==course,"fresh match on course "+str(course))
		tap(KEY_SPACE);flow(2.7)
		for i in 600:
			flow(.23)
			if d.racers[1].finish>=0.:break
		check(d.racers[1].finish>=0. and d.racers[1].gates==2,"ferrier clears both gates on layout %d at %s"%[course,d.racers[1].pos])
		tap(KEY_ESCAPE)
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	g.persist();g.writer.poll(true);cleanup();gallery()
	check(g.screen=="walk","reopening the chapter after leaving the rack respects the saved walk")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("DUCK_FERRIER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
