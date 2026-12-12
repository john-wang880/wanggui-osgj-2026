extends "res://tests/glance_landmarks_route.gd"

func point(id: String) -> Vector2:
	for p in g.glance.points:
		if p.id == id: return p.at
	check(false,"no visible detail "+id)
	return Vector2.ZERO

func check_view() -> int:
	var lens = g.glance
	var t = lens.thread
	var n := 0
	for i in t.links:
		lens.aim(lens.points[i].at)
		tap(KEY_SPACE)
		check(t.origin == i,"link starts at "+lens.points[i].id)
		for j in t.links[i].ends:
			check(not lens.reading_card().has_point(lens.points[j].at), "visible answer "+g.room+"/"+lens.points[j].id)
			check(not lens.LEAVE.has_point(lens.points[j].at), "answer clear of close control")
			check(g.renderer.page_rows(t.links[i].line,377,16).size()<=2,"short discovery")
			n+=1
		tap(KEY_ESCAPE)
		check(g.screen=="scene_glance" and t.origin<0,"put just the thread away")
	return n

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("thread-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g._process(.65)
	tap(KEY_X)
	var lens=g.glance
	var t=lens.thread
	var start: Vector2=g.hero
	var before: Array = g.notes.duplicate()
	check(lens.points[lens.inspected].id=="mother","home centers on Ma")
	await capture("look")
	lift_at(Vector2(116,302))
	check(lens.nearest()<0 and lens.points[lens.inspected].id=="mother","keep an identifiable anchor across empty space")
	await capture("apart")
	click_book(lens.link_button().get_center())
	check(t.origin>=0 and lens.points[t.origin].id=="mother","use the pointer to follow her gaze")
	await capture("hint")
	click_book(point(g.stub.ID))
	check(t.missed and not t.found and g.screen=="scene_glance","no remote pickup on a miss")
	await capture("miss")
	click_book(point("chair"))
	check(t.found and lens.points[lens.inspected].id=="chair","see the empty place")
	await capture("chair")
	lift_at(point("mother"))
	check(lens.points[lens.inspected].id=="chair","choice holds until released")
	tap(KEY_SPACE)
	check(lens.points[t.origin].id=="chair","second step begins at the chopsticks")
	cycle_to("rice_bench")
	await capture("line")
	tap(KEY_E)
	check(t.found and g.hero==start and g.notes==before and g.Map.Supper.where(g.world)=="bench","no movement or evidence for looking")
	await capture("bowl")
	tap(KEY_E)
	check(g.screen=="walk" and g.scene_walk.spot_id=="rice_bench","go to the bowl by choice")
	arrive()
	check(g.Map.Supper.where(g.world)=="hand","only an actual walk can lift the bowl")
	tap(KEY_X)
	cycle_to("chair")
	tap(KEY_SPACE)
	check(t.origin<0,"no clue for a bowl already carried")
	tap(KEY_ESCAPE)
	visit("home",g.Map.SPAWN.home)
	cycle_to(g.stub.ID)
	tap(KEY_SPACE)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(g.screen=="walk" and t.origin<0 and not g.world.get("home_stub",false),"focus loss releases the thread")
	var links := 0
	for room in g.Map.NAMES:
		visit(room,g.Map.SPAWN[room])
		links += check_view()
		tap(KEY_X)
	check(links>=6,"usable links across the opening room views")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("GLANCE_THREAD ",JSON.stringify({"errors":failures,"links":links,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
