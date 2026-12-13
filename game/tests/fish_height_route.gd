extends "res://tests/quay_creel_route.gd"

func bring_home()->void:
	sit()
	await bring_in()
	tap(KEY_ESCAPE);tap(KEY_TAB)
	check(g.current_note()=="quay_carp" and not g.journal_leaf.can_ask(g,g.current_note()),"wait for a print before asking")
	tap(KEY_TAB);use("fishing_rod")
	tap(KEY_B)
	var page=g.fishing.print_page
	hold(page.point(0),true);hold(page.point(35),false)
	tap(KEY_B);tap(KEY_R);tap(KEY_ESCAPE);tap(KEY_TAB)
	check(g.journal_leaf.can_ask(g,"quay_carp"),"carry the picture after release")
	await frame("ask")
	tap(KEY_T)
	for i in 650:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.room=="home" and g.talk_fold=="fold:height" and not g.world.has("fish_height"),"reach Ma without skipping the question")
	await frame("door")
	tap(KEY_F)
	check(g.screen=="talk" and g.lines[0].contains("浅金尾") and g.world.get("fish_height",-1)==0,"remember the actual pattern")
	await frame("reply")
	tap(KEY_E)
	await frame("height")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("height-%d.cfg"%Time.get_ticks_usec())
	await bring_home()
	finish_talk()
	await reenter();g.set_process(false);walk_time(.45)
	tap(KEY_TAB);tap(KEY_J)
	check(g.current_note()=="quay_carp" and g.Notebook.text_for(g,g.current_note()).contains("门框") and g.Notebook.source_for(g,"quay_carp")=="娘告诉我的","keep the story with the print")
	check(not g.journal_leaf.can_ask(g,"quay_carp") and not g.world.has("quay_carp_basket"),"no duplicate errand or fish")
	await frame("fold")
	tap(KEY_V)
	check(g.fishing.print_page.active,"can still read the picture")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("FISH_HEIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
