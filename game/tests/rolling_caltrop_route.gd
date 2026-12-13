extends "res://tests/caltrop_route.gd"

func frame(tag:String)->void:
	if graphics and failures.is_empty():
		g.renderer.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("roll-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	walk_time(.39);use("chestnut_yoke")
	tap(KEY_A);tap(KEY_A);tap(KEY_E)
	var y=g.chestnuts
	key(KEY_SHIFT,true);key(KEY_S,true)
	for i in 41:
		walk_time(.025)
		if caltrops().has("loose"):break
	key(KEY_S,false);key(KEY_SHIFT,false)
	walk_time(.14)
	check(caltrops().has("loose") and y.airborne>0.,"a red caltrop comes out of the low basket")
	if not failures.is_empty():print(failures);quit(1);return
	var where:Vector2=caltrops().loose
	check(g.scene_view.chestnut_loose.visible and y.departed.x<where.x,"roll in from the left basket")
	await frame("fall")
	walk_time(.53)
	check(y.airborne==0. and caltrops().has("loose"),"it stays put if you stop")
	check(g.closest().id=="loose_caltrop" and g.renderer.nearby_caption(g.closest()).contains("拣起红菱"),"retain keyboard pickup")
	await frame("ground")
	await reenter()
	g.set_process(false)
	walk_time(.41);y=g.chestnuts
	check(g.local_spots.loose_caltrop.p==where and y.airborne==0.,"do not replay falling on load")
	walk(where)
	walk_time(.17)
	check(not caltrops().has("loose") and not g.local_spots.has("loose_caltrop") and not g.scene_view.chestnut_loose.visible,"walk back to the fruit")
	check(caltrops().left==7 and caltrops().right==1 and y.grace>0.,"place in the lighter side")
	await frame("back")
	haul(KEY_D,.24,true)
	check(not caltrops().has("loose"),"time to turn away without losing it at once")
	tap(KEY_J)
	await frame("inside")
	tap(KEY_ESCAPE);await reenter()
	check(caltrops().left==7 and caltrops().right==1 and not caltrops().has("loose"),"the fruit is in the basket after reload")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("ROLLING_CALTROP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
