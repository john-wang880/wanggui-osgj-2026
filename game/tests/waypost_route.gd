extends "res://tests/walk_prompt_route.gd"

const Posts := preload("res://waypost.gd")

func board(id: String) -> Vector2:
	var at: Vector2 = (Posts.face(g.room,id).get_center()-g.cam)*g.zoom_factor
	check(Rect2(0,0,960,540).has_point(at), "sign in frame " + id)
	return at

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("posts-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	use("exit")
	g._process(.7)
	var into := board("into_shed")
	lift_at(into)
	check(g.scene_walk.hover_id == "into_shed","hover the wood, not the foot of the post")
	await capture("west")
	click_book(into)
	check(g.scene_walk.spot_id == "into_shed" and g.room == "street","click starts an ordinary walk")
	g._physics_process(.016)
	key(KEY_D,true)
	g._physics_process(.016)
	key(KEY_D,false)
	check(g.room == "street" and not g.scene_walk.destination.is_finite(),"steering cancels the crossing")
	g._process(.3)
	click_book(board("into_shed"))
	for i in 20: g._physics_process(1./60.)
	g._process(.05)
	check(g.scene_view.pin_steps.visible and g.scene_view.pin_steps.trail[0] == g.hero, "trace steps to the sign")
	await capture("walk")
	arrive()
	g._process(.6)
	check(not g.scene_view.pin_steps.visible, "remove footprints after crossing")
	check(g.room == "shed","follow the sign from the home doorstep")
	if g.room == "shed":
		await capture("shed")
		click_book(board("shed_west"))
		check(g.room == "street","taking the sign back uses the existing door")
	g.enter("street", Vector2(366,564), 2)
	g._process(.6)
	var sign := Posts.face("street","south_w").grow(4)
	check(not sign.intersects(g.fishing.PROP) and not sign.intersects(g.fish_pen.PROP), "both fishing targets clear of south sign")
	check(g.scene_walk.target_at(g,g.fishing.FOOT+Vector2(14,-4)) == "fishing_rod", "the rod is still on the steps")
	lift_at(board("south_w"))
	await capture("south")
	click_book(board("south_w"))
	arrive()
	check(g.room == "market","go south by the west steps")
	g._process(.6)
	if g.room == "market":
		lift_at(board("up_front"))
		await capture("market")
		click_book(board("up_front"))
		arrive()
		check(g.room == "loft", "take the stairs up")
	var count := 0
	for room in Posts.BOARDS:
		g.enter(room, g.Map.SPAWN[room], 0)
		g._process(.3)
		for id in Posts.BOARDS[room]:
			var at := Posts.face(room,id).get_center()
			if id in ["net_pass","dye_pass"]:
				check(Posts.hit(g,at).is_empty(),"unmarked path cannot intercept clicks")
				g.world.cat_home = true
			check(g.local_spots.has(id) and Posts.hit(g,at) == id,"registered walk target "+id)
			check(g.scene_walk.target_at(g,at) == id,"no conflicting object over " + id)
			if id in ["net_pass","dye_pass"]: g.world.erase("cat_home")
			count += 1
	g.hush()
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("WAYPOSTS ",JSON.stringify({"passed":failures.is_empty(),"boards":count,"errors":failures}))
	quit(0 if failures.is_empty() else 1)
