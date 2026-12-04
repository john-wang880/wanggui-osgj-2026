extends "res://tests/duck_course_route.gd"

func drive(id:int)->void:
	var d=g.duck_duet;var duck=d.racers[id]
	if duck.finish>=0.:return
	var goal:Vector2=d.layout.center(duck.gates) if duck.gates<2 else g.duck_course.BERTH
	var error:float=goal.y-duck.pos.y-duck.speed.y*.85
	if absf(error)>14.:
		var k:int=([KEY_W,KEY_UP] if error<0. else [KEY_S,KEY_DOWN])[id];tap(k)
		tap([KEY_SPACE,KEY_ENTER][id])
	elif duck.speed.x<67.-id*32.:
		tap([KEY_D,KEY_RIGHT][id]);tap([KEY_SPACE,KEY_ENTER][id])

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("ducks-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");menu_board();var toy=g.duck_course;var solo:Dictionary=g.world.duck_current.duplicate(true)
	click_book(g.duck_duet.ENTRY.get_center());check(g.screen=="duck_duet","a new player can enter two-player from the actual rack")
	var d=g.duck_duet;tap(KEY_SPACE);flow(3.);check(d.stage=="ready" and d.racers[0].ready and not d.racers[1].ready,"one player's readiness never starts the clock")
	tap(KEY_ENTER);flow(1.1);check(d.stage=="countdown" and d.racers[0].strokes==0,"a shared countdown releases both boats together")
	flow(1.7);check(d.stage=="running","both ducks depart from the same start line")
	tap(KEY_W);tap(KEY_DOWN);key(KEY_SPACE,true);key(KEY_ENTER,true);flow(.52);key(KEY_SPACE,false)
	check(d.racers[0].strokes==1 and d.racers[1].held and d.racers[1].strokes==0,"one key-up only releases the correct player's paddle")
	key(KEY_ENTER,false);check(d.racers[0].speed.y<0. and d.racers[1].speed.y>0.,"simultaneous players can steer in opposite directions")
	await capture("枣木鸭和白头鸭在同一条河上分开水路")
	key(KEY_SPACE,true);key(KEY_ENTER,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stopped:float=d.seconds;flow(1.);key(KEY_ENTER,false);key(KEY_SPACE,false)
	check(d.seconds==stopped and not d.racers[0].held and not d.racers[1].held and d.racers[0].strokes==1,"switching windows freezes both and drops both unfinished strokes")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	var before:Vector2=d.racers[1].pos;tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();menu_board();tap(KEY_V);d=g.duck_duet;toy=g.duck_course
	check(d.racers[1].pos.distance_to(before)<.1 and absf(d.seconds-stopped)<.02,"both actual toys and their clock survive a title reload")
	var one_finished:=false
	for step in 200:
		drive(0);drive(1);flow(.29)
		if (d.racers[0].finish>=0.)!=(d.racers[1].finish>=0.):one_finished=true
		if d.stage=="done":break
	check(one_finished and d.stage=="done" and d.racers[0].gates==2 and d.racers[1].gates==2,"both play to the berth and the slower finisher remains in control")
	check(g.notes.has("duck_pair") and not g.notes.has("duck_gates") and not g.world.has("duck_fastest") and g.world.duck_current==solo,"duet results do not write a solo ghost or complete the solo course")
	if d.stage=="done":await capture("两只木鸭都靠岸，记下各自的时间和拨数")
	tap(KEY_ESCAPE);tap(KEY_B);tap(KEY_DOWN);tap(KEY_RIGHT);tap(KEY_UP);tap(KEY_V)
	check(d.stage=="ready" and d.layout.course==4 and not d.racers[0].ready,"custom courses own independent two-player races")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_V);check(d.stage=="done","original course retains the finished match")
	click_book(d.REMATCH.get_center());check(d.stage=="ready" and d.racers[0].finish<0. and d.racers[1].finish<0. and d.racers[1].pos.y<d.racers[0].pos.y,"both paddlers start afresh on rematch")
	g.hush();g.writer.poll(true);await create_timer(.21).timeout;cleanup();await create_timer(.21).timeout
	print("DUCK_DUET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
