extends "res://tests/witness_visit_route.gd"

func wait_net(seconds:float)->void:
	for i in ceili(seconds*60.):g._process(1./60.)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("net-walk-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g.set_process(false)
	use("home_window")
	for k in [KEY_LEFT,KEY_E,KEY_R,KEY_RIGHT,KEY_RIGHT,KEY_E,KEY_G]:tap(k)
	var n=g.sill_net
	tap(KEY_O)
	check(g.screen=="sill_net" and not n.aligned(g),"no premature departure")
	if not failures.is_empty():quit(1);return
	await capture("enter")
	mouse(n.FORK,true)
	wait_net(1.5)
	check(n.held and n.aligned(g),"the branch lies over the ring")
	await capture("fork")
	mouse(n.FORK,false)
	check(g.world.get("landing_branch_free",false) and not g.notes.has("sill_net_catch"),"lift only the branch")
	click_book(n.DOCK.get_center())
	check(g.screen=="sill_net","the floating board is still free")
	# Wait where the loop crosses the central channel. Watch the board on
	# approach, then release on the first frame the rim changes colour.
	mouse(Vector2(575,278),true)
	wait_net(1.6)
	await capture("reach")
	for i in 600:
		if n.aligned(g):break
		g._process(1./60.)
	check(n.aligned(g) and n.held,"the live cue follows the actual tray")
	if graphics:
		g.renderer.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(dest.path_join("ready.png"))==OK,"capture without advancing the current")
	mouse(Vector2(575,278),false)
	check(g.notes.has("sill_net_catch") and not g.world.lamp,"a real catch is still offshore")
	await capture("caught")
	click_book(n.DOCK.get_center())
	check(g.scene_walk.pin_id=="exit" and g.guide_note=="sill_net_catch","walk to the door from the net")
	follow("exit")
	tap(KEY_E)
	check(g.guided_spot().get("id","")=="scoop_post","go to the correct end of the rope")
	await reenter()
	var nav=g.minimap.walking_route
	nav.configure(g)
	var fast:PackedVector2Array=nav.early_path(g,g.guided_spot())
	check(fast.size()>1 and nav.valid_path(g,fast),"a clear walk to the rope before the street grid is ready")
	print("WEST_ROUTE ",fast)
	follow("scoop_post")
	check(g.screen=="walk" and not g.world.lamp,"no automatic haul")
	await capture("post")
	tap(KEY_E)
	check(g.screen=="landing_lamp","find the original net at the landing")
	tap(KEY_E)
	check(g.screen=="net_haul","ready to haul with Shen")
	haul_through_posts()
	check(g.world.lamp and not g.world.has("landing_in_net"),"recover the same lamp once")
	g.hush()
	g.writer.poll(true)
	await create_timer(.22).timeout
	cleanup()
	await create_timer(.22).timeout
	print("NET_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
