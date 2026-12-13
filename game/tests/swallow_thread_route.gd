extends "res://tests/lamplight_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for mode in ["left","right","keys"]:
		chapter_file=dest.path_join(mode+"-%d.cfg"%Time.get_ticks_usec())
		spawn();tap(KEY_ENTER);use("exit");use("south_w")
		use("swatch_table")
		var thread=g.swatch.thread
		tap(KEY_F);tap(KEY_T)
		check(g.screen=="swatch" and not thread.active() and not thread.made(g),"no thread on the reverse")
		tap(KEY_E)
		var a:Vector2=thread.point(g,0)
		var b:Vector2=thread.point(g,4)
		if mode=="left":
			await capture("eyes")
			mouse(a,true);move_ring(a-Vector2(0,122));move_ring(b-Vector2(0,122));mouse(b,false)
			check(thread.count==1 and not thread.made(g),"detouring around the flowers cannot sew them")
			tap(KEY_ESCAPE)
			check(g.screen=="swatch" and not thread.active(),"unpick an unfinished thread")
			mouse(a,true);move_ring(thread.point(g,2))
			check(thread.count==3,"cross several stitches in one event")
			await capture("half")
			g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
			check(not thread.held and not thread.made(g),"lost focus with thread partway across")
			mouse(thread.point(g,2),true);mouse(b,false)
		elif mode=="right":
			mouse(b,true);mouse(a,false)
		else:
			for i in 5:tap(KEY_F)
		check(thread.made(g) and g.notes.has("cloth_swatch") and not g.notes.has("cloth_vine"),"finished from "+mode+" without solving Xiao Man's rack")
		if mode=="left":
			await capture("stitched")
			click_book(thread.STITCH.get_center())
		else:tap(KEY_T)
		check(g.room=="market" and g.screen=="walk" and g.guide_target=="home" and g.show_minimap,"home pin, no teleport")
		if mode=="left":await capture("home")
		g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
		spawn();tap(KEY_ENTER)
		check(g.room=="market" and g.swatch.thread.made(g) and g.guide_target=="home","take the stitched pair into the save")
		g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
		if not failures.is_empty():break
	print("SWALLOW_THREAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
