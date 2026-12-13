extends "res://tests/mothers_hand_route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("walk-market-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.3)
	approach("mother");tap(KEY_U);use("exit");walk_time(.4)
	var trip=g.mother_walk
	check(trip.hand.joined(g),"together by the door")
	await capture("outside")
	tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
	for i in 640:
		g._physics_process(1./60.);g._process(1./60.)
		if g.scene_walk.pin_id=="" or trip.mode!="hand":break
	print("SOUTH ",g.hero," ",trip.foot," ",trip.mode," ",g.scene_walk.pin_id)
	check(trip.hand.joined(g) and g.closest().get("id","")=="south_w","together beyond the ferry step")
	check(not g.notes.has("hand_to_ferry"),"a walk through the ferry does not start the boat")
	g._process(.6)
	tap(KEY_E);walk_time(.35)
	check(g.room=="market" and trip.hand.joined(g) and g.local_spots.has("mother"),"hand in hand through the south gate")
	await capture("in_market")
	if failures.is_empty():
		tap(KEY_O)
		for i in 350:
			g._physics_process(1./60.);g._process(1./60.)
			if g.scene_walk.pin_id=="":break
		check(trip.hand.joined(g) and trip.foot.distance_to(g.hero)<60. and g.hero.distance_to(g.local_spots.dyer.p)<78.,"at the cloth rack with Ma")
		await capture("rack")
		tap(KEY_U);walk_time(.4)
		var waited:Vector2=trip.foot
		await reenter();trip=g.mother_walk
		check(trip.mode=="waiting" and trip.foot.distance_to(waited)<.5,"her spot in the market survives a save")
		use("north_w");use("home")
		check(not g.local_spots.has("mother"),"no second Ma at home")
		use("exit");use("south_w")
		check(trip.mode=="waiting" and trip.foot.distance_to(waited)<.5 and g.local_spots.has("mother"),"still at the same rack after going home alone")
		approach("mother");tap(KEY_U);walk_time(.45)
		check(trip.hand.joined(g),"take her hand again")
		for i in g.hotspots.size():
			if g.closest().get("id","")=="mother":break
			tap(KEY_F)
		tap(KEY_E)
		await capture("talk")
		pick("我自己去找，娘先回家吧")
		check(trip.mode=="homeward","Ma sets off for the north gate")
		for i in 1300:
			walk_time(.025)
			if trip.location=="":break
		check(not g.local_spots.has("mother") and trip.foot.distance_to(g.local_spots.north_w.p)<1.,"she walks all the way out")
		use("north_w");use("home")
		check(g.local_spots.has("mother"),"she is back before the player")
	if failures.is_empty():
		approach("mother");tap(KEY_U)
		# Set up the east approach, then use the other gate in both directions.
		g.enter("street",Vector2(1033,771),3);walk_time(.4)
		use("south_e");walk_time(.3)
		check(trip.hand.joined(g) and trip.foot.x>900.,"cross on the east without moving Ma to the west")
		use("north_e");walk_time(.35)
		check(trip.hand.joined(g) and trip.foot.x>900.,"follow through to the east bank")
		use("south_e");walk_time(.4)
		for i in g.hotspots.size():
			if g.closest().get("id","")=="mother":break
			tap(KEY_F)
		tap(KEY_E);pick("我自己去找，娘先回家吧")
		for i in 900:
			walk_time(.025)
			if trip.location=="":break
		check(trip.location=="" and trip.foot.distance_to(g.local_spots.north_e.p)<1.,"she uses the eastern gate to go home")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("MOTHER_MARKET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
