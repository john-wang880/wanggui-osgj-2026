extends "res://tests/wayside_seal_route.gd"

func hover_world(place:Vector2)->void:
	var move:=InputEventMouseMotion.new()
	move.position=g.renderer.get_global_transform_with_canvas()*((place-g.cam)*g.zoom_factor)
	root.push_input(move,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("threshold-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var path=g.scene_walk
	var door:Rect2=path.Front.HOME
	for edge in [Vector2(242,239),Vector2(380,391),Vector2(310,354),door.get_center()]:
		check(path.target_at(g,edge)=="home","hover the painted doorway, not just the step")
	for beside in [Vector2(180,310),Vector2(422,338),Vector2(313,429)]:
		check(path.target_at(g,beside)!="home","leave the net, basket and street alone")
	hover_world(door.get_center())
	check(path.hover_id=="home","hover label")
	await frame("close")
	g.enter("street",Vector2(558,511),0);settle()
	hover_world(door.get_center())
	check(path.hover_id=="home","point from the bridge")
	await frame("far")
	click_book((door.get_center()-g.cam)*g.zoom_factor)
	walk_time(.16)
	check(path.spot_id=="home" and g.room=="street","approach without a teleport")
	key(KEY_D,true);walk_time(.2);key(KEY_D,false)
	check(path.spot_id=="" and g.room=="street","interrupt the walk")
	click_book((Vector2(317,306)-g.cam)*g.zoom_factor)
	walk_time(3.)
	check(g.room=="home" and not path.destination.is_finite(),"enter through the curtain")
	await frame("inside")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HOME_DOORWAY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
