extends "res://tests/bridge_listen_route.gd"

func still(name:String)->void:
	if not failures.is_empty() or not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name+".png"))==OK,"capture "+name)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("remember-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit")
	point_world(Vector2(650,512));point_world(Vector2(742,480));point_world(Vector2(742,480))
	var s=g.bridge_listen
	slide_to(s.POST.x);key(KEY_SPACE,true);beats(3.);key(KEY_SPACE,false)
	tap(KEY_ESCAPE);tap(KEY_TAB);g.set_process(false)
	var echo=g.journal_leaf.echo
	var before:Array=g.notes.duplicate()
	var beat:float=g.beat
	check(echo.entry(g) and g.current_note()=="two_knocks","remember a real pair")
	await still("pair")
	click_book(echo.LINE.get_center())
	check(echo.age>=0. and echo.beats==1,"first knock by mouse")
	beats(.15)
	await still("first")
	beats(.43)
	check(echo.beats==2,"the second knock follows, not a new street event")
	await still("second")
	tap(KEY_S)
	check(echo.age<0. and g.current_note()=="rail_pair","changing pages ends the first memory")
	tap(KEY_L);beats(.38)
	check(echo.beats==1,"a fresh first beat for the rail")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	beats(.4)
	check(echo.age<0. and echo.beats==1,"focus loss cannot continue the sound")
	tap(KEY_L);beats(2.5)
	check(echo.age<0. and echo.beats==2 and g.notes==before and is_equal_approx(g.beat,beat),"quiet when complete, no story or ambient clock changes")
	tap(KEY_H);tap(KEY_L)
	check(not echo.entry(g) and echo.age<0.,"do not play through a hint")
	tap(KEY_R);tap(KEY_L);tap(KEY_TAB)
	check(g.screen=="walk" and echo.age<0.,"close on a single beat")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("RAIL_JOURNAL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
