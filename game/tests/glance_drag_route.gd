extends "res://tests/pear_glance_route.gd"

func touch_glance(at:Vector2,down:bool)->void:
	var e:=InputEventMouseButton.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down
	root.push_input(e,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("drag-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);settle();tap(KEY_X)
	var lens=g.glance
	var t=lens.thread
	var mother:Vector2=lens.points[detail(lens,"mother")].at
	var chair:Vector2=lens.points[detail(lens,"chair")].at
	var hero:Vector2=g.hero
	await frame("first")
	touch_glance(mother,true)
	lift_at(mother+Vector2(3,-2))
	check(t.grip>=0 and t.origin<0,"touch tolerance")
	lift_at(mother.lerp(chair,.4))
	check(t.origin>=0 and not t.found,"a question while dragging")
	await frame("pull")
	touch_glance(chair,false)
	check(t.found and t.grip<0 and g.hero==hero and g.notes==["night"],"resolve the actual release point without walking")
	await frame("chair")
	var bowl:Vector2=lens.points[detail(lens,"rice_bench")].at
	touch_glance(chair,true);lift_at(chair.lerp(bowl,.55));touch_glance(bowl,false)
	check(t.found and lens.points[t.origin].id=="chair" and lens.points[lens.inspected].id=="rice_bench" and g.hero==hero,"follow one object to the next")
	await frame("bowl")
	tap(KEY_ESCAPE)
	touch_glance(mother,true)
	touch_glance(Vector2(360,170),false)
	check(not t.found and t.missed and g.screen=="scene_glance","a fast miss leaves the question open")
	click_book(chair)
	check(t.found and t.grip<0,"can recover with one tap")
	tap(KEY_ESCAPE)
	touch_glance(mother,true)
	lift_at(Vector2(456,135))
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	touch_glance(chair,false)
	check(g.screen=="walk" and t.grip<0 and t.origin<0 and not g.scene_walk.destination.is_finite(),"blur cancels the thread")
	tap(KEY_X)
	touch_glance(mother,true);touch_glance(mother+Vector2(6,1),false)
	check(g.screen=="walk" and g.scene_walk.spot_id=="mother","tap to walk with small jitter")
	g.scene_walk.stop()
	g.enter("street",Vector2(695,518),1);settle();tap(KEY_X)
	var rail:Vector2=lens.points[detail(lens,"bridge")].at
	var jar:Vector2=lens.points[detail(lens,"pear_jar")].at
	touch_glance(rail,true);lift_at(jar);touch_glance(jar,false)
	check(t.found and lens.points[lens.inspected].id=="pear_jar" and not g.wayslip.prints.pear.active,"drag works on street too")
	await frame("flowers")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("GLANCE_DRAG ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
