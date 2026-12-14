extends "res://tests/cover_replay.gd"

func measure(where:String)->void:
	var actor=g.scene_view.cart_actor
	check(actor.visible and actor.sheet!=null,"one painted table "+where)
	check(actor.position==g.Loft.cart(g.world).get_center()+Vector2(0,24),"wheel pivot "+where)
	if not OS.get_cmdline_user_args().has("graphics"):return
	var count:=await render()
	var screen:=root.get_texture().get_image()
	screen.save_png(dest.path_join(where+".png"))
	# A new paint of the source with the table hidden would be transparent.
	# Inspect the texture itself as UPDATE_ONCE can remain the reported mode.
	var ink:PackedByteArray=actor.sheet.get_texture().get_image().get_data()
	actor.sheet.get_child(0).hide()
	await render()
	var unchanged:bool=ink==actor.sheet.get_texture().get_image().get_data()
	actor.sheet.get_child(0).show()
	actor.hide()
	var absent:=await render()
	var reference:=preload("res://measure_cart_art.gd").new()
	reference.position=actor.position
	actor.get_parent().add_child(reference)
	var live:=await render()
	var before:=root.get_texture().get_image()
	before.save_png(dest.path_join(where+"-live.png"))
	var e:float=before.compute_image_metrics(screen,false).mean
	trace.append([where,live-absent,count-absent,e])
	check(count-absent<=2 and live-count>60,"single pass for the ruler and wheels "+where)
	check(e<.8,"painted cart stays close to the live one "+where)
	check(absent<count and unchanged,"cart visible and at rest "+where)
	reference.queue_free()
	actor.show()

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wheel-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	if OS.get_cmdline_user_args().has("graphics"):
		for i in 3:await RenderingServer.frame_post_draw
	Engine.time_scale=0.
	g.begin(true)
	var actor=g.scene_view.cart_actor
	check(not actor.sheet and not actor.visible,"no cart at home")
	g.enter("loft",Vector2(709,416),1)
	g._process(.4)
	await measure("crosswise")
	var sheet=actor.sheet
	g.world["measure_parked"]=true
	g.enter("loft",Vector2(705,590),1)
	g._process(.4)
	await measure("parked")
	for mode in [1,2]:
		g.picture.lighter=true;g.picture.compact=mode==2
		g.picture.update_size(g)
		g._process(.4)
		await measure("light"+str(mode))
	check(sheet==actor.sheet,"reuse the same print through travel and display changes")
	g.enter("market",g.Map.SPAWN.market,0)
	g._process(.3)
	check(not actor.visible and not actor.texture and not actor.sheet,"release the cart downstairs")
	Engine.time_scale=1.
	g.hush();g.writer.poll(true);g.queue_free();await create_timer(.25).timeout
	print("CART_CACHE ",JSON.stringify({"views":trace,"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
