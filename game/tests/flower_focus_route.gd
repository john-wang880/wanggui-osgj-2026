extends "res://tests/mothers_hand_route.gd"

func look_at(id:String)->void:
	if not approach(id):return
	walk_time(.3)
	g.greeting.clear();g.notice_time=0.
	var spot:Dictionary=g.prompts.active_spot(g)
	check(spot.get("id","")==id,"active "+id)
	if spot.is_empty():return
	var at:Vector2=(g.renderer.focus_point(spot)-g.cam)*g.zoom_factor
	check(Rect2(12,65,935,390).has_point(at),"in the painting "+id)
	var choices:Array=g.prompts.layout(g.renderer,g,spot)
	check(not choices.is_empty() and g.prompts.hit(g.renderer,g,choices.front().box.get_center())==KEY_E,"E still selects "+id)
	await capture(id)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("focus-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	await look_at("home_window")
	use("exit");await look_at("eaves_flower")
	use("south_w");await look_at("swatch_table")
	var sample:Vector2=g.renderer.focus_point(g.local_spots.swatch_table)
	check(g.Map.South.TABLE.has_point(sample) and sample.distance_to(g.local_spots.swatch_table.p)>80.,"the focus rests on cloth, away from the feet")
	var mark:Vector2=(sample-g.cam)*g.zoom_factor
	g.scene_walk.hover(g,mark)
	check(g.scene_walk.hover_id=="swatch_table","what lights up also responds")
	await capture("hover")
	click_book(mark);walk_time(.4)
	check(g.screen=="swatch","the marked cloth opens the table")
	tap(KEY_ESCAPE);use("north_w");use("south_w")
	var start:Vector2=g.hero
	click_book((sample-g.cam)*g.zoom_factor)
	for i in 520:
		g._physics_process(1./60.);g._process(1./60.)
		if g.screen!="walk":break
	check(g.screen=="swatch" and start.distance_to(g.hero)>75. and g.hero.distance_to(g.local_spots.swatch_table.p)<78.,"walk to the painted cloth before opening")
	await capture("sample")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("FLOWER_FOCUS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
