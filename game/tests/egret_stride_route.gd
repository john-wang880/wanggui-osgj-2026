extends "res://tests/egret_run_route.gd"

func prepare(route:String) -> void:
	var r=g.egret_run
	if r.active():r.close(g)
	g.wayslip.take(g,route)
	g.world.wayside_slips[route]=3
	g.enter("street",r.STONES[r.COURSES[route][0]],0)
	r.open(g)
	settle()

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stride-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	var r=g.egret_run
	prepare("west")
	await capture("ready")
	var tag:Vector2=r.Paint.name_box(g,r).get_center()
	mouse(tag,true)
	walk_time(.125)
	check(r.rising(g) and r.following(),"take off by gripping the place name")
	await capture("ready_to_fly")
	mouse(Vector2(35,160),false)
	check(r.boosted==1 and not r.following(),"release outside the label to catch the gust")
	walk_time(.75)
	check(r.goal==2 and not g.moving,"releasing early stops after the current leg")
	click_book(r.Paint.name_box(g,r).get_center())
	for i in 80:
		if r.rising(g):break
		walk_time(.025)
	check(r.goal==2 and r.rising(g),"reach the bridge gust from the tag")
	click_book(r.Paint.marker(g,r))
	check(r.boosted==2,"tap the glowing stone directly")
	prepare("west")
	key(KEY_SPACE,true)
	walk_time(.75)
	check(r.following() and r.goal>=2 and r.time>0.,"keep going past the first turn")
	await capture("bridge")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var time:float=r.time
	key(KEY_SPACE,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(.45)
	check(r.frozen and not r.following() and r.time==time and r.boosted==-1,"unfocus clears grip, never fires a free gust")
	tap(KEY_SPACE)
	for course in ["west","east"]:
		prepare(course)
		var mouse_only:bool=course=="east"
		if mouse_only:mouse(r.ACTION.get_center(),true)
		else:key(KEY_SPACE,true)
		for i in 620:
			walk_time(.025)
			if r.mode==r.SCORE:break
			if r.goal==3 and r.following() and r.rising(g):
				await capture(course+"-wind")
				if mouse_only:mouse(Vector2(922,337),false)
				else:key(KEY_SPACE,false)
				check(r.boosted==3,"green feather releases a gust on "+course)
				if mouse_only:mouse(r.ACTION.get_center(),true)
				else:key(KEY_SPACE,true)
		if mouse_only:mouse(r.ACTION.get_center(),false)
		else:key(KEY_SPACE,false)
		check(r.mode==r.SCORE and not r.following() and r.boosted==3,"finish "+course+" without tapping each turn at "+str(g.hero)+" "+str(r.goal))
		await capture(course)
		if r.mode==r.SCORE:tap(KEY_E)
	check(g.notes.count("ran_with_egret")==1,"a single race memory")
	g.hush()
	g.writer.poll(true)
	await process_frame
	cleanup()
	await create_timer(.3).timeout
	print("EGRET_STRIDE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
