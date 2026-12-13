extends "res://tests/mill_walk_back_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sweep-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","我来安排船上的座位")
	var b=g.ferry_seats
	for i in [1,3]:click_book(b.boat_frame()*(b.BENCHES[i]-Vector2(0,29)))
	glide(.6);tap(KEY_T)
	var h=g.helm
	var trial=h.line
	var old:Dictionary=g.world.get("ferry_at_helm",{}).duplicate()
	check(g.screen=="ferry_helm","take the loaded boat")
	var shallow:Vector2=h.frame()*Vector2(486,160)
	mouse(shallow,true)
	check(trial.active and trial.stops and trial.passage.size()>3,"the far target is on water but the reed tongue is in the way")
	await capture("shallow")
	var safe:Vector2=h.frame()*Vector2(222,268)
	steer(safe)
	check(not trial.stops and trial.passage.size()>6 and h.pos==h.START and not h.target.is_finite(),"a sweeping turn clears the reeds without moving the family")
	check(not h.skimmed and old==g.world.ferry_at_helm,"no collision, save or achievement from a proposed turn")
	await capture("clear")
	var predicted:Vector2=trial.passage[-1]
	tap(KEY_ESCAPE);mouse(safe,false)
	check(not h.stopped and not trial.active and not h.target.is_finite(),"escape releases just the held water")
	mouse(shallow,true);steer(safe);mouse(safe,false)
	check(not trial.active and h.target.is_finite(),"sail on release")
	for i in 800:
		g._process(.025)
		if not h.target.is_finite():break
	check(h.pos.distance_to(predicted)<5 and not h.skimmed,"real momentum follows the preview")
	mouse(h.frame()*Vector2(470,294),true)
	await capture("moving")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(safe,false)
	check(h.stopped and not trial.active and not h.target.is_finite(),"rest clears the curve")
	await capture("rest")
	tap(KEY_E);mouse(Vector2(610,250),true);mouse(Vector2(888,503),false)
	check(not h.target.is_finite() and not trial.active,"dropping outside the water cancels the course")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("FERRY_LINE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
