extends "res://tests/story_thread_route.gd"

func hear_shen()->void:
	chapter_file=dest.path_join("by-bowl-%d.cfg"%Time.get_ticks_usec())
	await prepare_pair()
	tap(KEY_1);tap(KEY_2);tap(KEY_T);arrive()
	tap(KEY_F);walk_time(.2)
	check(g.notes.has("fold_ferry_word") and g.stub.phrase(g)=="","the first half of Shen's reply does not name the spot")
	tap(KEY_E);walk_time(.2)
	await frame("bowl")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await hear_shen()
	var strip:Array=g.stub.boxes(g.renderer,g,g.renderer.speech_rect())
	check(strip.size()==1 and g.stub.phrase(g)=="碗边","pick up Shen's actual words")
	if strip.size()==1:
		click_book(strip[0].get_center());walk_time(.35)
		check(g.screen=="walk" and g.scene_walk.folded_visit=="fold_ferry_word","really walk the words to Ma")
		await frame("returning")
		arrive();walk_time(.15)
		check(g.room=="home" and g.screen=="interact" and g.talk_fold=="fold:stub","cross the household threshold before asking")
		await frame("ma")
		tap(KEY_F);walk_time(.12)
		check(g.stub.phrase(g)=="桌角" and not g.world.get("home_stub",false),"Ma points out the corner")
		await frame("table")
		tap(KEY_F);arrive();walk_time(.15)
		check(g.screen=="ticket_corner" and not g.world.get("home_stub",false),"look at the actual half without collecting")
		await frame("paper")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	graphics=false
	await hear_shen()
	g.world["home_stub"]=true
	check(g.stub.phrase(g)=="","do not send someone home for a ticket already in hand")
	g.world.erase("home_stub")
	tap(KEY_F);walk_time(.22)
	check(g.screen=="walk" and g.folded_note=="fold_ferry_word","F sets out with Shen's words")
	key(KEY_D,true);walk_time(.11);key(KEY_D,false)
	check(g.screen=="walk" and g.room=="street" and g.scene_walk.folded_visit=="" and not g.told.has("heard_stub"),"turn aside without asking Ma")
	select_note("fold_ferry_word")
	tap(KEY_T);arrive()
	check(g.screen=="interact" and g.room=="home" and g.talk_fold=="fold:stub","pick it up again from the journal")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("BOWL_VISIT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
