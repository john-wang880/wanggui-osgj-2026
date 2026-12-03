extends "res://tests/west_pointer_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("sill-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走")
	point_world(Vector2(340,368));check(g.screen=="home_window","the visible cord draws the player up to the river window")
	if g.screen=="home_window":
		var h=g.home_window
		tap(KEY_E);click_book(h.place(g,h.Site.WOMAN))
		check(not g.notes.has("sill_woman") and not g.notes.has("sill_float") and "木棂" in h.words,"both real subjects start occluded by near timber")
		mouse(Vector2(490,357),true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(Vector2(640,357),false)
		check(h.lean==0,"stepping away from the game releases the sill")
		mouse(Vector2(480,350),true);mouse(Vector2(360,350),false)
		click_book(h.place(g,h.Site.WOMAN));check(g.notes.has("sill_woman") and not g.notes.has("sill_float"),"recognise only the person actually seen")
		await capture("窗格旁认出西渡的沈娘")
		for i in 5:tap(KEY_RIGHT)
		tap(KEY_E);check("倒影" in h.words and not g.notes.has("sill_float"),"a gold reflection is not the floating lamp")
		tap(KEY_LEFT);tap(KEY_E)
		check(g.notes.has("sill_float") and not g.world.identified and not g.world.lamp,"recognise a board without identifying or recovering the lamp")
		await capture("隔窗看见桩边的木托")
		click_book(h.EXIT.get_center());tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		use("exit");approach("boatwoman");tap(KEY_E)
		var subject:int=g.menu_items().find("问起窗里瞧见的西渡")
		check(subject>=0,"the remembered view unlocks a question")
		if subject>=0:
			for i in subject:tap(KEY_S)
			var panel:Rect2=g.Conversation.box(g,g.Conversation.partner(g))
			click_book(g.Conversation.row_box(panel,subject-g.Conversation.first_row(g)).get_center())
		check(str(g.lines).contains("木托贴着低阶"),"the west ferrier follows up on the actual sighting");finish_talk()
		choose_at("rack","拿起借用台上的长钩");use("lamp")
		check(g.screen=="landing_lamp","the actual low steps can be reached after seeing the clue")
		if g.screen=="landing_lamp":
			var base:Vector2=g.renderer.EDDY_FLOAT
			var twig:Vector2=g.renderer.lamp_part(0,0,base);var ring:Vector2=g.renderer.lamp_part(2,0,base)
			mouse(twig,true);mouse(twig+Vector2(-221,4),false);g._process(.7)
			mouse(ring,true);mouse(ring+Vector2(-483,36),false);g._process(1.2);tap(KEY_ESCAPE)
			check(g.world.lamp,"the physical object is now out of the water")
			use("home");use("home_window");h=g.home_window
			tap(KEY_RIGHT);tap(KEY_E)
			check(g.screen=="home_window" and "已经捞上岸" in h.words and g.notes.count("sill_float")==1,"a return visit shows empty water and keeps the real memory")
	g.writer.poll(true);g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	for arg in args:
		if not arg.begins_with("away="):continue
		chapter_file=dest.path_join("before-rescue-%d.cfg"%Time.get_ticks_usec())
		check(DirAccess.copy_absolute(arg.trim_prefix("away="),chapter_file)==OK,"read an older paper-mill save")
		spawn();row("续上次的脚步");choose_at("mill_exit","沿窄阶回后巷");use("gateback")
		if g.room=="alley":use("gateback")
		use("home");use("home_window");tap(KEY_LEFT);tap(KEY_E)
		check(g.home_window.words.contains("埠头上空着") and not g.notes.has("sill_woman"),"after the ferry has left for the mill the quay cannot yield a sighting")
		g.writer.poll(true);g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("HOME_WINDOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
