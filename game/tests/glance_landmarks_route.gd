extends "res://tests/scene_glance_route.gd"

func visit(room: String, at: Vector2) -> void:
	g.enter(room, at, 0)
	g._process(.5)
	tap(KEY_X)

func inspect_spawn(room: String) -> void:
	visit(room, g.Map.SPAWN[room])
	var lens = g.glance
	check(g.screen == "scene_glance" and lens.inspected >= 0, "a visible detail at " + room)
	var ids := []
	var before: Array = g.notes.duplicate()
	var foot: Vector2 = g.hero
	for i in lens.points.size():
		var index: int = lens.nearest()
		if index < 0:
			check(false, "lost selection at " + room)
			break
		var p: Dictionary = lens.points[index]
		check(not ids.has(p.id) and g.local_spots.has(p.id), "unique selectable target " + p.id)
		check(lens.BOUNDS.has_point(p.at) and not lens.reading_card().has_point(p.at), "uncovered detail " + p.id)
		check(g.renderer.page_rows(p.words, 377, 16).size() <= 2, "reading card fits " + p.id)
		ids.append(p.id)
		tap(KEY_F)
	check(g.hero == foot and g.notes == before, "looking does not move or collect evidence in " + room)
	tap(KEY_ESCAPE)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("landmarks-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	for room in g.Map.NAMES: inspect_spawn(room)
	visit("home", g.Map.SPAWN.home)
	for point in g.glance.points:
		check(not g.glance.reading_card().has_point(point.at), "the bowl and other kitchen details stay visible")
	tap(KEY_ESCAPE)
	g.active = "umbrella"
	g.enter("market", Vector2(450, 285), 0)
	tap(KEY_X)
	check(g.screen == "walk" and g.umbrella.lean(g) > .8, "right tilt while holding an open umbrella")
	tap(KEY_I)
	check(g.screen == "scene_glance", "inspect with an umbrella")
	tap(KEY_I)
	g.active = "whistle"
	key(KEY_X, true)
	check(g.screen == "walk" and g.whistle.held == 1, "high note while holding a whistle")
	key(KEY_X, false)
	tap(KEY_I)
	check(g.screen == "scene_glance", "inspect with a whistle")
	tap(KEY_ESCAPE)
	g.active = "hands"
	visit("market", Vector2(450, 285))
	check(not g.glance.points[g.glance.inspected].way, "an exit is never picked ahead of a detail")
	cycle_to("xiaoman")
	tap(KEY_E)
	arrive()
	check(g.screen == "interact" and g.source == "xiaoman", "approach the dyer in person")
	visit("quay", Vector2(982, 689))
	cycle_to("quay_tag")
	check(not g.notes.has("quay_sign"), "no reading the back from across the dock")
	click_book(g.glance.walk_button().get_center())
	arrive()
	check(g.screen == "quay_detail" and not g.notes.has("quay_sign"), "walk to the hanging tag before turning it")
	g.world.crew = true
	visit("quay", Vector2(982, 689))
	cycle_to("quay_tag")
	check(g.glance.points[g.glance.inspected].title.contains("空"), "tag goes with the boat")
	tap(KEY_ESCAPE)
	g.world.crew = false
	visit("hinge", Vector2(607, 516))
	cycle_to("board_socket")
	tap(KEY_E)
	arrive()
	check(g.room == "hinge" and g.hero.x < 679 and not g.world.get("board_locked", false), "no skipping the raised drawbridge")
	visit("marsh", Vector2(1180, 484))
	cycle_to("punt_east")
	await capture("听鸟棚下的竹排")
	tap(KEY_E)
	arrive()
	check(g.punt.aboard(g) and not g.glance.available(g), "boarding hands the keys to the real punt")
	visit("mill", Vector2(840, 541))
	check(g.glance.points[g.glance.inspected].id == "douzi", "the nearby speaker stays selected")
	cycle_to("douzi")
	await capture("纸坊找豆子")
	tap(KEY_ENTER)
	arrive()
	check(g.screen == "interact" and g.source == "douzi", "meet Douzi at the mill")
	visit("market", Vector2(450, 285))
	cycle_to("north_w")
	tap(KEY_E)
	arrive()
	check(g.room == "street", "walk to an actual exit to change rooms")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("GLANCE_LANDMARKS ", JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
