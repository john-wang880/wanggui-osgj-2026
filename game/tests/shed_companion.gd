extends "res://tests/shed_route.gd"

func touch_net()->void:
	for i in 6:
		if g.closest().get("id","")=="shed_net":tap(KEY_E);return
		tap(KEY_F)
	check(false,"net within reach beside companion")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("two-people.cfg");check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"real bridge save")
	spawn();tap(KEY_ENTER);check(g.walking_with_father(),"father walking behind player")
	use("into_shed");walk(Vector2(720,708));touch_net()
	check(g.world.get("shed_net_up",false),"open crossing")
	walk(Vector2(792,708))
	check(not Geometry2D.is_point_in_polygon(g.hero,g.Map.Shed.spread) and not Geometry2D.is_point_in_polygon(g.follow_foot,g.Map.Shed.spread),"both feet are dry while the net lies between them")
	touch_net();check(g.world.get("shed_net_up",false),"father still needs to cross the net footprint")
	if not g.world.get("shed_net_up",false):touch_net()
	walk(Vector2(816,708));check(Geometry2D.is_point_in_polygon(g.follow_foot,g.Map.Shed.spread),"father is standing in the original net footprint")
	touch_net();check(g.world.get("shed_net_up",false) and g.Map.on_floor(g.room,g.follow_foot,g.world),"refuse to drop wet net over father's feet")
	walk(Vector2(876,708));walk(Vector2(816,708));touch_net()
	check(not g.world.get("shed_net_up",false) and g.Map.on_floor(g.room,g.follow_foot,g.world),"can lower net after father clears it")
	var before:Vector2=g.follow_foot;pause_reload_local()
	check(g.follow_foot.distance_to(before)<.1 and g.walking_with_father(),"return to own original dry footing")
	g.hush();await create_timer(.15).timeout;cleanup();await create_timer(.2).timeout
	print("TWO_PEOPLE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}));quit(0 if failures.is_empty() else 1)
