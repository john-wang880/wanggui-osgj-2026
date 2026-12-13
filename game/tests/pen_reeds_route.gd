extends "res://tests/quay_creel_route.gd"

func scene(name_:String)->void:
	tap(KEY_ESCAPE);walk_time(.65)
	var aim:Vector2=(g.fish_pen.PROP.get_center()-g.cam)*g.zoom_factor
	var pen=g.fish_pen
	check(g.screen=="walk" and g.room=="street" and Rect2(0,0,960,540).has_point(aim),"see the pen from the steps")
	check(g.scene_walk.target_at(g,Vector2(571,794))!=pen.ID,"the canopy is not a net")
	check(not pen.PROP.intersects(g.fog_ferry.WORLD_BOAT) and not pen.PROP.intersects(g.fishing.PROP),"don't steal the skiff or rod")
	for point in [pen.PROP.get_center(),pen.PROP.position+Vector2(12,29),pen.PROP.position+Vector2(118,46)]:
		check(g.scene_walk.target_at(g,point)==pen.ID,"click the water or either post")
	# The slow-frame cache must include both the net and its filter gutter.
	var view=g.scene_view
	var sheet=view.street_print
	var region:=Rect2((pen.PROP.position-sheet.ORIGIN)*sheet.DENSITY,pen.PROP.size*sheet.DENSITY).grow(2.)
	var covered:=0.
	for patch in sheet.PATCHES:covered+=patch.intersection(region).get_area()
	check(is_equal_approx(covered,region.get_area()),"cache the whole reed pen, including the latch")
	if name_=="first":
		g.picture.switch(g,true)
		sheet.capture(view.fixtures)
		if graphics:await RenderingServer.frame_post_draw
	await frame(name_)
	drag_hand(aim)
	await frame(name_+"Hot")
	tap_mark(aim)
	walk_time(1.4)
	check(g.screen=="live_fish_pen","walk to the steps and bend down")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bank-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段")
	for i in 3:tap(KEY_DOWN)
	tap(KEY_F);tap(KEY_E);walk_time(.41)
	await scene("chapter")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	sit()
	await scene("first")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEN_REEDS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
