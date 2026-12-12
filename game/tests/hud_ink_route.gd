extends "res://tests/walk_prompt_route.gd"

func aim(id: String, painted: Rect2) -> void:
	check(g.local_spots.has(id), "missing landmark " + id)
	if not g.local_spots.has(id): return
	var at: Vector2 = g.renderer.focus_point(g.local_spots[id])
	check(painted.has_point(at), "marker belongs to the visible object " + id)
	var found: String = g.scene_walk.target_at(g,at)
	check(found == id, "the marker for %s selects %s" % [id,found])

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("ink-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g._process(.6)
	aim("chair",g.bowl_setting.PLACE_FACE)
	aim("rice_bench",g.bowl_setting.BENCH_FACE)
	aim(g.rice.ID,g.rice.PROP)
	aim(g.stub.ID,g.stub.PROP)
	aim("home_window",g.home_window.CORD)
	aim(g.repair_drawer.ID,g.repair_drawer.FACE)
	await capture("entry")
	click_book(g.glance.BUTTON.get_center())
	check(g.screen=="scene_glance","the lamp still opens the view")
	tap(KEY_ESCAPE)
	use("exit")
	g._process(.7)
	aim(g.skipping.ID,g.skipping.PROP)
	aim(g.jianzi.ID,g.jianzi.PROP)
	aim(g.kite.ID,g.kite.PROP)
	aim(g.fish_pen.ID,g.fish_pen.PROP)
	aim("fishing_rod",g.fishing.PROP)
	aim("eaves_flower",g.garden.PROP)
	var flower: Vector2 = (g.garden.PROP.get_center()-g.cam)*g.zoom_factor
	lift_at(flower)
	check(g.scene_walk.hover_id=="eaves_flower","hover the pot")
	await capture("flower")
	click_book(g.pocket.BAG_BUTTON.get_center())
	check(g.screen=="bag","use the purse")
	tap(KEY_ESCAPE)
	g.enter("mill",g.Map.SPAWN.mill,0)
	aim(g.vat.ID,g.vat.PROP)
	g.hush()
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("HUD_INK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
