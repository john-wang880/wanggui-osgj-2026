extends "res://tests/skiff_bend_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("father-call-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("循纸屑到旧纸坊")
	warn(3)
	click_book(Vector2(488,317))
	glide(16.)
	tap(KEY_E)
	glide(.5)
	var reply=g.greeting.reply
	var origin:Vector2=g.hero
	check(g.room=="mill" and g.greeting.speaker=="father" and reply.actions(g)==["found","wait"],"Dad sees us from the top of the ladder")
	await capture("here")
	tap(KEY_Y)
	glide(9.)
	check(reply.opened and g.hero==origin and not g.notes.has("mill_meet"),"no timer or progress while choosing")
	await capture("answer")
	tap(KEY_1)
	check(g.scene_walk.reply_action=="found" and not g.world.get("met_father",false),"answer starts a walk")
	key(KEY_D,true);g._physics_process(.035);key(KEY_D,false)
	check(not g.scene_walk.destination.is_finite() and not g.notes.has("mill_meet"),"turning away before reaching him does not count")
	tap(KEY_Y)
	check(reply.opened,"can call back after an interruption")
	click_book(reply.row(g,0).get_center())
	arrive()
	check(g.speaker=="陈和" and g.world.get("met_father",false) and g.notes.count("mill_meet")==1 and str(g.lines).contains("木梯"),"reach Dad on foot and hear why he cannot follow us down")
	await capture("embrace")
	finish_talk()
	tap(KEY_Y)
	check(not reply.opened and g.greeting.speaker=="","greeting does not repeat after the reunion")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.38).timeout
	# The two home records are separate. Neither one is awarded here.
	for kind in ["bowl","sun","wait"]:
		chapter_file=dest.path_join(kind+"-%d.cfg"%Time.get_ticks_usec())
		spawn();tap(KEY_ENTER)
		if kind!="wait":g.fact("rice_saved")
		if kind=="sun":g.fact("bowl_by_window")
		g.enter("mill",Vector2(487,524),2)
		glide(.4)
		reply=g.greeting.reply
		check(g.greeting.speaker=="father","also visible from the narrow stairs")
		if kind=="sun":
			glide(8.1)
			check(g.greeting.speaker=="","a call can fade without blocking the path")
			tap(KEY_Y)
			await capture("supper")
		else:click_book(reply.say_box(g.renderer,g).get_center())
		tap(KEY_2 if kind=="wait" else KEY_1)
		arrive()
		var line:String={"bowl":"青碗","sun":"铜钉朝着窗","wait":"坐着就不疼了"}[kind]
		check(g.speaker=="陈和" and str(g.lines).contains(line) and g.notes.has("mill_meet"),"first meeting remembers "+kind)
		if kind=="sun":await capture("sun")
		g.hush();g.writer.poll(true);cleanup()
		await create_timer(.35).timeout
	print("MILL_REUNION ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
