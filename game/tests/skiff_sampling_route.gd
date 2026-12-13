extends "res://tests/skiff_turn_route.gd"

func measure_plate(id:String)->void:
	var original:Texture2D=load("res://assets/"+id+".webp")
	var surface:=original.get_image()
	check(surface!=null and surface.has_mipmaps() and surface.get_mipmap_count()>=4,"distance levels for "+id)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sampling-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var b=g.skiff
	click_book(b.BERTHS[1]);glide(.89)
	await turn_frame("oars")
	if graphics:check(not b.deck.detail,"no close view resource while looking across the river")
	tap(KEY_C);glide(.5)
	await turn_frame("close")
	if graphics:check(b.deck.detail and b.deck.detail.diffuse_texture==b.deck.HULL,"fine grain on the close oar boat")
	tap(KEY_C);glide(.5)
	paddle_to(b.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);set_wide();click_book(Vector2(600,280));glide(1.44)
	await turn_frame("sail")
	tap(KEY_C);glide(.5)
	await turn_frame("helm")
	if graphics:check(b.deck.detail and b.deck.detail.diffuse_texture==b.sail.HELM,"restore the near helmsman as the sail opens")
	if graphics:check(g.renderer.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"use distance levels afloat")
	tap(KEY_ESCAPE)
	await turn_frame("pause")
	if graphics:check(g.renderer.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"the same sampling in pause")
	pick("存档并回标题");await turn_frame("title")
	check(not b.deck.detail,"leave the near hull with the boat")
	if graphics:check(g.renderer.texture_filter==CanvasItem.TEXTURE_FILTER_PARENT_NODE,"restore the title filter")
	for id in ["river_skiff","skiff_at_oars","skiff_blade","indigo_sail","sail_helm","skiff_passenger"]:measure_plate(id)
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_SAMPLING ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
