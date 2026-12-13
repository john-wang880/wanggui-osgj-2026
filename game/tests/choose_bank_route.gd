extends "res://tests/fourth_reply_route.gd"

func doorstep(tag:String)->void:
	chapter_file=dest.path_join("%s-%d.cfg"%[tag,Time.get_ticks_usec()])
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	approach("mother");tap(KEY_U);walk_time(.5);use("exit");walk_time(.84)
	print("LEAD ",g.hero," ",g.mother_walk.foot," ",g.greeting.words)
	check(g.mother_walk.hand.joined(g),"out the door together")
	await frame(tag)
	tap(KEY_Y)
	check(g.greeting.reply.opened,"answer Ma at the doorstep")

func done_bank()->void:
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await doorstep("ask")
	if g.greeting.reply.opened:
		walk_time(.24);await frame("choice")
		tap(KEY_ESCAPE);walk_time(6.2)
		check(not g.greeting.reply.opened and not g.scene_walk.destination.is_finite(),"cancel a choice")
		tap(KEY_Y)
		check(g.greeting.reply.opened,"recall the directions once the words fade")
		tap(KEY_1);walk_time(.65)
		await frame("across")
		check(g.mother_walk.hand.joined(g) and not g.notes.has("hand_bridge"),"a wish can't skip the walk")
		walk_time(5.5)
		print("BANK ",g.hero," ",g.mother_walk.mode," ",g.screen)
		await frame("bridge")
		check(g.screen=="talk" and g.notes.has("hand_bridge") and g.mother_walk.hand.joined(g),"reach the bridge holding hands")
		finish_talk();walk_time(.4)
		check(Boards.available(g) and Boards.number(g)==0 and not g.notes.has(Boards.NOTE),"counting is still up to the player")
		tap(KEY_Y)
		check(not g.greeting.reply.opened,"don't recall the fork over the crossing")
	await done_bank()
	if failures.is_empty():
		await doorstep("second")
		click_book(g.greeting.reply.row(g,1).get_center())
		walk_time(4.8)
		print("LAND ",g.hero,g.mother_walk.foot)
		check(g.hero.distance_to(g.mother_walk.foot)<65.,"make room for Ma around Shen")
		check(absf(g.hero.x-g.mother_walk.foot.x)>26.,"leave both faces visible")
		await frame("pier")
		check(g.mother_walk.mode=="watch" and g.notes.has("hand_to_ferry") and not g.notes.has("hand_bridge"),"arrive on the steps, wait for the boat")
		await done_bank()
	if failures.is_empty():
		await doorstep("other")
		var trip=g.mother_walk
		trip.hand.side=1
		trip.foot=g.hero+Vector2(35,4)
		g.refresh_sketch_spots()
		var marker:Vector2=g.greeting.reply.stamp(g,"boats")
		check(marker.is_finite(),"see the step from the doorway")
		if marker.is_finite():click_book(marker)
		for i in 256:
			g._physics_process(1./60.);g._process(1./60.)
		await frame("starboard")
		check(absf(g.hero.x-trip.foot.x)>26.,"see Ma and the child from the other side")
		check(trip.on_step(g) and g.hero.distance_to(trip.foot)<65. and g.notes.has("hand_to_ferry"),"walk to the step from the other side of Ma")
		await done_bank()
		graphics=false
		await doorstep("detour")
		tap(KEY_1);walk_time(.26)
		key(KEY_A,true);walk_time(.2);key(KEY_A,false);walk_time(4.)
		check(not g.scene_walk.destination.is_finite() and not g.notes.has("hand_bridge"),"steer away from the bridge")
		tap(KEY_U);walk_time(4.);tap(KEY_Y)
		check(not g.greeting.reply.opened,"only while holding hands")
		await done_bank()
	print("CHOOSE_BANK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
