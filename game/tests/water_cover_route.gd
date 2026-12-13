extends "res://tests/covered_scenes_route.gd"

# Force a second, identical render behind each full-screen activity. The
# inherited sampler compares every pixel, including the edge of the water.
func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("boat-views-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	graphics=DisplayServer.get_name()!="headless"
	if graphics:
		for i in 4:await RenderingServer.frame_post_draw
	var speed := Engine.time_scale
	Engine.time_scale=0.
	g.begin(true)
	g.enter("home",g.stub.FOOT,1)
	g.family_letter.open(g,"make")
	await sample("family_letter")
	g.family_letter.leave(g)
	await sample("walk",false)

	g.enter("street",Vector2(507,633),0)
	await sample("walk",false)
	g.cast_off.open(g)
	await sample("skiff_cast_off")
	g.skiff.open(g)
	await sample("river_skiff")
	g.skiff.deck.close=true
	g.skiff.deck.scale_factor=g.skiff.deck.MAGNIFY
	for berth in g.skiff.BERTHS:
		g.skiff.pos=berth
		await sample("river_skiff")
	g.fieldbook.open(g)
	await sample("skiff_fieldbook")
	g.world["egret_pages"]={g.fieldbook.KIND[0]:{"pose":0,"perch":0,"marks":7}}
	g.fieldbook.album(g,"river_skiff")
	await sample("skiff_fieldbook")
	g.screen="skiff_pause"
	await sample("skiff_pause")
	g.mooring.open(g,false)
	await sample("ferry_mooring")

	g.screen="walk"
	g.enter("mill",Vector2(1230,711),0)
	g.skiff.inside_reach=true
	g.screen="river_skiff"
	await sample("river_skiff")
	g.mooring.open(g,true)
	await sample("ferry_mooring")
	g.ferry_cargo.open(g)
	await sample("ferry_cargo")
	g.gangway.open(g)
	await sample("mill_gangway")
	g.ferry_seats.open(g)
	await sample("ferry_seats")
	g.helm.open(g)
	await sample("ferry_helm")
	g.helm.pos=g.helm.QUAY
	await sample("ferry_helm")
	g.screen="walk"
	await sample("walk",false)
	check(g.scene_view.scene_room=="mill","walking reveals the new room")
	Engine.time_scale=speed
	g.hush()
	g.writer.poll(true)
	root.remove_child(g)
	g.free()
	await create_timer(.45).timeout
	print("WATER_COVER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pixels":trace.size()}))
	quit(0 if failures.is_empty() else 1)
