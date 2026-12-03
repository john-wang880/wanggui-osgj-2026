extends "res://tests/west_pointer_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("wave-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");point_world(Vector2(340,368))
	check(g.screen=="home_window","open the home window from the title")
	if g.screen=="home_window":
		var h=g.home_window
		tap(KEY_R);check(not h.signalling,"cannot call to a blocked unidentified person")
		tap(KEY_LEFT);tap(KEY_E);click_book(h.WAVE.get_center())
		check(h.signalling and not g.world.get("landing_partner",false),"the ferrier looks back before she has a direction")
		await capture("阿澄在窗边扬起红帕")
		click_book(h.WAVE.get_center());check(not h.signalling and not g.world.get("landing_partner",false),"the player can put the cloth away")
		tap(KEY_R)
		for i in 4:tap(KEY_RIGHT)
		tap(KEY_E);check(h.signalling and not g.notes.has("sill_signal") and h.words.contains("等"),"pointing out a reflection cannot prepare a real net")
		tap(KEY_LEFT);click_book(h.place(g,h.Site.FLOAT));g._process(2)
		check(not h.signalling and g.world.get("landing_partner",false) and not g.world.lamp and not g.world.get("landing_in_net",false),"a good signal prepares the net without catching or recovering the float")
		check(g.Notebook.entry(g,"sill_signal")[3]=="scoop_post","the new entry leads to the real net post")
		await capture("沈娘转身把兜网放下水")
		tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		use("exit");use("scoop_post")
		check(g.screen=="landing_lamp" and g.landing.method=="scoop" and g.world.get("landing_partner",false),"the prepared rig waits at the dock across a save and restart")
		tap(KEY_E);g._process(.8);tap(KEY_D);tap(KEY_D);tap(KEY_E);g._process(.8)
		check(g.world.get("landing_in_net",false) and not g.world.lamp,"the player pushes the actual board into the hoop")
		tap(KEY_E);g._process(1.3)
		check(g.world.lamp and g.notes.has("dock_scoop") and g.notes.count("sill_signal")==1 and not g.world.has("landing_partner"),"two people haul the one lamp ashore")
		check(g.Notebook.entry(g,"sill_signal")[3]=="lamp","the notebook now points to the enduring low steps")
		tap(KEY_ESCAPE);use("home");use("home_window");tap(KEY_LEFT);tap(KEY_R)
		check(not g.home_window.signalling,"a recovered lamp cannot be signalled or caught a second time")
	g.writer.poll(true);g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("WINDOW_SIGNAL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
