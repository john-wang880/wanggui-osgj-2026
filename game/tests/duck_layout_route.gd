extends "res://tests/duck_shadow_route.gd"

func steer_to_gate(n:int)->void:
	var toy=g.duck_course;var gate:Vector2=toy.layout.center(n)
	for i in 400:
		if toy.gates>n:return
		if toy.pos.x>=gate.x-21. and i%7==0:
			var gap:float=gate.y-toy.pos.y
			var impulse:=clampf(gap*.88-toy.speed.y,-100,100)
			if absf(impulse)>14 and absf(gap)>12:drag_piece(toy.pos,toy.pos+Vector2(0,impulse))
		drift(.1)
	check(false,"reach the moving gate %s with duck at %s"%[gate,toy.pos])

func layout_keys(r:int,b:int)->void:
	tap(KEY_B);tap(KEY_LEFT);tap(KEY_UP);tap(KEY_UP)
	for i in r:tap(KEY_DOWN)
	tap(KEY_RIGHT);tap(KEY_UP);tap(KEY_UP)
	for i in b:tap(KEY_DOWN)

func dock_course()->void:
	steer_to_gate(0);steer_to_gate(1)
	lodge(g.duck_course.BERTH.x-2.);to_berth()

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("move-gates-%d.cfg"%Time.get_ticks_usec())
	if args.size()>1 and args[1].ends_with(".cfg"):
		check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"copy a v0.9.92 save with a real fastest run")
		spawn();tap(KEY_ENTER);menu_board()
	else:
		spawn();tap(KEY_ENTER);use("exit");point_world(g.duck_course.WORLD_DUCK.get_center());tap(KEY_SPACE);red(0.);blue_and_home()
	var toy=g.duck_course;var lay=toy.layout
	var classic:Dictionary=g.world.duck_fastest.duplicate(true);var old_strokes:int=g.world.duck_best
	check(lay.course==lay.ORIGINAL and toy.mode in ["tied","home"],"the original waterway keeps its old records")
	click_book(lay.EDIT.get_center())
	var cloth:Vector2=lay.center(0)+Vector2(8,-66)
	mouse(cloth,true);lift_at(cloth+Vector2(0,100));g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(cloth+Vector2(0,100),false);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(lay.draft==lay.ORIGINAL and not lay.dragging,"an interrupted pull returns the pennant to its mooring")
	drag_piece(cloth,cloth+Vector2(0,107))
	var blue:Vector2=lay.center(1)+Vector2(10,-66)
	drag_piece(blue,blue-Vector2(0,58))
	check(lay.draft==4 and lay.center(0).y==275 and lay.center(1).y==275,"pull each real pennant to make a straight pair of gates")
	await capture("把红蓝两道苇门都系到水心")
	click_book(lay.CANCEL.get_center());check(lay.course==lay.ORIGINAL,"back out of a draft without changing the saved waterway")
	layout_keys(1,1);click_book(lay.LAUNCH.get_center())
	check(toy.mode=="running" and lay.course==4 and not toy.shadow.racing,"launch on the course just arranged")
	drift(9.);check(toy.gates==1 and toy.strokes==0,"moving the red opening into midstream lets the current carry the duck through without a stroke")
	tap(KEY_ESCAPE);await reenter();menu_board();toy=g.duck_course;lay=toy.layout
	check(lay.course==4 and toy.gates==1 and toy.shadow.recording,"after loading the same two physical gates are still in the water")
	steer_to_gate(1);lodge(toy.BERTH.x-2.);to_berth()
	check(g.world.has(lay.stat_key("duck_fastest")) and g.world.duck_fastest==classic and g.world.duck_best==old_strokes,"the straight course records a finish independently of the old course")
	await capture("水心直道用了几拨")
	for r in 3:
		for b in 3:
			var id:int=r*3+b
			if id in [4,lay.ORIGINAL]:continue
			layout_keys(r,b);tap(KEY_E);dock_course()
			check(toy.mode=="home" and g.world.has(lay.stat_key("duck_fastest",id)),"play both physical gates and dock on arrangement "+str(id))
	layout_keys(0,2);click_book(lay.CHASE.get_center())
	check(lay.course==lay.ORIGINAL and toy.shadow.racing and g.world.duck_fastest==classic,"return to the old placement and race that exact old water shadow")
	await capture("换回远岸红门追原来的水影")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("DUCK_LAYOUT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"arrangements":9}));quit(0 if failures.is_empty() else 1)
