extends "res://tests/pear_fold_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("hairpin-%d.cfg"%Time.get_ticks_usec())
	await carry_home()
	if not failures.is_empty():quit(1);return
	var note:String=g.wayslip.prints.pear.NOTE
	tap(KEY_T)
	for i in 600:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.room=="home" and g.talk_fold=="fold:pear" and not g.world.has("pear_hairpin"),"present the flowers to Ma")
	await frame("ask")
	tap(KEY_F)
	check(g.screen=="talk" and g.lines[0].contains("指缝") and g.world.get("pear_hairpin",false),"the third flower")
	await frame("reply")
	tap(KEY_E)
	await frame("second")
	finish_talk()
	await reenter();g.set_process(false)
	walk_time(.45)
	select_note(note)
	check(g.current_note()==note and g.folded_note==note and g.Notebook.text_for(g,note).contains("鬓边"),"Ma's answer remains after loading")
	check(not g.journal_leaf.can_ask(g,note) and g.Notebook.source_for(g,note)=="娘告诉我的","an answered page no longer offers another trip")
	await frame("new")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_HAIRPIN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
