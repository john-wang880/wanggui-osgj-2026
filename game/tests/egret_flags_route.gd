extends "res://tests/egret_stride_route.gd"

func sheet_data() -> PackedByteArray:
	g.scene_view.sync_room()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return g.scene_view.street_print.page.get_texture().get_image().get_data()

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("flags-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g.set_process(false)
	prepare("west")
	var r=g.egret_run
	var view=g.scene_view
	var sheet=view.street_print
	var silk:Texture2D=preload("res://egret_flags.gd").SILK
	check(silk.get_size()==Vector2(600,300),"both flag regions fit")
	r.close(g)
	view.sync_room()
	var rest:int=view.static_state
	var street:PackedByteArray
	var flags:PackedByteArray
	if graphics:
		sheet.capture(view.fixtures)
		street=await sheet_data()
	r.open(g)
	view.sync_room()
	check(r.active() and view.static_state!=rest,"starting a race refreshes the street")
	if graphics:
		flags=await sheet_data()
		check(flags!=street,"the cached layer changed too")
		await capture("flags")
	tap(KEY_ESCAPE)
	view.sync_room()
	check(view.static_state==rest and not r.active(),"cancel restores street")
	if graphics:
		check(street==await sheet_data(),"all props and signs return to the same pixels")
		await capture("street")
	r.open(g)
	key(KEY_SPACE,true)
	walk_time(10.)
	key(KEY_SPACE,false)
	check(r.mode==r.SCORE,"finish while scenery is cached")
	if graphics:check(flags==await sheet_data(),"score leaves the route in place")
	tap(KEY_E)
	view.sync_room()
	check(view.static_state==rest,"walking after a finish resets all fixtures")
	if graphics:check(street==await sheet_data(),"cached props return after finishing too")
	g.enter("tea",g.Map.SPAWN.tea,1)
	view.sync_room()
	check(not sheet.page,"release just once after leaving")
	g.hush()
	g.writer.poll(true)
	await process_frame
	cleanup()
	await create_timer(.3).timeout
	print("EGRET_FLAGS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
