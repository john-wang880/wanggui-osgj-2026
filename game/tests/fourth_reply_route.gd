extends "res://tests/river_count_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("answer-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	approach("mother");tap(KEY_U);walk_time(.5);use("exit");walk_time(.4)
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(732,519));finish_talk();walk_time(.32)
	var r=g.greeting.reply
	tap(KEY_Y)
	check(not r.opened,"wait until the fourth stone")
	for i in 4:
		tap(KEY_SPACE)
		walk_time(.95)
	await frame("four")
	check(g.notes.has(Boards.NOTE) and r.actions(g).size()==2,"let the child reply to Ma")
	if failures.is_empty():
		tap(KEY_Y);walk_time(.41)
		check(r.opened,"answer without letting go")
		await frame("reply")
		tap(KEY_1);walk_time(.43)
		check(not r.opened and g.mother_walk.hand.joined(g) and g.greeting.words.contains("牵"),"stay by her side")
		await frame("still")
		walk_time(4.)
		tap(KEY_Y)
		check(r.opened,"recall her words at the same bridge")
		click_book(r.row(g,1).get_center())
		walk_time(2.3)
		check(g.screen=="bridge_listen" and g.bridge_listen.available(g),"reach the railing before listening")
		await frame("ear")
		tap(KEY_ESCAPE);walk_time(.4)
		check(g.screen=="walk" and g.mother_walk.hand.joined(g) and g.notes.count(Boards.NOTE)==1 and not g.notes.has("rail_pair"),"do not earn the knocking clue or lose her hand")
		tap(KEY_U);walk_time(4.);tap(KEY_Y)
		check(not r.opened,"let go and leave the story")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("FOURTH_REPLY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
