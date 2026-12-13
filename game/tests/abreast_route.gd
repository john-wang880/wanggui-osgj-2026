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
	var hand=trip.hand
	var feet:Vector2=trip.foot
	var stop:Vector2=g.hero
	for i in 48:
		g._physics_process(1./60.);g._process(1./60.)
		check(g.hero==stop and hand.links.clear(g,feet,trip.foot,hand.people),"two feet on the paving")
		check(feet.distance_to(trip.foot)<=3.13 and g.hero.distance_to(trip.foot)>=21.,"walk around, never through")
		feet=trip.foot
		if i==8:await capture("turn")
	check(hand.joined(g) and g.closest().get("id","")=="south_w","still at the entrance")
	check(trip.foot.x-stop.x>31. and not trip.moving,"faces no longer overlap after coming to rest")
	walk_time(.6);check(feet==trip.foot,"no rocking from side to side")
	await capture("corner")
	tap(KEY_E);walk_time(.4)
	check(g.room=="market" and hand.joined(g) and absf(g.hero.x-trip.foot.x)>30.,"both visible in the market")
	await capture("market")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("ABREAST ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
