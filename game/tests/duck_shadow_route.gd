extends "res://tests/duck_course_route.gd"

func red(extra:float)->void:
	var toy=g.duck_course
	lodge(toy.GATES[0].x-19.);drift(extra)
	drag_piece(toy.pos,toy.pos+Vector2(2,-94));reach_gate(1)

func blue_and_home()->void:
	var toy=g.duck_course
	lodge(toy.GATES[1].x-19.)
	tap(KEY_DOWN);key(KEY_SPACE,true);drift(.92);key(KEY_SPACE,false)
	for i in 240:
		if toy.gates==2:break
		if i%45==0 and absf(toy.pos.y-toy.GATES[1].y)>52:
			var dy:float=toy.GATES[1].y-toy.pos.y
			drag_piece(toy.pos,toy.pos+Vector2(0,clampf(dy*.55,-75,75)))
		drift(.1)
	check(toy.gates==2,"steer through the blue gate")
	lodge(toy.BERTH.x-2.);to_berth()

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("shadow-%d.cfg"%Time.get_ticks_usec())
	if args.size()>1 and args[1].ends_with(".cfg"):
		check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"copy a saved run from an earlier published version")
		spawn();tap(KEY_ENTER);menu_board()
		check(g.duck_course.gates==1 and g.duck_course.mode=="running" and not g.duck_course.shadow.recording,"an old save resumes at its red gate")
		blue_and_home();check(g.duck_course.mode=="home" and not g.world.has("duck_fastest"),"the legacy run can finish without fabricating a missing start")
		tap(KEY_R)
	else:
		spawn();tap(KEY_ENTER);use("exit");point_world(g.duck_course.WORLD_DUCK.get_center())
	var toy=g.duck_course
	drift(2.);check(toy.shadow.elapsed==0 and not g.world.has("duck_fastest"),"time starts at release, with no invented opponent")
	tap(KEY_SPACE);red(6.);blue_and_home()
	check(g.world.has("duck_fastest"),"a complete run creates an actual local ghost")
	if not g.world.has("duck_fastest"):quit(1);return
	var first:Dictionary=g.world.duck_fastest.duplicate(true)
	check(first.samples.size()>12 and first.splits.size()==2 and first.samples[0]==Vector3(0,toy.START.x,toy.START.y),"the replay contains movement and both real gate times")
	check(toy.shadow.at(first.samples,first.time+5).distance_to(toy.BERTH)<.1,"the ghost rests at the inlet after its finish")
	click_book(toy.RACE.get_center())
	check(toy.mode=="running" and toy.shadow.racing and toy.strokes==0,"race from shore with a single click")
	red(0.);drift(.25)
	var delta:float=toy.shadow.splits[0]-first.splits[0]
	var old_pos:Vector2=toy.shadow.at(first.samples,toy.shadow.elapsed)
	check(delta<-4. and old_pos.distance_to(toy.pos)>35.,"matching the earlier gate without its wait gets ahead of the recorded duck")
	await capture("红门前超过自己上一趟的水影")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var t:float=toy.shadow.elapsed;drift(1.2)
	check(t==toy.shadow.elapsed,"switching windows pauses both ducks")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	var held:Vector2=toy.pos;tap(KEY_ESCAPE);await reenter();menu_board();toy=g.duck_course
	check(toy.shadow.racing and absf(t-toy.shadow.elapsed)<.03 and toy.pos.distance_to(held)<.3 and toy.shadow.splits.size()==1,"resume a live race with its elapsed time, trajectory and split intact")
	blue_and_home()
	check(g.world.duck_fastest.time<first.time-3. and toy.shadow.result.begins_with("快了"),"beating the water shadow sets a faster run")
	await capture("到岸留下了更快的一趟")
	var improved:Dictionary=g.world.duck_fastest.duplicate(true);var best_strokes:int=g.world.duck_best
	tap(KEY_T);red(14.);blue_and_home()
	check(g.world.duck_fastest==improved and g.world.duck_best==mini(best_strokes,toy.strokes) and toy.shadow.result.begins_with("慢了"),"a slower race preserves the faster path and the independent strokes record")
	tap(KEY_R);drift(1.);check(not toy.shadow.racing and toy.mode=="tied","practice can still start on its own")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("DUCK_SHADOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"first":first.time,"improved":improved.time,"red_delta":delta}));quit(0 if failures.is_empty() else 1)
