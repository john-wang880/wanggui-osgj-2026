extends "res://tests/wayside_slip_route.gd"

func line_up(r) -> void:
	for i in 600:
		if r.mode!=r.APPROACH: break
		walk_time(.025)
	check(r.mode==r.READY and g.hero.distance_to(r.place(0))<=26. and r.time==0.,"reach the start on foot "+str(g.hero)+" "+g.notice)
	settle()

func leg(r,mouse_only:bool,hurry:bool) -> void:
	var n:int=r.goal
	if mouse_only:click_book(r.Paint.marker(g,r))
	else:tap(KEY_SPACE)
	for i in 260:
		if r.mode==r.SCORE or r.goal!=n:return
		walk_time(.025)
		if r.goal!=n:return
		if hurry and r.rising(g):
			if mouse_only:click_book(r.ACTION.get_center())
			else:tap(KEY_SPACE)
			check(r.boosted==n,"one gust for the stone")
			if n==2:await capture("gust" if r.course=="west" else "east-gust")
		if n==2 and i==15:await capture("bridge" if r.course=="west" else "east-bridge")
	check(false,"stuck on leg "+str(n)+" at "+str(g.hero)+" "+g.notice)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("egret-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	choose_at("mother","请娘画一张去西渡的路笺")
	use("exit")
	var r=g.egret_run
	var s=g.wayslip
	tap(KEY_L)
	check(g.screen=="wayside_look" and not r.active(),"incomplete slip keeps the compare control")
	tap(KEY_ESCAPE)
	tap(KEY_L)
	point_out(0)
	walk(Vector2(463,694))
	settle()
	tap(KEY_L)
	point_out(1)
	walk(Vector2(500,722))
	settle()
	tap(KEY_L)
	point_out(2)
	await capture("offer")
	tap(KEY_L)
	line_up(r)
	if not failures.is_empty():quit(1);return
	await capture("ready")
	key(KEY_W,true)
	walk_time(.125)
	key(KEY_W,false)
	check(r.time>0 and r.mode==r.RUN,"manual start")
	var before:Vector2=g.hero
	var start:float=r.time
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	walk_time(.5)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(.4)
	check(g.hero==before and r.time==start,"focus loss and return wait for player")
	tap(KEY_SPACE)
	walk_time(10.5)
	for i in 5:
		if r.mode==r.SCORE:break
		await leg(r,false,false)
		if not failures.is_empty():break
	check(r.mode==r.SCORE and not g.notes.has("ran_with_egret") and r.best(g)>r.limit(),"late finish without the win")
	if not failures.is_empty():quit(1);return
	tap(KEY_SPACE)
	check(r.mode==r.SCORE,"a final gust cannot dismiss the result")
	await capture("late")
	tap(KEY_R)
	line_up(r)
	for i in 5:
		await leg(r,false,true)
		if not failures.is_empty():break
	check(r.mode==r.SCORE and r.record and r.best(g)<=r.limit() and g.notes.count("ran_with_egret")==1,"a quicker return earns one note "+str(r.time))
	await capture("won")
	var west:float=r.best(g)
	tap(KEY_E)
	check(g.room=="street" and g.screen=="walk" and not r.active(),"still at the doorstep")
	await reenter()
	r=g.egret_run
	s=g.wayslip
	check(g.world.get("egret_run_west",0.)==west and not r.active(),"only the record is saved")
	tap(KEY_L)
	line_up(r)
	tap(KEY_SPACE)
	walk_time(.20)
	tap(KEY_SPACE)
	tap(KEY_SPACE)
	check(r.breathing>0. and r.boosted!=r.goal,"repeated presses cannot claim a gust early")
	tap(KEY_ESCAPE)
	check(not r.active() and g.world.get("egret_run_west",0.)==west,"quitting mid-run keeps the best finish")
	s.take(g,"east")
	g.world.wayside_slips.east=3
	click_book(s.COMPARE.get_center()+s.paper_offset(g))
	check(r.mode==r.APPROACH and r.course=="east","click into the return from the tea shop")
	walk_time(.35)
	click_book(r.EXIT.get_center())
	check(not r.active() and not g.scene_walk.destination.is_finite(),"leave during the approach")
	tap(KEY_L)
	line_up(r)
	if failures.is_empty():
		for i in 4:
			await leg(r,true,true)
			if not failures.is_empty():break
		check(r.mode==r.SCORE and g.notes.count("ran_with_egret")==1 and r.time<=r.limit(),"the other way entirely with a mouse "+str(r.time))
		await capture("east")
		click_book(r.LEAVE.get_center())
		check(not r.active() and g.world.get("egret_run_west",0.)==west and g.world.get("egret_run_east",0.)>0,"independent times")
	var east:float=r.time
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("EGRET_RUN ",JSON.stringify({"passed":failures.is_empty(),"west":west,"east":east,"errors":failures}))
	quit(0 if failures.is_empty() else 1)
