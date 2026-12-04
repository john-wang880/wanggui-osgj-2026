extends "res://tests/stone_skip_route.gd"

func rest_water()->void:
	for i in 500:
		g._process(1./90.)
		if not g.skipping.flying and g.skipping.ripples.is_empty() and g.skipping.boat.speed.length()<.2:return

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("stone-boat-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");var stones=g.skipping;var boat=stones.boat
	approach(stones.ID);g._process(.3);point_world(stones.PROP.get_center())
	click_book(boat.SHELF_BOAT.get_center())
	check(g.screen=="stone_skip" and boat.active and not boat.arrived,"walk from home and start the boat game by picking stones off the ledge")
	flow(4.);check(boat.pos==boat.START and boat.throws==0,"a still boat never advances toward the flags")
	var first:Vector2=boat.pos
	tap(KEY_3);click_book(first+Vector2(31,0))
	rest_water();check(boat.pos.x<first.x-12 and boat.throws==1,"a real ring from the far side pushes the boat away from the gate")
	var reverse:Vector2=boat.pos
	tap(KEY_LEFT);tap(KEY_SPACE);check(stones.flying and boat.throws==2,"keyboard can aim and launch the next stone")
	flow(.10);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stop_z:float=stones.depth;var stop_p:Vector2=boat.pos
	flow(1.);check(stones.depth==stop_z and boat.pos==stop_p,"unfocused water and the in-flight stone freeze together")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter()
	approach(stones.ID);tap(KEY_E);tap(KEY_G);stones=g.skipping;boat=stones.boat
	check(stones.flying and absf(stones.depth-stop_z)<.01 and boat.pos.distance_to(stop_p)<.1 and boat.throws==2,"re-enter the actual throw after a restart with its inertia and counter")
	rest_water();click_book(Vector2(780,266));rest_water()
	check(boat.pos.distance_to(reverse)<180. and boat.throws==3 and not g.notes.has("skip_paper_gate"),"a distant miss never marks the finish")
	var saved_shot:=false
	for i in 20:
		if boat.arrived:break
		var delta:Vector2=Vector2(boat.FAR_REED.x+6,(boat.FAR_REED.y+boat.NEAR_REED.y)*.5)-boat.pos
		var away:=Vector2(delta.x/120.,delta.y/47.).normalized()
		var splash:Vector2=boat.pos-away*Vector2(26,26*.24)
		click_book(splash);flow(.58)
		if not saved_shot:
			await capture("石片落在船侧，水纹把纸船推向苇门");saved_shot=true
		rest_water()
	check(boat.arrived and boat.pos.x>=boat.FAR_REED.x and boat.pos.y>boat.FAR_REED.y and boat.pos.y<boat.NEAR_REED.y,"send the boat through the actual gap, final position "+str(boat.pos))
	check(g.notes.count("skip_paper_gate")==1 and g.world.get("skip_paper_best",0)==boat.throws and not g.world.has("skip_best") and not g.notes.has("skipping_arch"),"only the finished paper-boat run sets its own best")
	await capture("纸船穿过了水上的两面红旗")
	var best=boat.throws
	click_book(boat.AGAIN.get_center());flow(.3)
	check(not boat.arrived and boat.pos==boat.START and boat.throws==0 and int(g.world.skip_paper_best)==best,"restart a fresh boat while keeping the actual best count")
	tap(KEY_ESCAPE);drag_piece(stones.SHELF[0],Vector2(590,206));settle()
	check(stones.passed and g.notes.has("skipping_arch") and g.notes.count("skip_paper_gate")==1,"return to ordinary skipping and still play the original arch")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("SKIP_PAPER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
