extends "res://tests/egret_flags_route.gd"

func check_sheet_pixels(tag:String)->void:
	var sheet=g.scene_view.street_print
	g.scene_view.sync_room()
	sheet.refresh()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img:Image=sheet.page.get_texture().get_image()
	check(img.get_size()==sheet.SHEET and img.get_used_rect().has_area(),tag+" loaded")
	# Shift the whole union, including adjoining rectangles, to check
	# for a two-pixel filtering gutter along the outer edges only.
	for delta in [Vector2i.ZERO,Vector2i(2,2),Vector2i(-2,2),Vector2i(-2,-2),Vector2i(2,-2)]:
		var rest:=img.duplicate()
		for r in sheet.PATCHES:
			rest.fill_rect(Rect2i(Vector2i(r.position)+delta,Vector2i(r.size)).intersection(Rect2i(Vector2i.ZERO,img.get_size())),Color.TRANSPARENT)
		check(not rest.get_used_rect().has_area(),tag+str(delta)+" pixels outside patches "+str(rest.get_used_rect()))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("patch-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g.set_process(false)
	prepare("west")
	var r=g.egret_run
	var view=g.scene_view
	var sheet=view.street_print
	r.close(g)
	var area:=0.
	for patch in sheet.PATCHES:
		area+=patch.get_area()
		check(Rect2(Vector2.ZERO,Vector2(sheet.SHEET)).encloses(patch),"bounds")
		for other in sheet.PATCHES:
			if other!=patch:check(not patch.intersects(other),"no overlap")
	check(area<sheet.SHEET.x*sheet.SHEET.y*.42,"less than 42 percent")
	sheet.capture(view.fixtures)
	if graphics:
		await check_sheet_pixels("street")
		await capture("west")
	r.open(g)
	if graphics:
		await check_sheet_pixels("race")
		await capture("race")
	tap(KEY_ESCAPE)
	g.world["rescued"]=true;g.world["gate_open"]=true;g.world["cat_home"]=true;g.world["ferry_board_up"]=true
	if graphics:
		await check_sheet_pixels("return")
		await capture("back")
	g.enter("tea",g.Map.SPAWN.tea,1)
	view.sync_room()
	check(not sheet.page and not sheet.texture,"release viewport")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("STREET_PATCHES ",JSON.stringify({"pixels":int(area),"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
