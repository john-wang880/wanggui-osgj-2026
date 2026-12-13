extends "res://tests/choose_bank_route.gd"

func swatch(tag:String)->void:
	if not graphics:return
	# Keep the normal river alive, but don't force a UI redraw in the test.
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.save_png(dest.path_join(tag+".png"))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await doorstep("home")
	tap(KEY_2);walk_time(3.4)
	var trip=g.mother_walk
	check(trip.mode=="watch" and trip.on_step(g),"stand with Ma at the foot of the stairs")
	if failures.is_empty():
		walk_time(.15)
		check(trip.boat_position().distance_to(g.hero)>255,"start too far to signal")
		check(not trip.within_call(g),"don't signal before the pilot can see you")
		await swatch("far")
		tap(KEY_C);walk_time(.16)
		check(trip.mode=="watch" and trip.raised>0,"an early wave does not bring the boat over")
		await swatch("early")
		wait_for_boat(0)
		check(trip.within_call(g),"the cue agrees with a passing vegetable boat")
		await swatch("near")
		click_book(trip.ACTION.get_center())
		check(not trip.within_call(g) and trip.mode=="coming" and not g.notes.has("greens_boat"),"when the boat is close enough, it turns")
		walk_time(1.1)
		await swatch("coming")
		walk_time(2.2)
		check(trip.mode=="tied","boat is moored")
		await swatch("tied")
		click_book(trip.ACTION.get_center())
		check(g.screen=="talk" and g.notes.has("greens_boat"),"ask the boatwoman before boarding")
		finish_talk();walk_time(.23)
		check(g.market_lock.offer(g),"a separate choice to board")
		await swatch("offer")
	await done_bank()
	if failures.is_empty():
		await doorstep("other")
		click_book(g.greeting.reply.row(g,1).get_center())
		walk_time(3.4)
		trip=g.mother_walk
		var passed:=false
		var was_visible:=false
		for i in 900:
			var boat:Vector2=trip.boat_position()
			var seeing:=boat.distance_to(g.hero)<=255 and boat.y>=594
			check(trip.within_call(g)==seeing,"the cue tracks the actual hull")
			if seeing and trip.kind()==1:break
			if was_visible and not seeing:passed=true
			was_visible=seeing
			walk_time(.025)
		check(passed and trip.kind()==1 and trip.within_call(g),"the signal goes away between the two boats")
		await swatch("bamboo")
		tap(KEY_C);walk_time(3.2)
		check(trip.mode=="tied" and trip.kind()==1 and not g.notes.has("bamboo_boat"),"keyboard calls a different boat without earning the clue")
		tap(KEY_J);walk_time(.3)
		check(g.screen=="hail_scarf","the hand-held view remains accessible")
		tap(KEY_ESCAPE);walk_time(.25);tap(KEY_C);finish_talk();walk_time(.2)
		check(g.bamboo_inlet.offer(g) and g.notes.has("bamboo_boat"),"the bamboo boat has its own offer")
		await swatch("ride")
		await done_bank()
	print("SCARF_SIGNAL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
