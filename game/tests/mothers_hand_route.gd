extends "res://tests/market_lock_route.gd"

func stroll(at:Vector2)->void:
	# The ordinary pointer follows the real ground. Allow the bridge conversation
	# to interrupt it without advancing the player's footsteps during speech.
	ground(at)
	for i in 750:
		g._physics_process(.025);g._process(.025)
		if g.screen=="talk" or not g.scene_walk.destination.is_finite():break
		if g.room=="street" and g.mother_walk.mode=="hand":
			check(g.Map.on_floor("street",g.mother_walk.foot,g.world),"mother keeps a foot on the causeway")
			if not failures.is_empty():break

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("mothers-hand-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.3)
	var trip=g.mother_walk;var hand=trip.hand
	tap(KEY_U);check(not hand.joined(g),"must first come close enough to reach her")
	approach("mother");click_book(hand.BUTTON.get_center());walk_time(.7)
	check(hand.joined(g) and g.hero.distance_to(trip.foot)<42,"click her illustrated hand prompt from a fresh home")
	stroll(Vector2(392,641));walk_time(.5)
	check(g.hero.distance_to(Vector2(392,641))<4 and trip.foot.distance_to(g.hero)<41,"choose an original path through the room together")
	await capture("牵起娘的手穿过家门")
	var together:Vector2=trip.foot
	await reenter();trip=g.mother_walk;hand=trip.hand
	check(hand.joined(g) and trip.foot.distance_to(together)<1,"continue with the same hand and foot position")
	tap(KEY_U);var waited:Vector2=trip.foot
	stroll(Vector2(400,790));walk_time(1.5);tap(KEY_U)
	check(trip.mode=="waiting" and trip.foot==waited,"she waits exactly where we let go and cannot be summoned from afar")
	await reenter();trip=g.mother_walk;hand=trip.hand
	check(trip.mode=="waiting" and trip.foot==waited,"return to a save with mother waiting in place")
	use("exit");check(not g.local_spots.has("mother"),"leaving her at home does not move her through the doorway")
	use("home");approach("mother");tap(KEY_U);walk_time(.4)
	use("exit");walk_time(.4)
	check(hand.joined(g) and g.local_spots.has("mother") and trip.foot.distance_to(g.hero)<42,"walk out holding hands onto the same bank")
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(731,523))
	check(g.notes.has("hand_bridge") and g.screen=="talk","deciding to go to the bridge lets mother remember counting its stones")
	finish_talk();walk_time(.3)
	await capture("带娘走上小时候数过的柳桥")
	tap(KEY_U);waited=trip.foot
	await reenter();trip=g.mother_walk;hand=trip.hand
	check(trip.mode=="waiting" and trip.foot.distance_to(waited)<.5 and g.notes.has("hand_bridge"),"both the bridge memory and her exact standing place survive return")
	use("home");check(not g.local_spots.has("mother"),"no duplicate mother inside the house while she waits on the bridge")
	use("exit");approach("mother");tap(KEY_U);walk_time(.5)
	stroll(Vector2(566,518));stroll(Vector2(491,550));stroll(Vector2(497,601));stroll(Vector2(476,659))
	walk_time(.8)
	check(g.notes.has("hand_to_ferry") and trip.mode=="watch" and trip.on_step(g),"leading her to the real low step opens river traffic")
	wait_for_boat(0);tap(KEY_C);walk_time(2.9);tap(KEY_C);finish_talk()
	check(g.notes.has("greens_boat") and g.market_lock.offer(g),"the real passing boat still takes a question after the player-led walk")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	if failures.is_empty():
		chapter_file=dest.path_join("mother-homeward-%d.cfg"%Time.get_ticks_usec())
		spawn();tap(KEY_ENTER);choose_at("mother","牵娘的手，我来带路");use("exit")
		stroll(Vector2(421,516));stroll(Vector2(614,518));walk_time(.65)
		# She keeps walking at our shoulder. Select her from the nearby people
		# and objects instead of approaching the point she just walked past.
		for i in g.hotspots.size():
			if g.closest().get("id","")=="mother":break
			tap(KEY_F)
		tap(KEY_E);pick("我自己去找，娘先回家吧");trip=g.mother_walk
		check(trip.mode=="homeward","she can take her own route home from a detour")
		for i in 1300:
			walk_time(.025)
			if trip.location=="":break
		check(not g.local_spots.has("mother"),"she reaches the actual home doorway before leaving the street")
		use("home");check(g.local_spots.has("mother") and g.local_spots.mother.p==trip.HOME[0],"she is back beside the table")
		g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("MOTHERS_HAND ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
