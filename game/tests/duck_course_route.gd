extends "res://tests/fog_ferry_route.gd"

func reach_gate(n:int)->void:
	for i in 410:
		if g.duck_course.gates>=n:return
		g._process(1./30.)
	check(false,"passed gate %d at %s with %d strokes"%[n,g.duck_course.pos,g.duck_course.strokes])

func lodge(x:float)->void:
	for i in 600:
		if g.duck_course.pos.x>=x-.02:return
		g._process(1./30.)
	check(false,"reach the visible float rope at x %s; duck at %s"%[x,g.duck_course.pos])

func to_berth()->void:
	var toy=g.duck_course
	for i in 8:
		if toy.mode=="home":return
		var dy:float=toy.BERTH.y-toy.pos.y
		if absf(dy)>25:drag_piece(toy.pos,toy.pos+Vector2(0,clampf(dy*.68,-102,102)))
		drift(.95)
	check(toy.mode=="home","enter the right bank inlet between its two boards")

func menu_board()->void:
	approach("rack");tap(KEY_E)
	var option:="接着拨水里的木鸭" if g.world.has("duck_current") else "用长钩拨木鸭过苇门"
	pick(option)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("duck-cove-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");var toy=g.duck_course
	point_world(toy.WORLD_DUCK.get_center())
	check(g.screen=="duck_course" and g.world.hook and g.active=="hook" and toy.mode=="tied","walk from the first doorstep to the actual painted duck and borrow the boat hook")
	var start:Vector2=toy.pos;drift(2.)
	check(toy.pos==start,"the shore cord holds a tied duck")
	click_book(toy.pos);drag_piece(Vector2(650,111),Vector2(711,155));drift(9.)
	check(toy.strokes==0 and toy.gates==0 and absf(toy.pos.x-(toy.GATES[0].x-19))<.1,"the current alone moves the duck up to the solid cord; swiping open water does not count")
	mouse(toy.pos,true);lift_at(toy.pos+Vector2(0,-77));g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var held:Vector2=toy.pos;drift(2.);mouse(held+Vector2(0,-80),false)
	check(toy.pos==held and toy.hand=="" and toy.strokes==0,"focus loss cancels the stroke and stops the current")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);drag_piece(toy.pos,toy.pos+Vector2(2,-94));reach_gate(1)
	check(toy.strokes==1 and not g.notes.has("duck_gates"),"one upstream nudge puts the duck through only the red gate")
	drift(.35);var stopped:Vector2=toy.pos;var vel:Vector2=toy.speed
	tap(KEY_ESCAPE);check(toy.world_box(g).get_center().x>550 and g.scene_walk.target_at(g,toy.world_box(g).get_center())=="rack","the actual duck waits on the water after the child leaves mid-course")
	await reenter();menu_board();toy=g.duck_course
	check(toy.pos.distance_to(stopped)<1. and toy.speed.distance_to(vel)<1. and toy.gates==1 and toy.strokes==1,"resume with the same gate, position, momentum and stroke count")
	lodge(toy.GATES[1].x-19.);tap(KEY_DOWN);key(KEY_SPACE,true);drift(.92);key(KEY_SPACE,false)
	reach_gate(2);await capture("蓝布门前的木鸭借竿劲滑过水面")
	lodge(toy.BERTH.x-2.);check(toy.mode=="running","touching the bank away from the inlet cannot finish")
	to_berth()
	var record:int=g.world.get("duck_best",-1)
	check(record==toy.strokes and record>=3 and g.notes.count("duck_gates")==1 and not g.world.lamp,"cross both gates and dock this actual toy without collecting the story lamp")
	await capture("木鸭进了埠口，岸边记下这一趟的拨数")
	tap(KEY_R);tap(KEY_E);lodge(toy.GATES[0].x-19.);tap(KEY_UP);key(KEY_SPACE,true);drift(.63);key(KEY_SPACE,false);reach_gate(1)
	lodge(toy.GATES[1].x-19.);drag_piece(toy.pos,toy.pos+Vector2(4,123));reach_gate(2);lodge(toy.BERTH.x-2.);to_berth()
	check(g.notes.count("duck_gates")==1 and int(g.world.duck_best)==mini(record,toy.strokes),"replaying the course keeps the actual better result")
	click_book(toy.TO_LAMP.get_center());arrive()
	check(g.screen=="landing_lamp" and g.landing.method=="hook" and not g.world.lamp,"the return option walks to the real low step with the actual borrowed hook")
	tap(KEY_E);drift(.7);tap(KEY_A);tap(KEY_E);drift(1.1);read_lamp_dent()
	check(g.world.identified,"continue into the existing main-story evidence from the same shore")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("DUCK_COURSE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
