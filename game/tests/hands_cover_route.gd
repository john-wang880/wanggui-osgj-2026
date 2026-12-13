extends "res://tests/covered_scenes_route.gd"

func views(compact:bool)->void:
	if compact:
		g.picture.switch(g,true)
		await process_frame
	var trip=g.mother_walk
	trip.mode="";trip.location=""
	g.screen="walk";g.enter("home",g.Map.SPAWN.home,1)
	await sample("walk",false)
	g.hearth_cuff.open(g)
	await sample("hearth_cuff")
	g.hearth_cuff.joined=true;g.hearth_cuff.settle=1.
	await sample("hearth_cuff")
	g.sandal.open(g,false)
	await sample("sandal_mend")
	g.sandal.open(g,true)
	await sample("sandal_mend")
	g.screen="walk";g.enter("street",g.heel_walk.PLACES[2],0)
	g.fact("heel_tracing")
	g.world.erase("heel_paper_folded")
	await sample("walk",false)
	g.heel_walk.open(g,2)
	await sample("heel_walk")
	g.screen="walk"
	trip.location="street";trip.mode="watch"
	g.hailing_scarf.open(g)
	await sample("hail_scarf")
	trip.mode="tied"
	await sample("hail_scarf")
	g.screen="walk"
	await sample("walk",false)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("hands-covers-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	graphics=DisplayServer.get_name()!="headless"
	if graphics:
		for i in 4:await RenderingServer.frame_post_draw
	var speed:=Engine.time_scale
	Engine.time_scale=0.
	g.begin(true)
	await views(false)
	await views(true)
	Engine.time_scale=speed
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	root.remove_child(g);g.free();await create_timer(.25).timeout
	print("HANDS_COVER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pixels":trace.size()}))
	quit(0 if failures.is_empty() else 1)
