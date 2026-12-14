extends "res://tests/cover_replay.gd"

func compare_sheet(label_:String)->void:
	var m=g.minimap
	var card=m.printout
	m.sync()
	await render()
	card.sync(m,false,false)
	var before:=await render()
	var frame:=root.get_texture().get_image()
	var size:=frame.get_size()
	var area:=Rect2i(size.x*.78,0,size.x*.22,size.y*.24)
	var live:=frame.get_region(area)
	m.sync()
	check(card.visible and card.page,"print the open map on "+label_)
	var after:=await render()
	var still:=root.get_texture().get_image().get_region(area)
	var error:float=live.compute_image_metrics(still,false).mean
	live.save_png(dest.path_join(label_+"-live.png"))
	still.save_png(dest.path_join(label_+"-printed.png"))
	trace.append([label_,before,after,error])
	check(before-after>=16,"reuse the loft labels and racks in "+label_)
	check(error<1.,"moving the loft onto paper keeps the colours in "+label_)


func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("map-loft-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	if OS.get_cmdline_user_args().has("graphics"):
		for i in 4:await RenderingServer.frame_post_draw
	Engine.time_scale=0.
	g.begin(true)
	g.enter("loft",Vector2(351,385),1)
	g.show_minimap=true
	g.guide_target="loft"
	g._process(.3)
	var m=g.minimap
	if not OS.get_cmdline_user_args().has("graphics"):
		check(m.printout.page!=null,"the open pocket map has a sheet")
		var before:Vector2=m.pointer.position
		g.drawn_hero+=Vector2.RIGHT*56.
		m.sync()
		check(m.pointer.position!=before,"move without redrawing the cart")
		m.expanded=true;m.sync()
		check(not m.printout.page,"live lettering on the open map")
		m.expanded=false;m.sync()
		check(m.printout.page!=null,"return to a pocket map")
		g.enter("tea",g.Map.SPAWN.tea,0);g._process(.3)
		check(not m.printout.page,"leave no loft sheet in the tea shop")
		Engine.time_scale=1.
		g.hush();g.writer.poll(true);g.queue_free();await create_timer(.25).timeout
		print("LOFT_PRINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
		quit(0 if failures.is_empty() else 1)
		return
	await compare_sheet("loft")
	var card=m.printout
	var first:PackedByteArray=card.texture.get_image().get_data()
	var old_pos:Vector2=m.pointer.position
	g.drawn_hero+=Vector2.RIGHT*65.
	m.sync()
	await render()
	check(m.pointer.position!=old_pos and card.texture.get_image().get_data()==first,"move the pin without refreshing the sheet")
	g.world["measure_parked"]=true
	m.sync()
	await render()
	check(card.texture.get_image().get_data()!=first,"shift the table when the measuring cart rolls away")
	m.expanded=true;m.sync()
	await render()
	check(not card.page and m.cached_expanded,"large map always reads live positions")
	m.expanded=false
	for style in [1,2]:
		g.picture.lighter=true;g.picture.compact=style==2
		g.picture.update_size(g)
		await render()
		m.sync()
		await compare_sheet("lite"+str(style))
	g.enter("tea",g.Map.SPAWN.tea,0)
	g._process(.3)
	check(not card.page,"loft map released on exit")
	Engine.time_scale=1.
	g.hush();g.writer.poll(true);g.queue_free();await create_timer(.25).timeout
	print("LOFT_PRINT ",JSON.stringify({"views":trace,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
