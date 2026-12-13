extends "res://tests/mothers_hand_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for start in ["left","right","old"]:
		chapter_file=dest.path_join("together-"+start+"-%d.cfg"%Time.get_ticks_usec())
		spawn();tap(KEY_ENTER)
		approach("mother");tap(KEY_U);use("exit");walk_time(.35)
		tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
		for i in 600:
			g._physics_process(1./60.);g._process(1./60.)
			if g.scene_walk.pin_id=="":break
		tap(KEY_E);walk_time(.35)
		use("swatch_table")
		var s=g.swatch.thread
		tap(KEY_U)
		check(g.screen=="swatch" and not s.paired,"can't stitch on the reverse")
		tap(KEY_E)
		check(s.beside(g),"at the table with mother")
		check(not s.PAIR.intersects(s.STITCH),"inviting Ma cannot add a stitch")
		if start=="old":
			for i in 5:tap(KEY_F)
			check(s.made(g) and not g.notes.has("paired_thread"),"solo bookmark still works")
			tap(KEY_U);tap(KEY_F);tap(KEY_T)
			check(s.paired and g.screen=="swatch","first thread is safe while the other is started")
			tap(KEY_ESCAPE)
			check(s.made(g) and not s.paired and not s.active(),"cancel without losing the old thread")
		click_book(s.PAIR.get_center())
		check(s.paired,"wait for the child to choose an end")
		if start=="left":
			await capture("start")
			mouse(s.point(g,0),true);mouse(s.point(g,1),false)
			check(s.count==2 and not s.made(g),"both needles stop before the middle flower")
			await capture("near")
			mouse(s.point(g,1),true);mouse(s.point(g,2),false)
		elif start=="right":
			mouse(s.point(g,4),true);mouse(s.point(g,2),false)
		else:
			for i in 3:tap(KEY_F)
		check(s.made(g) and g.notes.has("paired_thread") and not s.active(),"tied together")
		if start!="old":await capture(start)
		tap(KEY_T)
		check(g.screen=="walk" and g.guide_target=="home" and g.mother_walk.hand.joined(g),"go home together")
		await reenter()
		check(g.notes.has("paired_thread") and g.world.get("thread_right")==(start=="right"),"knot and which way the gold went survive a save")
		g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.4).timeout
		if not failures.is_empty():break
	print("PAIRED_THREAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
