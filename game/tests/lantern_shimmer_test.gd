extends "res://tests/route.gd"

const Pools = preload("res://rain_pools.gd")

func snapshot(name:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name+".png"))==OK,"saved "+name)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("water-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	var world=g.scene_view
	var print_layer=world.rain_pools
	var rooms:=0
	var patches:=0
	for id:String in g.Map.SIZE:
		g.enter(id,g.Map.SPAWN[id],0)
		world.sync()
		var stone:Array=Pools.STONE.get(id,[])
		var water:Array=Pools.WATER.get(id,[])
		var source:Array=stone+water
		check(print_layer.visible==not source.is_empty(),"layer visibility follows the actual plate in "+id)
		if source.is_empty():continue
		rooms+=1;patches+=source.size()
		check(print_layer.mesh.get_surface_count()==1 and print_layer.mesh.surface_get_array_len(0)==source.size()*4,"one sparse surface in "+id)
		for patch:Array in source:
			var radius:=Vector2(patch[2],patch[3])
			var bounds:=Rect2(Vector2(patch[0],patch[1])-radius,radius*2)
			check(Rect2(Vector2.ZERO,g.Map.SIZE[id]).encloses(bounds),"stamp stays on "+id+" plate")
			if id=="street" and patch in water:
				check(not bounds.intersects(Rect2(538,460,440,135)),"no water engraving across Willow Bridge")
			if id=="hinge" and patch in water:
				check(not bounds.intersects(g.board.DECK),"clear slot for working footbridge")
		var mesh:Mesh=print_layer.mesh
		world.sync()
		check(mesh==print_layer.mesh and not print_layer.is_processing(),"no per-frame mesh rebuild in "+id)
	check(print_layer.show_behind_parent and print_layer.get_index()>world.painted_plate.get_index() and print_layer.get_index()<world.crowd.get_index(),"world ink underneath people, boats and working mechanisms")
	g.enter("street",Vector2(783,519),0);world.sync()
	check(print_layer.mesh==Pools.pages.street,"revisit reuses cached street mesh")
	var walker=world.hero_actor
	walker.place_on_surface("street")
	check(walker.reflected.visible and walker.reflected.self_modulate.a>0.15,"wet stone catches the figure moving across the bridge")
	g.enter("home",g.Map.SPAWN.home,0);world.sync()
	check(not walker.reflected.visible and not print_layer.visible,"interior floors remain dry")
	g.enter("street",Vector2(783,519),0);world.sync()
	if graphics:
		g._process(.55)
		g.set_process(false)
		print_layer.hide();await snapshot("01_bridge_base")
		print_layer.show();await snapshot("02_bridge_lit")
		await create_timer(1.15).timeout;await snapshot("03_bridge_wave")
		g.enter("home",g.Map.SPAWN.home,0);g._process(.55);world.sync()
		print_layer.hide();await snapshot("04_home_base")
		print_layer.show();await snapshot("05_home_lamp")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("RAIN_SURFACE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"rooms":rooms,"patches":patches}))
	quit(0 if failures.is_empty() else 1)
