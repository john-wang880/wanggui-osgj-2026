extends "res://tests/cover_replay.gd"

# Compare the same pose twice. Shader time is frozen and both paths retain
# the real rain, character, marker and HUD layers.
func compare_view(label: String, position: Vector2) -> void:
	var view = g.scene_view
	var sheet = view.street_print
	sheet.release(view.fixtures)
	g.enter("street",position,1)
	g._process(.3)
	g.cam=g.camera_target()
	view.sync()
	var normal := await render()
	var before := root.get_texture().get_image()
	for n in sheet.SAMPLE:
		sheet.observe(view.fixtures,.016)
	check(not sheet.page,"smooth frames stay live")
	for n in sheet.SAMPLE:
		sheet.observe(view.fixtures,.060)
	check(sheet.page!=null,"sustained slow rendering starts a sheet")
	await render()
	var cached := await render()
	var after := root.get_texture().get_image()
	var metrics := before.compute_image_metrics(after,false)
	var error:float=metrics.mean
	check(cached<normal, "cache lowers draw count for "+label)
	check(error < 1.2, "small resampling error at "+label)
	# UPDATE_ONCE is consumed by the render server. The node's property
	# can still say ONCE, so test the actual retained pixels instead.
	var retained: PackedByteArray = sheet.page.get_texture().get_image().get_data()
	view.fixtures.hide()
	await render()
	check(sheet.page.get_texture().get_image().get_data()==retained,"no extra pass for "+label)
	view.fixtures.show()
	before.save_png(dest.path_join(label+"-live.png"))
	after.save_png(dest.path_join(label+"-print.png"))
	trace.append([label,normal,cached,error])

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("print-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	for i in 4:await RenderingServer.frame_post_draw
	var speed := Engine.time_scale
	Engine.time_scale=0.
	g.begin(true)
	var view=g.scene_view
	await compare_view("west",Vector2(317,425))
	var sheet=view.street_print
	var empty: PackedByteArray=sheet.page.get_texture().get_image().get_data()
	g.world["ferry_board_up"]=true
	view.refresh_fixtures()
	await render()
	var sign_up: PackedByteArray=sheet.page.get_texture().get_image().get_data()
	check(sign_up!=empty,"raising the sign updates the sheet")
	g.world.erase("ferry_board_up")
	view.refresh_fixtures()
	await render()
	check(empty==sheet.page.get_texture().get_image().get_data(),"lowering the sign restores original pixels")
	g.world["hook"]=true
	view.sync()
	await render()
	check(empty!=sheet.page.get_texture().get_image().get_data(),"borrowed hook no longer appears at rack")
	await compare_view("bridge",Vector2(749,480))
	await compare_view("steps",Vector2(982,802))
	g.world["rescued"]=true
	g.world["gate_open"]=true
	g.world["cat_home"]=true
	await compare_view("return",Vector2(516,722))
	await compare_view("east",Vector2(1233,425))
	g.enter("tea",g.Map.SPAWN.tea,1)
	view.sync()
	await render()
	check(not sheet.page and not sheet.texture and view.fixtures.get_parent()==view,"leaving releases the target")
	Engine.time_scale=speed
	g.hush()
	g.writer.poll(true)
	g.queue_free()
	await create_timer(.2).timeout
	print("PRINT_REPLAY ",JSON.stringify({"views":trace,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
