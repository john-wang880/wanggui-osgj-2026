extends "res://tests/story_thread_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("two-sketches-%d.cfg"%Time.get_ticks_usec())
	await prepare_pair()
	tap(KEY_R)
	await frame("page")
	click_book(Vector2(782,166));walk_time(.17)
	check(g.journal_leaf.link.available(g),"touch the sketch to spread out both statements")
	if failures.is_empty():
		check(not g.notes.has("two_empty_places") and g.journal_leaf.link.first<0,"looking is not tying")
		tap(KEY_R);tap(KEY_S)
		check(g.current_note()=="departure","the other account is still on the previous page")
		await frame("ma")
		click_book(Vector2(652,138));walk_time(.12)
		check(g.journal_leaf.link.available(g) and g.current_note()=="departure","both sketches open the same pair")
		tap(KEY_1);tap(KEY_2);tap(KEY_R);walk_time(.12)
		await frame("tied")
		check(g.notes.has("two_empty_places") and g.current_note()=="departure","stay on Ma's page after tying")
		tap(KEY_H)
		click_book(Vector2(711,161))
		check(g.pair_index<0,"a hint is not a sketch")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("PAIRED_SKETCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
