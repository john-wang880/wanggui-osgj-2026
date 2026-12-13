extends "res://tests/cat_greeting_route.gd"

func touch(gap:float,dt:float)->void:
	var cat=g.cat_greeting
	cat.open(g)
	aim(cat.nose()+Vector2(gap,1))
	for i in 550:
		if cat.state=="touch":break
		cat.tick(g,dt)

func frame(tag:String)->void:
	if not failures.is_empty() or not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cheek-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit")
	var c=g.cat_greeting
	c.open(g)
	walk_time(.26)
	await frame("watch")
	aim(c.nose()-Vector2(12,0));walk_time(.92)
	check(c.state=="shy","no petting by poking")
	await frame("shy")
	touch(43.,.0167)
	check(c.state=="touch","let Orange come first")
	await frame("touch")
	aim(c.contact+Vector2(135,-21));walk_time(.025)
	check(c.state=="shy" and not g.world.has("cat_trust"),"a sudden withdrawal can still startle her")
	for dt:float in [.008,.0167,.033,.0667,.1]:
		touch(43.,dt)
		check(c.state=="touch","invite a gentle touch")
		aim(c.contact-Vector2(39,0))
		for i in ceili(.55/dt):c.tick(g,dt)
		check(c.state=="content" and c.touch=="stroke","a stroke delivered as one event at %f"%dt)
	await frame("stroke")
	touch(43.,.025)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var old:Vector2=c.hand
	walk_time(.58)
	check(c.paused and c.hand==old and c.state=="touch","a window switch never completes a gesture")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	aim(c.contact)
	walk_time(1.52)
	check(c.touch=="rub" and g.world.cat_trust=="stroke" and g.notes.count("cat_hand")==1,"she can still come to the resting hand")
	await frame("rub")
	click_book(c.BACK.get_center())
	check(g.screen=="walk","step away")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CAT_CHEEK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
