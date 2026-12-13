extends "res://tests/story_thread_route.gd"

func set_out()->void:
	select_note("departure")
	tap(KEY_T)
	walk_time(.12)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("quiet-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.5)
	tap(KEY_E);arrive();finish_talk();walk_time(.2)
	set_out()
	check(g.screen=="walk" and g.scene_walk.folded_visit=="departure","leave home to ask Shen")
	await frame("cross")
	check(not g.minimap.visible and not g.scene_view.pin_steps.visible,"give the road to Shen the whole screen")
	tap(KEY_E);tap(KEY_F);walk_time(.06)
	check(g.scene_walk.folded_visit=="departure" and g.screen=="walk","an early question does not open a passing stall")
	if failures.is_empty():
		click_book(Vector2(510,38));walk_time(.23)
		check(g.folded_note=="departure" and g.scene_walk.folded_visit=="" and not g.scene_walk.destination.is_finite() and g.minimap.visible,"stop at the portrait, restore the map and keep the fold")
		await frame("stop")
		set_out()
		tap(KEY_T);walk_time(.2)
		check(g.scene_walk.folded_visit=="" and g.screen=="walk" and g.folded_note=="departure","T also puts the note away")
		set_out()
		var target:Vector2=g.hero+Vector2(-42,8)
		check(g.can_stand(target),"a clear bit of floor")
		click_book((target-g.cam)*g.zoom_factor)
		check(g.scene_walk.folded_visit=="" and g.scene_walk.destination.distance_to(target)<1,"tap the floor to choose a different path")
		arrive();walk_time(.2)
		check(g.hero.distance_to(target)<6 and g.folded_note=="departure","a detour keeps the question")
		set_out()
		for i in 240:
			if g.room=="street":break
			walk_time(.02)
		walk_time(.2)
		await frame("road")
		arrive();walk_time(.3)
		check(g.screen=="interact" and g.talk_fold=="fold:fare","arrive to ask in person")
		await frame("meet")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("QUIET_FOLD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
