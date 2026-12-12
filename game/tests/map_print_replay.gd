extends "res://tests/cover_replay.gd"

func compare_sheet(tag: String) -> void:
	var m = g.minimap
	var card = m.printout
	m.sync()
	await render()
	card.sync(m,false,false)
	var full := await render()
	var live := root.get_texture().get_image()
	var size := live.get_size()
	var area := Rect2i(size.x*.78,0,size.x*.22,size.y*.24)
	var before := live.get_region(area)
	m.sync()
	check(card.visible and card.page,"small map cached during "+tag)
	var reduced := await render()
	var after := root.get_texture().get_image().get_region(area)
	before.save_png(dest.path_join(tag+"-live.png"))
	after.save_png(dest.path_join(tag+"-printed.png"))
	var error:float=before.compute_image_metrics(after,false).mean
	trace.append([tag,full,reduced,error])
	check(full-reduced>=20,"street map draw calls reduced at "+tag)
	check(error<1.0,"matching ink at "+tag)

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("map-print-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	for i in 4:await RenderingServer.frame_post_draw
	Engine.time_scale=0.
	g.begin(true)
	g.enter("street",Vector2(747,510),0)
	g._process(.3)
	var m=g.minimap
	var view=g.scene_view
	var sheet=view.street_print
	for i in sheet.SAMPLE:
		sheet.observe(view.fixtures,.08)
		sheet.observe(view.fixtures,.016)
	check(not sheet.page and not m.printout.page,"ignore isolated stutters")
	for i in sheet.SAMPLE-1:sheet.observe(view.fixtures,.08)
	check(not sheet.page,"warmup on first visit")
	sheet.observe(view.fixtures,.08)
	await compare_sheet("bridge")
	var first:PackedByteArray=m.printout.texture.get_image().get_data()
	var start:Vector2=m.pointer.position
	g.drawn_hero+=Vector2(80,0)
	m.sync()
	await render()
	check(m.pointer.position!=start and first==m.printout.texture.get_image().get_data(),"independent arrow")
	g.world.gate_open=true
	m.sync()
	await render()
	check(first!=m.printout.texture.get_image().get_data(),"new gate on printed sheet")
	m.expanded=true
	m.sync()
	await render()
	check(not m.printout.page and m.cached_expanded,"live enlarged map")
	m.expanded=false
	g.picture.lighter=true
	g.picture.apply(root)
	await render()
	m.sync()
	await compare_sheet("light")
	g.enter("tea",g.Map.SPAWN.tea,0)
	g._process(.3)
	check(not sheet.page and not m.printout.page,"no offscreen targets in tea room")
	g.enter("street",Vector2(1203,480),1)
	g._process(.3)
	for i in sheet.SAMPLE:sheet.observe(view.fixtures,.016)
	check(not sheet.page,"return trip with smooth frames stays live")
	for i in sheet.RETURN_SAMPLE:sheet.observe(view.fixtures,.06)
	m.sync()
	check(sheet.page and m.printout.page,"shorter warmup on a slow return")
	Engine.time_scale=1.
	g.hush()
	g.writer.poll(true)
	g.queue_free()
	await create_timer(.25).timeout
	print("MAP_PRINT ",JSON.stringify({"views":trace,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
