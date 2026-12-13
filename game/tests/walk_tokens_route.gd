extends "res://tests/hud_ink_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tokens-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g.set_process(false)
	var atlas:Texture2D=g.renderer.Hud.TOKENS
	check(atlas.get_size()==Vector2(840,120),"seven cells at 3x scale")
	if graphics:
		var img=atlas.get_image()
		for i in 7:
			var used:Rect2i=img.get_region(Rect2i(120*i,0,120,120)).get_used_rect()
			check(used.has_area() and Rect2i(4,4,112,112).encloses(used),"clear gutter "+str(i))
	g._process(.6)
	await capture("opening")
	lift_at(Vector2(192,506))
	check(g.prompts.hover==KEY_E,"first action highlights under the cursor")
	await capture("hot")
	g.enter("street",Vector2(697,530),1);walk_time(1.2)
	var view=g.scene_view
	view.sync_room()
	var sheet=view.street_print
	sheet.capture(view.fixtures)
	g.minimap.sync()
	g.age=3.;g.beat=0.
	await capture("bridge")
	var l:=button(KEY_L)
	lift_at(l)
	check(g.prompts.hover==KEY_L,"second key lights independently")
	await capture("listen")
	click_book(l)
	check(g.screen!="walk","listen from the bridge")
	tap(KEY_ESCAPE)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("WALK_TOKENS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
