extends "res://tests/chart_route.gd"

func run() -> void:
	dest = OS.get_cmdline_user_args()[0]
	graphics = OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("chart-go-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	tap(KEY_G)
	click_at(g.Chart.JOURNAL.get_center())
	check(g.screen == "journal" and g.journal_page == 0, "read the facing journal by mouse")
	tap(KEY_D)
	click_at(g.Chart.CLOSE.get_center())
	check(g.screen == "walk" and g.guide_target.is_empty(), "close chart without changing the pin")
	tap(KEY_G)
	click_at(g.Guide.CHART.tea)
	click_at(g.Chart.DEPART.get_center())
	check(g.screen == "walk" and g.guide_target == "tea" and g.scene_walk.pin_id == "exit", "one click sets a pin and starts at home")
	tap(KEY_O)
	tap(KEY_G)
	tap(KEY_X)
	tap(KEY_O)
	check(selected() == "" and g.screen == "journal", "no walking action in free exploration")
	tap(KEY_E)
	check(g.guide_target.is_empty(), "X and E clear the route")
	g.enter("market", Vector2(336,465), 0)
	tap(KEY_G)
	click_at(g.Guide.CHART.tea + Vector2(21, 20))
	await capture("south")
	tap(KEY_O)
	check(g.screen == "walk" and g.scene_walk.pin_id == "north_e", "O begins on the correct bank of South Bridge")
	tap(KEY_G)
	check(g.scene_walk.pin_id.is_empty(), "G stops an active leg")
	click_at(g.Chart.MARK_BUTTON.get_center())
	check(selected() == g.Mark.ID and not g.Chart.can_depart(g), "do not offer to return to the mark underfoot")
	tap(KEY_X)
	tap(KEY_G)
	g.world.towpath = true
	g.world.gate_open = true
	g.world.shortcut = true
	g.world.quay_unlatched = true
	g.seen_end = true
	g.enter("marsh", Vector2(1420,432), 0)
	tap(KEY_G)
	var count := 0
	for hub in g.Guide.CHART:
		click_at(g.Guide.CHART[hub] + Vector2(0, 19))
		check(selected() == hub, "click caption of " + str(hub))
		count += 1
	click_at(g.Guide.CHART.alley)
	check(g.Chart.first_road(g, "alley") == ["hide", "alley"], "a revealed towpath lights all the way to the alley")
	await capture("towpath")
	tap(KEY_O)
	check(g.scene_walk.pin_id == "wallgate", "stop at the wall door before entering")
	tap(KEY_G)
	tap(KEY_ESCAPE)
	g.enter("alley", Vector2(620,688), 0)
	check(g.Chart.first_road(g, "hide") == ["alley","hide"], "show the return trip")
	check(g.Chart.first_road(g, "tea") == ["alley","tea"], "unlatched kitchen door")
	check(g.Chart.first_road(g, "quay") == ["alley","quay"], "unlatched inner quay gate")
	g.hush()
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("CHART_DEPART ", JSON.stringify({"passed":failures.is_empty(), "errors":failures, "names":count}))
	quit(0 if failures.is_empty() else 1)
