extends "res://tests/door_request_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	hear_request();tap(KEY_F);arrive()
	var d=g.door_wedge
	var slip=d.slip
	tap(KEY_P)
	check(not g.wayslip.has_paper(g) and not slip.offered(g,d),"empty hands until the door stays open")
	for n in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_RIGHT);tap(KEY_E)
	for n in 145:
		g._process(.016)
		if d.seated:break
	check(slip.offered(g,d) and slip.moving(d),"the new west route arrives with the door secured")
	flow(.33)
	await capture("coming")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var age:float=slip.age;flow(1.25)
	check(slip.age==age,"the note stops while the game has no focus")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);flow(.9)
	await capture("choice")
	tap(KEY_ESCAPE)
	check(not g.wayslip.has_paper(g) and g.world.has("door_wedge_gap"),"walking away does not take the note")
	approach("exit");tap(KEY_R)
	check(slip.offered(g,d) and not slip.moving(d),"the sketch waits by the threshold")
	click_book(slip.pose()*Vector2(-72,26));g._process(.4)
	check(g.screen=="walk" and g.wayslip.route(g)=="west" and g.wayslip.opened(g),"touching the paper takes the real slip")
	check(g.wayslip.current(g)==0 and g.world.door_wedge_gap>=g.threshold.STRIDE,"still at the first drawing with the same gap")
	await capture("taken")
	approach("exit");tap(KEY_R)
	check(not slip.offered(g,d),"no duplicate")
	g.hush();g.writer.poll(true);cleanup();await process_frame
	hear_request();tap(KEY_F);arrive()
	for n in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_RIGHT);tap(KEY_E);flow(2.3)
	tap(KEY_P)
	check(g.wayslip.route(g)=="west","P also takes the sketch")
	g.wayslip.take(g,"east");approach("exit");tap(KEY_R);tap(KEY_P)
	check(not g.door_wedge.slip.offered(g,g.door_wedge) and g.wayslip.route(g)=="east","do not replace a route already in hand")
	g.hush();g.writer.poll(true);cleanup();await process_frame
	await create_timer(.4).timeout
	print("DOOR_SLIP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
