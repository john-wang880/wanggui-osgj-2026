extends "res://tests/bank_label_route.gd"

func detail(lens,id:String)->int:
	for i in lens.points.size():
		if lens.points[i].id==id:return i
	return -1

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("blossoms-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var lens=g.glance
	var dip=g.wayslip.prints.pear
	var thread=lens.thread
	walk(Vector2(693,518));settle();tap(KEY_X)
	var rail:=detail(lens,"bridge")
	var jar:=detail(lens,dip.JAR)
	check(rail>=0 and jar>=0 and thread.links.has(rail),"both ends visible from the bridge")
	if not failures.is_empty():print(lens.points);quit(1);return
	var feet:Vector2=g.hero
	var notes:Array=g.notes.duplicate()
	lift_at(lens.points[rail].at)
	await frame("bridge")
	click_book(lens.link_button().get_center())
	check(thread.origin==rail and not thread.found and not lens.reading_card().has_point(lens.points[jar].at),"the question leaves the answer in view")
	await frame("hint")
	click_book(Vector2(480,85))
	check(not thread.found and thread.missed,"no shortcut on a stray look")
	click_book(lens.points[jar].at)
	check(thread.found and lens.inspected==jar and g.hero==feet and notes==g.notes,"only look")
	await frame("line")
	click_book(lens.walk_button().get_center());arrive();walk_time(.3)
	check(g.screen=="pear_bank" and dip.active and notes==g.notes,"first visit without a drawing")
	await frame("there")
	tap(KEY_ESCAPE)
	g.world["pear_hairpin"]=true
	tap(KEY_X)
	jar=detail(lens,dip.JAR)
	check(jar>=0 and lens.points[jar].words.contains("娘鬓边"),"the memory changes on the street")
	tap(KEY_ESCAPE)
	g.enter("street",Vector2(1057,518),1);settle();tap(KEY_X)
	rail=detail(lens,"bridge")
	check(detail(lens,dip.JAR)<0 and (rail<0 or not thread.links.has(rail)),"no question when the west bank is out of view")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_GLANCE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
