extends "res://tests/fog_ferry_route.gd"

func show_ma()->void:
	question_at("boatwoman","把窗前画的那一角指给沈娘看")
	check(g.screen=="sill_sheet" and g.window_study.origin=="boatwoman","open the actual drawings at the living ferrier")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("study-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("home_window");var s=g.window_study;var h=g.home_window
	click_book(s.ENTRY.get_center());click_book(h.place(g,h.Site.FLOAT));tap(KEY_E)
	check(g.screen=="sill_sheet" and s.owns(g) and s.faces(g)[0].marks.is_empty(),"timber in front of the lamp leaves it out of the drawing")
	check(not g.notes.has("sill_float"),"drawing a view grants no evidence on its own")
	tap(KEY_ESCAPE);tap(KEY_RIGHT);tap(KEY_N);click_book(h.place(g,h.Site.GLINT));tap(KEY_E)
	check(s.faces(g)[0].marks.has(h.Site.GLINT),"the first side can hold the real reflection")
	tap(KEY_TAB);tap(KEY_R);click_book(h.place(g,h.Site.FLOAT));tap(KEY_E)
	check(s.faces(g)[1].marks.has(h.Site.FLOAT) and s.faces(g)[0].marks.has(h.Site.GLINT),"different compositions stay on two independent sides")
	var stored:Dictionary=s.faces(g)[1].duplicate(true)
	await capture("从窗格旁描下木托，纸上保留原来的取景")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();s=g.window_study;h=g.home_window
	check(g.carried_items().has(s.ITEM) and s.faces(g)[1]==stored,"the actual composition and water phase survive a title reload")
	equip(s.ITEM);check(g.screen=="sill_sheet" and s.side==1,"unfold the physical paper from the bag")
	tap(KEY_ESCAPE);if g.screen=="bag":tap(KEY_Q)
	use("exit");show_ma()
	click_book(s.SHEET.position+Vector2(13,13));check(g.screen=="sill_sheet" and s.words!="" and not g.world.get("landing_branch_free",false),"pointing at the wrong part of a good drawing does not release the branch")
	tap(KEY_TAB);var face:Dictionary=s.faces(g)[s.side];click_book(s.picture_point(face,face.marks[h.Site.GLINT]))
	check(g.speaker=="沈娘" and g.lines[0].contains("倒影") and not g.world.get("landing_branch_free",false),"the reflected window yields a distinct answer without changing the water")
	finish_talk();show_ma();tap(KEY_TAB);face=s.faces(g)[s.side];click_book(s.picture_point(face,face.marks[h.Site.FLOAT]))
	check(g.world.get("landing_branch_free",false) and not g.world.lamp and g.notes.has("sill_study_witness"),"the ferrier clears the twig only when shown the actual floating tray")
	finish_talk();await reenter();check(g.world.get("landing_branch_free",false) and not g.world.lamp and g.notes.count("sill_study_witness")==1,"the branch stays clear at the real landing")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("WINDOW_STUDY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
