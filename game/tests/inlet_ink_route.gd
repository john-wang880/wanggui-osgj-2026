extends "res://tests/bamboo_inlet_route.gd"

func snap(tag:String)->void:
	if not graphics:return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dest.path_join(tag+".png"))

func in_canal()->void:
	chapter_file=dest.path_join("bend-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit");walk_time(3)
	walk(Vector2(469,548));walk_time(1);walk(Vector2(503,683));walk_time(3)
	invite_bamboo();click_book(g.mother_walk.ACTION.get_center());walk_time(.22)
	check(g.screen=="bamboo_inlet","arrive at the real canal mouth")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await in_canal()
	var inlet=g.bamboo_inlet
	await snap("start")
	key(KEY_UP,true);walk_time(3);key(KEY_UP,false)
	check(inlet.touch_age>0 and not inlet.hit_tow,"spot the nose of the boat against the pier")
	await snap("bump")
	mouse(inlet.DIRECTION.get_center(),true);walk_time(1.6)
	await snap("back")
	mouse(inlet.DIRECTION.get_center(),false);walk_time(.5)
	lead_to(Vector2(281,256));lead_to(Vector2(437,274))
	click_book(inlet.PAUSE.get_center());walk_time(.36)
	check(inlet.paused,"rest on the river")
	await snap("paused")
	click_book(inlet.RESUME.get_center())
	check(not inlet.paused,"set out again")
	lead_to(Vector2(490,210))
	var tight:=Vector2(514,198)
	mouse(tight,true);walk_time(1.8);mouse(tight,false)
	check(inlet.touch_age>0. and inlet.hit_tow,"the bamboo clips the pier")
	await snap("tail")
	click_book(inlet.impact);walk_time(.8)
	lead_to(Vector2(575,240));lead_to(Vector2(697,209));lead_to(Vector2(774,166));lead_to(inlet.DOCK)
	g.picture.switch(g,true);walk_time(.22)
	check(inlet.ready() and not g.notes.has("bamboo_inlet"),"stop at the red berth")
	await snap("land")
	click_book(inlet.RING);walk_time(.32)
	check(g.room=="quay" and inlet.at_quay(g) and g.notes.has("bamboo_inlet"),"tap the mooring to step off")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("INLET_INK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
