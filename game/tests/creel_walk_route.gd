extends "res://tests/quay_creel_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("basket-%d.cfg"%Time.get_ticks_usec())
	sit()
	var f=g.fishing
	tap(KEY_T)
	check(g.screen=="quay_fishing" and not f.can_cook(g),"empty basket stays at the steps")
	await bring_in()
	tap(KEY_T)
	check(g.screen=="quay_fishing" and f.phase==f.Phase.LANDED,"no route until the fish is kept")
	tap_mark(f.CREEL.get_center())
	var caught=g.world.get("west_carp_creel")
	check(f.can_cook(g),"a kept fish can come home")
	drag_hand(f.CREEL.get_center())
	await frame("basket")
	g.world.carp_steaming={"heat":.52}
	tap(KEY_T)
	check(g.screen=="quay_fishing" and not f.can_cook(g),"never replace supper on the stove")
	g.world.erase("carp_steaming")
	g.world.carp_on_table=true
	tap_mark(f.CREEL.get_center())
	check(g.screen=="quay_fishing","no cooking a second meal")
	g.world.erase("carp_on_table")
	g.mother_walk.location="street"
	check(not f.can_cook(g),"Ma is out for a walk")
	g.mother_walk.location=""
	tap(KEY_T)
	check(g.screen=="walk" and g.room=="street" and g.scene_walk.spot_id=="home","leave on foot")
	walk_time(.3)
	await frame("steps")
	key(KEY_A,true);g._physics_process(.016);key(KEY_A,false)
	check(g.scene_walk.carried.is_empty() and not g.scene_walk.destination.is_finite() and g.world.get("west_carp_creel")==caught,"detour keeps the actual fish")
	use("fishing_rod")
	tap_mark(f.CREEL.get_center()-Vector2(0,44))
	for i in 480:
		if g.room!="street":break
		walk_time(.025)
	check(g.room=="home" and g.screen=="walk" and g.scene_walk.spot_id=="mother" and g.world.get("west_carp_creel")==caught,"door first, then a handoff")
	walk_time(.25)
	await frame("room")
	for i in 200:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.screen=="carp_steamer" and g.world.has("carp_steaming") and not g.world.has("west_carp_creel") and not g.world.has("quay_carp_basket"),"only consume the fish after reaching Ma")
	await frame("stove")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CREEL_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
