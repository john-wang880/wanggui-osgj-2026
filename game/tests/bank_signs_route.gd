extends "res://tests/chart_route.gd"
const Art:=preload("res://town_chart_art.gd")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sign-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);tap(KEY_G)
	check(Art.SEALS.get_size()==Vector2(512,512),"native resolution")
	for hub in g.Guide.CHART:check(Art.EMBLEMS.count(hub)==1,"one engraving for "+hub)
	click_at(g.Guide.CHART.loft);await capture("loft")
	click_at(g.Guide.CHART.tea);await capture("tea")
	check(g.Chart.hit(g,g.Guide.CHART.alley)=="","hidden until discovered")
	tap(KEY_G);use("exit");use("south_w")
	g.world.towpath=true;g.world.gate_open=true;g.world.quay_unlatched=true;g.world.shortcut=true;g.seen_end=true
	tap(KEY_G);tap(KEY_F)
	var p:Vector2=g.Guide.CHART.market-Vector2(8,8)
	click_at(g.Guide.CHART.alley)
	await capture("all")
	click_at(p)
	check(selected()==g.Mark.ID,"precise mark still selectable")
	for hub in g.Guide.CHART:
		click_at(g.Guide.CHART[hub])
		check(selected()==hub,"seal hit "+hub)
		click_at(g.Guide.CHART[hub]+Vector2(0,23))
		check(selected()==hub,"caption hit "+hub)
	tap(KEY_G);use("up_front");tap(KEY_G)
	click_at(g.Guide.CHART.home)
	await capture("home")
	click_at(p)
	check(selected()==g.Mark.ID,"previous bank mark")
	await capture("pencil")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("BANK_SIGNS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
