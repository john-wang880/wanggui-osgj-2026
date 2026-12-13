extends "res://tests/pear_dipper_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("current-%d.cfg"%Time.get_ticks_usec())
	start_west()
	if not failures.is_empty():quit(1);return
	tap(KEY_F)
	var dip=g.wayslip.prints.pear
	var water=dip.current
	var before:Array=g.notes.duplicate()
	tap(KEY_F)
	check(not water.active,"catch before sending them downstream")
	for pos in [313,708,486]:
		click_book(Vector2(pos,208))
		walk_time(3.55)
	walk_time(.67)
	await frame("scoop")
	click_book(dip.Current.LAUNCH.get_center())
	check(water.active and water.home==0,"float all three")
	walk_time(1.74)
	await frame("wait")
	click_book(Vector2(283,438))
	walk_time(.32)
	check(water.pulses.size()==1 and water.speed[0].length()>10.,"a ripple reaches the left flower")
	await frame("tap")
	var t:float=water.age
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);walk_time(1.4)
	check(is_equal_approx(t,water.age),"pause mid-wave")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(.9)
	for n in 19:
		if water.home==3:break
		if n%2:
			var i:int=water.nearest()
			if i>=0:click_book(water.project(water.flowers[i]))
		else:tap(KEY_SPACE)
		for j in 6:g._process(.144)
		if n==1:await frame("river")
		if n==4:await frame("bend")
	walk_time(3.21)
	check(water.home==3 and water.nearest()==-1 and dip.active,"all three reached the opening")
	check(g.notes==before,"no route progress from a memory")
	tap(KEY_SPACE)
	check(dip.active and water.home==3,"late stroke does not skip the ending")
	await frame("across")
	click_book(Vector2(480,505))
	check(dip.active and not water.active and dip.caught==0,"refill and reset")
	for pos in [313,708,486]:
		click_book(Vector2(pos,208))
		walk_time(3.55)
	tap(KEY_F)
	check(water.active and water.home==0,"keyboard launch starts a new memory")
	click_book(Vector2(654,100))
	check(water.pulses.is_empty(),"sky is not a touch target")
	for p in [Vector2(316,286),Vector2(595,286),Vector2(480,339)]:
		click_book(p)
		walk_time(.46)
	for i in 16:
		if water.home==3:break
		tap(KEY_SPACE);walk_time(.68)
	check(water.home==3,"recover after pushing into the banks")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	check(g.screen=="walk" and not dip.active,"release scene")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_CURRENT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
