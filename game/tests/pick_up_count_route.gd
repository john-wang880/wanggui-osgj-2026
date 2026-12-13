extends "res://tests/river_count_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("pick-count-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	approach("mother");tap(KEY_U);walk_time(.5);use("exit");walk_time(.4)
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(732,519));finish_talk();walk_time(.32)
	for i in 4:
		tap(KEY_U);walk_time(.33)
		check(not Boards.available(g),"let go to look around")
		tap(KEY_U);walk_time(.26)
		check(Boards.available(g) and Boards.number(g)==i,"Ma keeps count")
		await frame("again"+str(i))
		var words:String=g.greeting.words
		check(g.greeting.speaker=="mother" and not words.contains("西渡") and words.contains(["一","二","三","四"][i]),"remember the next stone at %d"%i)
		if not failures.is_empty():break
		click_book(steps_button());walk_time(1.)
		if i<3:
			check(g.greeting.words=="" and Boards.number(g)==i+1,"the old number does not linger over a new step")
			await frame("walk"+str(i))
	if failures.is_empty():
		check(g.notes.count(Boards.NOTE)==1 and g.greeting.words.contains("松手"),"the last word belongs to the fourth step")
		await frame("last")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PICK_UP_COUNT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
