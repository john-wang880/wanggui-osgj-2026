extends "res://tests/glance_landing_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("glint-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	g.enter("street",Vector2(317,590),0);settle()
	check(g.scene_walk.target_at(g,g.fishing.PROP.get_center())=="fishing_rod","reach the fishing grip")
	check(not g.fishing.PROP.intersects(Rect2(g.landing.HOOP-Vector2(21,11),Vector2(42,22))),"separate tap areas")
	check(g.renderer.focus_point(g.local_spots.scoop_post)==g.landing.HOOP,"mark the painted hoop")
	for i in 40:
		g.age=i*.25
		var box:Rect2=g.landing.float_box(g)
		check(box.size.x==68 and g.scene_walk.target_at(g,box.position+box.size*Vector2(.93,.72))=="lamp","tap the iron ring")
		check(g.scene_walk.target_at(g,box.position+box.size*Vector2(.43,.44))=="lamp","tap the glass")
		check(g.scene_walk.target_at(g,g.landing.HOOP)=="scoop_post","leave the net available")
	g.world["tofu_ferry_docked"]=true
	check(not g.fog_ferry.WORLD_BOAT.intersects(g.landing.float_box(g)),"make room for the visiting skiff")
	g.world.erase("tofu_ferry_docked")
	g.age=3.61;g.scene_view.effects.queue_redraw()
	await frame("flash")
	g.age=5.5;g.scene_view.effects.queue_redraw()
	await frame("cool")
	tap(KEY_X)
	var lamp:Vector2=lens_at("lamp")
	var box:Rect2=g.landing.float_box(g)
	check(lamp.distance_to((box.get_center()-g.cam)*g.zoom_factor)<.02,"ring centered on the new painting")
	lift_at(lamp)
	await frame("lens")
	tap(KEY_X)
	g.scene_walk.lamp_trip.begin(g)
	arrive();walk_time(.75)
	check(g.screen=="bank_hook" and g.landing.float_box(g).size==Vector2(46,22),"original close-up reach")
	await frame("grip")
	tap(KEY_ESCAPE)
	g.active="hands"
	g.world["landing_in_net"]=true
	check(g.landing.float_box(g).size==Vector2(46,22) and g.scene_walk.target_at(g,g.landing.HOOP)=="scoop_post","net retains its own shape")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("TRAY_GLINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)

func lens_at(id:String)->Vector2:
	var i:=detail(g.glance,id)
	return g.glance.points[i].at if i>=0 else Vector2.ZERO
