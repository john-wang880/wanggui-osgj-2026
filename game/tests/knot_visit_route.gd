extends "res://tests/story_thread_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("knot-%d.cfg"%Time.get_ticks_usec())
	await prepare_pair()
	tap(KEY_T)
	check(g.screen=="journal" and g.pair_index>=0 and not g.notes.has("two_empty_places"),"wait for the question")
	tap(KEY_1);tap(KEY_2)
	await frame("thread")
	var knot:=Vector2(474,278)
	click_book(knot)
	arrive();walk_time(.15)
	await frame("quay")
	check(g.screen=="interact" and g.talk_fold=="fold:fare" and g.folded_note=="two_empty_places","visit Shen from the knot itself")
	if g.screen=="interact":
		tap(KEY_F);finish_talk()
		check(g.notes.has("fold_ferry_word") and not g.notes.has("ferry_guest_pair"),"a question is not a ticket")
		select_note("departure")
		tap(KEY_R)
		await frame("again")
		tap(KEY_T)
		check(g.screen=="journal" and g.pair_index>=0,"no duplicate question for Shen")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	graphics=false
	for via_avatar in [true,false]:
		chapter_file=dest.path_join("more-%d.cfg"%Time.get_ticks_usec())
		await prepare_pair()
		tap(KEY_2);tap(KEY_1)
		var link=g.journal_leaf.link
		var prior:String=g.came_from
		g.came_from="interact"
		tap(KEY_T)
		check(g.screen=="journal" and g.pair_index==0 and not link.can_visit(g),"cannot leave a conversation under the journal")
		g.came_from=prior
		if via_avatar:click_book(link.VISIT.position+Vector2(24,19))
		else:tap(KEY_T)
		arrive();walk_time(.15)
		check(g.screen=="interact" and g.talk_fold=="fold:fare" and not g.notes.has("fold_ferry_word"),"portrait and T visit Shen without submitting the evidence")
		g.hush();g.writer.poll(true);await create_timer(.22).timeout
		cleanup();await create_timer(.22).timeout
	print("KNOT_VISIT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
