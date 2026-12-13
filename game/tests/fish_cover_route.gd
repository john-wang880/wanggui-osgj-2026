extends "res://tests/covered_scenes_route.gd"

func views(compact:bool)->void:
	if compact:
		g.picture.switch(g,true)
		await process_frame
	g.screen="walk"
	g.enter("street",Vector2(510,732),0)
	await sample("walk",false)
	var f=g.fishing
	f.open(g)
	await sample("quay_fishing")
	f.cast_at=f.school();f.land(g)
	await sample("quay_fishing")
	f.print_page.open(g)
	f.print_page.next_patch(g)
	await sample("quay_fishing")
	f.print_page.close()
	f.put_away(g,true)
	f.key(g,KEY_ESCAPE,true)
	await sample("walk",false)
	g.enter("home",g.stub.FOOT,1)
	g.world["fish_height"]=0
	var j=g.fish_jamb
	j.open(g)
	await sample("fish_jamb")
	for i in 4:j.key(g,KEY_E)
	j.key(g,KEY_F)
	check(j.memory.showing,"entered the memory")
	await sample("fish_jamb")
	j.key(g,KEY_ESCAPE)
	j.key(g,KEY_ESCAPE)
	g.steamer.open(g)
	await sample("carp_steamer")
	g.screen="walk"
	await sample("walk",false)
	check(g.scene_view.scene_room=="home","enter a different room after fishing")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("fish-covers-%d.cfg"%Time.get_ticks_usec())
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
	print("FISH_COVER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pixels":trace.size()}))
	quit(0 if failures.is_empty() else 1)
