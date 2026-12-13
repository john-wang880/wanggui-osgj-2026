extends "res://tests/hint_walk_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("empty-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);settle()
	var leaf=g.journal_leaf
	tap(KEY_H)
	check(g.hint_topic=="home" and g.hint_level==1,"the first hint has a table")
	await capture("table")
	click_book(Vector2(895,326))
	check(g.hint_level==1,"the page edge does not advance the clue")
	click_book(Vector2(437,324))
	check(g.hint_level==2,"the chair carries the next sketch")
	await capture("chair")
	click_book(Vector2(585,277))
	check(g.hint_level==3 and not g.told.has("departure"),"the bowl does not answer the question")
	await capture("stub")
	check(not leaf.HintInk.Supper.AREA.intersects(leaf.HintWalk.ASK),"the portrait stays below the scene")
	click_book(leaf.HintWalk.ASK.get_center());wait_at("mother")
	check(not g.told.has("departure"),"the walk leaves the question open")
	tap(KEY_E);pick("问爹几时离的家")
	tap(KEY_H)
	check(g.hint_topic=="west" and g.hint_level==1,"the painted question follows the conversation")
	await capture("west")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout
	cleanup();await create_timer(.25).timeout
	print("SUPPER_SKETCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
