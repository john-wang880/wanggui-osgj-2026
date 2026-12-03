extends "res://tests/sample_stories_route.gd"

func highlight(name_:String)->void:
	var row:int=g.menu_items().find(name_)
	check(row>=0,"chapter available: "+name_)
	for i in row:tap(KEY_S)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("gallery-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段");highlight("给橘子挪个凳")
	await capture("水街选段画册")
	click(g.Samples.START.get_center())
	check(g.room=="street" and g.closest().get("id")=="perch","cat opens at the shelf with a mouse click on its cover action")
	choose_at("perch","蹲下给橘子挪地方");tap(KEY_ESCAPE);back_to_title()
	pick("水街片段");highlight("隔水应声");tap(KEY_E);tap(KEY_R)
	check(g.screen=="ferry_knock" and g.world.get("ferry_board_up",false),"the call starts beside a raised sign")
	tap(KEY_ESCAPE);back_to_title()
	pick("水街片段");highlight("钩住旧灯");click(g.Samples.START.get_center());tap(KEY_E)
	check(g.screen=="landing_lamp" and g.landing.method=="hook" and not g.world.lamp,"the hook sample starts close enough to play immediately")
	tap(KEY_ESCAPE);back_to_title()
	check(not FileAccess.file_exists(chapter_file) and g.known_save.is_empty(),"sample chapters share no main game progress")
	pick("水街片段");pick("回到标题")
	check(g.screen=="title","the final row returns to title")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("STORY_GALLERY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
