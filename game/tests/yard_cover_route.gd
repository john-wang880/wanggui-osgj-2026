extends "res://tests/covered_scenes_route.gd"

func views(compact:bool)->void:
	if compact:
		g.picture.switch(g,true)
		await process_frame
	g.world.erase("cat_home")
	g.screen="walk"
	g.enter("home",g.stub.FOOT,1)
	await sample("walk",false)
	g.heel_trail.open(g)
	await sample("heel_trail")
	g.world["wrapped_rice"]=3
	g.rice_split.open(g,"mother")
	await sample("rice_split")
	g.world.erase("wrapped_rice")
	g.screen="walk"
	g.enter("street",Vector2(173,537),0)
	await sample("walk",false)
	g.heel_trail.open(g)
	await sample("heel_trail")
	g.cat_stool.open(g)
	await sample("cat_stool")
	g.cat_greeting.open(g)
	await sample("cat_greeting")
	g.cat_pounce.open(g)
	await sample("cat_pounce")
	g.world["cat_home"]=true
	await sample("cat_pounce")
	g.bamboo_inlet.open(g)
	await sample("bamboo_inlet")
	g.world.erase("bamboo_passage")
	g.screen="walk"
	g.enter("market",g.Map.SPAWN.market,1)
	g.cat_greeting.open(g)
	await sample("cat_greeting")
	g.world["market_passage"]={}
	g.market_lock.open(g)
	await sample("market_lock")
	g.world.erase("market_passage")
	g.screen="walk"
	await sample("walk",false)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("yard-covers-%d.cfg"%Time.get_ticks_usec())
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
	print("YARD_COVER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pixels":trace.size()}))
	quit(0 if failures.is_empty() else 1)
