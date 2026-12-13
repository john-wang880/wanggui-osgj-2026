extends "res://tests/rolling_caltrop_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("west-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.38)
	use("chestnut_yoke");walk_time(.55)
	var y=g.chestnuts
	tap(KEY_T)
	check(not y.can_depart(g) and g.screen=="caltrop_yoke","balance the yoke first")
	tap(KEY_D);tap(KEY_D);walk_time(.5)
	check(y.can_depart(g),"a level yoke opens the road")
	await frame("level")
	tap(KEY_T)
	check(g.scene_walk.taking_yoke and g.scene_walk.spot_id=="exit","start toward the door")
	walk_time(.18)
	haul(KEY_D,.1)
	check(g.room=="home" and not g.scene_walk.taking_yoke and y.carrying(g),"steer off the road without dropping the yoke")
	tap(KEY_J);walk_time(.28)
	click_book(y.WALK.get_center())
	walk_time(.46)
	check(g.prompts.active_spot(g).is_empty(),"keep the prompt from offering a different errand")
	await frame("home")
	tap(KEY_E)
	check(g.screen=="walk" and not g.scene_walk.taking_yoke and y.carrying(g),"early E stops without interacting")
	tap(KEY_J);tap(KEY_T)
	for i in 260:
		if g.room=="street":break
		walk_time(.025)
	check(g.room=="street" and g.scene_walk.spot_id=="boatwoman" and g.scene_walk.taking_yoke,"continue to Shen after leaving")
	walk_time(.34)
	await frame("street")
	for i in 190:
		if not g.scene_walk.taking_yoke:break
		walk_time(.025)
	walk_time(.35)
	check(y.at_quay(g) and not g.scene_walk.taking_yoke and not g.notes.has("caltrop_quay") and not caltrops().has("loose"),"stop at the bank and keep the fruit")
	await frame("ask")
	tap(KEY_J)
	check(g.screen=="talk" and caltrops().received==8 and g.notes.count("caltrop_quay")==1,"player hands over the gift once")
	await frame("thanks")
	finish_talk();await reenter()
	check(caltrops().state=="given" and caltrops().received==8 and not g.world.get("met_father",false),"an independent path saved at the quay")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CALTROP_PATH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
