extends "res://tests/lantern_study_route.gd"

func still(name_:String)->void:
	if not graphics or not failures.is_empty():return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name_+".png"))==OK,"capture "+name_)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	collect_lamp()
	g.set_process(false)
	var page=g.lamp_marks
	click_book(g.renderer.Study.SPOTS[0])
	await still("before")
	tap(KEY_E)
	g._process(.5)
	check(page.rolling() and page.focus==0 and page.tilt<.21,"a slow frame still sees the first turn")
	await still("tip")
	glide(Vector2(303,261))
	check(page.rolling() and page.focus==0,"accidental movement cannot select a mark through the metal")
	g._process(.08)
	await still("lift")
	g._process(.08)
	await still("under")
	g._process(.08)
	await still("hands")
	for i in 3:g._process(.08)
	check(not page.rolling() and page.turned and not g.world.identified,"turning alone does not identify the lantern")
	await still("rim")
	tap(KEY_ESCAPE)
	click_book(g.renderer.Study.SPOTS[0])
	click_book(page.Portrait.DOWN.get_center())
	check(page.rolling(),"tap the arrow")
	tap(KEY_RIGHT)
	check(not page.rolling() and page.focus==1,"a fast second action goes straight to the patch")
	tap(KEY_ESCAPE)
	click_book(g.renderer.Study.SPOTS[0])
	tap(KEY_ENTER)
	key(KEY_Z,true)
	check(not page.rolling() and page.crescent.active(),"tracing starts immediately")
	for i in 20:g._process(.06)
	key(KEY_Z,false)
	check(g.world.identified and g.world.get("lamp_tracing",[]).size()==7,"complete the crescent")
	await still("memory")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("LAMP_ROLL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
