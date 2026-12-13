extends "res://tests/hint_ink_route.gd"

func wait_at(who:String)->void:
	for i in 640:
		if not g.scene_walk.destination.is_finite():break
		walk_time(.025)
	settle()
	check(g.screen=="walk" and g.closest().get("id","")==who and g.scene_walk.hint_visit=="","stand by "+who)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ask-ink-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);settle()
	var steps=g.journal_leaf.HintWalk
	tap(KEY_H);tap(KEY_O)
	check(g.screen=="journal" and steps.offer(g)=="","no shortcuts on the observation")
	tap(KEY_H);tap(KEY_H)
	check(steps.offer(g)=="mother","the third clue offers the nearby witness")
	await capture("mother")
	tap(KEY_O);wait_at("mother")
	check(not g.notes.has("departure"),"talking to mother remains the player's choice")
	tap(KEY_E);pick("问爹几时离的家");settle()
	tap(KEY_H);tap(KEY_H);tap(KEY_H)
	check(steps.offer(g)=="boatwoman","the landing is through the south door")
	await capture("west")
	click_book(steps.ASK.get_center())
	check(g.scene_walk.spot_id=="exit" and g.scene_walk.hint_visit=="boatwoman","visit the real door")
	walk_time(.35)
	key(KEY_A,true);walk_time(.15);key(KEY_A,false)
	check(g.room=="home" and not g.scene_walk.destination.is_finite() and g.scene_walk.hint_visit=="","walking manually cancels both legs")
	tap(KEY_H);tap(KEY_O)
	wait_at("boatwoman")
	check(g.room=="street" and not g.told.has("west_piling") and not g.world.hook,"the ferrier must still be asked")
	await capture("land")
	use("tea");settle();tap(KEY_H);tap(KEY_H);tap(KEY_H)
	check(steps.offer(g)=="teaman","inside the shop")
	await capture("tea")
	tap(KEY_O);wait_at("teaman")
	check(not g.notes.has("tea"),"no testimony yet")
	tap(KEY_E);pick("问桥东的响声")
	check(g.notes.has("tea"),"the real question can now be asked")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout
	cleanup();await create_timer(.25).timeout
	print("HINT_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
