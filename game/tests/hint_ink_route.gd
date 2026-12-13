extends "res://tests/slip_door_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("west-ink-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","问爹几时离的家");settle()
	var paper=g.wayslip
	var row:Rect2=g.journal_leaf.HintInk.ROW
	var before:Array=g.notes.duplicate()
	tap(KEY_H)
	check(g.hint_topic=="west" and g.hint_level==1,"the first question points towards a skiff")
	await capture("skiff")
	click_book(row.get_center())
	check(g.hint_level==2 and not paper.has_paper(g),"a route drawn from memory is not a new slip")
	await capture("route")
	click_book(row.get_center()+Vector2(161,2))
	check(g.hint_level==3 and g.notes==before and paper.stage(g,"west")==0,"only the description changes")
	await capture("names")
	tap(KEY_ESCAPE);choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle();drop_on(0);settle();tap(KEY_H);tap(KEY_H);tap(KEY_H)
	check(g.hint_topic=="west" and paper.stage(g,"west")==1,"one sighting credits one stamp")
	await capture("door")
	tap(KEY_ESCAPE);use("tea");settle();tap(KEY_H)
	check(g.hint_topic=="tea" and g.hint_level==1,"inside the shop the first sketch changes")
	await capture("stove")
	tap(KEY_H);tap(KEY_H)
	check(g.hint_level==3 and paper.stage(g,"east")==0,"west progress does not fill the tea route")
	await capture("tea")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout
	cleanup();await create_timer(.25).timeout
	print("HINT_INK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
