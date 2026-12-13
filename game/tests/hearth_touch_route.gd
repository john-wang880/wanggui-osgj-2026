extends "res://tests/hearth_cuff_route.gd"

func frame(tag:String)->void:
	if not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("palm-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);flow(.4);sit()
	var cuff=g.hearth_cuff
	await frame("reach")
	var hand:=Vector2(357,257)
	var uv:Vector2=(hand-cuff.arm_box().position)/cuff.arm_box().size
	mouse(hand,true)
	check(cuff.held,"pick up the middle of the hand")
	for target in [Vector2(534,182),Vector2(546,311),Vector2(513,251)]:
		pointer_move(target)
		var drawn:Vector2=cuff.arm_box().position+cuff.arm_box().size*uv
		check(drawn.distance_to(target)<1.,"the same point on the cloth follows the pointer to "+str(target))
	await frame("hand")
	mouse(Vector2(513,251),false)
	var was:Vector2=cuff.wrist
	drag_piece(Vector2(800,265),Vector2(694,254))
	check(cuff.wrist==was,"the floor beside the fire cannot grab the hand")
	mouse(cuff.fingertips(),true)
	pointer_move(Vector2(622,127))
	check(cuff.fingertips().distance_to(Vector2(622,127))<1.,"the fingertips stay under the mouse as the sleeve stretches")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);was=cuff.wrist
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	pointer_move(Vector2(440,180));mouse(Vector2(440,180),false)
	check(cuff.wrist==was and not cuff.held,"do not resume a lost grip")
	drag_wrist(cuff.COALS);flow(.23)
	check(cuff.near_time>0 and cuff.dry==Vector2.ZERO,"warn before the reflex and do not dry over the hottest coals")
	await frame("hot")
	drag_wrist(Vector2(453,316));flow(.79)
	check(cuff.near_time==0 and cuff.drying,"moving to the rim in time avoids the reflex")
	await frame("fire")
	flow(2.7)
	await frame("turn")
	mouse(cuff.wrist,true);tap(KEY_R);mouse(cuff.wrist,false)
	check(cuff.palm and not cuff.held,"release the old grip on turning the hand")
	flow(3.5)
	check(cuff.done(),"warm both sides")
	await frame("ready")
	mouse(cuff.fingertips(),true)
	pointer_move(cuff.MA)
	mouse(cuff.MA,false);flow(.6)
	check(cuff.joined,"a single reach from the coals reaches Ma")
	await frame("hold")
	print("HEARTH_TOUCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout;quit(0 if failures.is_empty() else 1)
