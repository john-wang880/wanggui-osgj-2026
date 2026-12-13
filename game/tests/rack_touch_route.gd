extends "res://tests/mothers_hand_route.gd"

func reach(at:Vector2)->void:
	click_book((at-g.cam)*g.zoom_factor)
	for i in 360:
		g._physics_process(1./60.);g._process(1./60.)
		if g.screen!="walk":break

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("rack-touch-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");walk_time(.4)
	var centre:=Vector2(348,234)
	var moved:=Vector2(405,230)
	var back:=Vector2(321,245)
	await capture("street")
	reach(centre)
	await capture("first")
	check(g.screen=="cloth" and g.cloth_station==1,"the gauze catches a touch before the blue cloth")
	if failures.is_empty():
		tap(KEY_E);tap(KEY_ESCAPE);walk_time(.3)
		check(g.Dye.veil(g)=="side" and g.scene_walk.target_at(g,moved)=="gauze_clip","the target moves with the gauze")
		await capture("aside")
		reach(centre)
		check(g.screen=="cloth" and g.cloth_station==0,"tap where the gauze was, get the print")
		tap(KEY_E);tap(KEY_ESCAPE);walk_time(.35)
		check(g.world.get("dyeturn",false) and g.Dye.veil(g)=="side","turning the exposed face leaves the gauze alone")
		await capture("blue")
		reach(moved)
		check(g.screen=="cloth" and g.cloth_station==1,"open from the moved clip")
		tap(KEY_E);tap(KEY_ESCAPE);walk_time(.3)
		check(g.scene_walk.target_at(g,centre)=="gauze_clip" and g.scene_walk.target_at(g,back)=="dyer","a free corner still turns the print")
		g.Dye.act(g,"table");finish_talk()
		check(g.scene_walk.target_at(g,centre)=="dyer" and g.scene_walk.target_at(g,moved)!="gauze_clip","no ghost gauze once on the table")
		check(g.scene_walk.target_at(g,Vector2(299,375))=="swatch_table","the sample still opens")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("RACK_TOUCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
