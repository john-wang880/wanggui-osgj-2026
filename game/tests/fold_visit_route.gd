extends "res://tests/folded_witness_route.gd"

func arrive() -> void:
	for i in 700:
		if not g.scene_walk.destination.is_finite(): return
		g._physics_process(1.0/60)
		g._process(1.0/60)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ask-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	select_note("night")
	var ask: Vector2 = g.journal_leaf.Fold.ASK.position+Vector2(24,20)
	lift_at(ask)
	await capture("invite")
	click_book(ask)
	arrive()
	check(g.screen=="interact" and g.source=="mother" and g.talk_fold=="asktime" and not g.notes.has("departure"),"bring the first leaf to Ma and wait for the player's question")
	tap(KEY_F)
	finish_talk()
	check(g.notes.has("departure"),"ask Ma when he left")
	select_note("departure")
	await capture("fare")
	tap(KEY_T)
	ticks(8)
	check(g.scene_walk.spot_id=="exit" and g.folded_note=="departure","leave through the normal door")
	key(KEY_D,true)
	ticks(1)
	key(KEY_D,false)
	check(not g.scene_walk.destination.is_finite() and g.scene_walk.folded_visit=="" and g.folded_note=="departure","manual interruption keeps just the fold")
	select_note("departure")
	click_book(ask)
	for i in 400:
		if g.room=="street":break
		ticks(1)
	check(g.room=="street" and g.scene_walk.spot_id=="boatwoman","resume on the correct bank")
	ticks(14)
	await capture("path")
	arrive()
	check(g.screen=="interact" and g.source=="boatwoman" and g.talk_fold=="fold:fare" and not g.notes.has("fold_ferry_word"),"arriving cannot answer the question")
	await capture("question")
	if g.screen=="interact":
		click_book(g.Conversation.folded_box(g,talk_panel()).get_center())
		finish_talk()
	check(g.notes.has("fold_ferry_word") and not g.world.get("home_stub",false),"speech alone cannot prove the ticket")
	select_note("fold_ferry_word")
	tap(KEY_T)
	arrive()
	check(g.screen=="interact" and g.room=="home" and g.source=="mother" and g.talk_fold=="fold:stub","carry the answer back into the house")
	tap(KEY_F)
	check(g.screen=="talk" and g.lines[0].contains("桌角") and not g.world.get("home_stub",false),"the ticket still needs to be found")
	finish_talk()
	select_note("departure")
	g.world.crew=true
	check(not g.journal_leaf.can_ask(g,"departure"),"do not go to an empty berth")
	tap(KEY_T)
	check(g.screen=="journal" and g.folded_note=="fold_ferry_word","absent ferrier leaves the current fold alone")
	g.world.crew=false
	g.world["rice_place"]="hand"
	check(not g.journal_leaf.can_ask(g,"departure"),"carrying a bowl never discards it through the door")
	g.world.erase("rice_place")
	tap(KEY_ESCAPE)
	g.fact("owner")
	g.world.lamp=true
	g.world.identified=true
	select_note("owner")
	click_book(ask)
	arrive()
	check(g.talk_fold=="motherlamp" and g.source=="mother","the mark under the lamp can travel home too")
	g.hush()
	g.writer.poll(true)
	await create_timer(.2).timeout
	cleanup()
	await create_timer(.25).timeout
	print("FOLD_VISIT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
