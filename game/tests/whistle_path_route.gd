extends "res://tests/mothers_hand_route.gd"

func slide(w) -> void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*w.HIGH
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(e,true)

func breath(code: Key, span: float) -> void:
	key(code,true)
	walk_time(span)
	key(code,false)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("mother-call-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	walk_time(.3)
	var w = g.whistle
	var trip = g.mother_walk
	point_world(w.BED.get_center())
	finish_talk()
	approach("mother")
	tap(KEY_U)
	walk_time(.6)
	stroll(Vector2(337,601))
	walk_time(.55)
	check(trip.hand.joined(g) and w.available(g), "walk to the other side of the room with the whistle")
	tap(KEY_U)
	var before: Vector2 = trip.foot
	var target := before + 2.*(Vector2(303,700)-before)
	check(not trip.hand.links.clear(g,before,target,trip.hand.people),"the bench blocks a straight line")
	stroll(target)
	walk_time(.4)
	check(g.hero.distance_to(target)<4 and trip.foot==before,"she waits while the player goes around the bench")
	var site: Vector2 = g.hero
	await capture("wait")
	breath(KEY_X,.35)
	breath(KEY_Z,.35)
	walk_time(2.7)
	check(trip.foot==before and not trip.whistle_path.target.is_finite(),"the reply is not the family call")
	mouse(w.LOW,true)
	walk_time(.5)
	slide(w)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(w.HIGH,false)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(1.6)
	check(w.held==-1 and trip.foot==before,"interrupted slide, no spurious request")
	mouse(w.LOW,true)
	walk_time(.36)
	await capture("low")
	slide(w)
	walk_time(.55)
	check(w.held==1 and w.answering_low,"slide into the high note without releasing the finger")
	await capture("high")
	mouse(w.HIGH,false)
	walk_time(.76)
	check(w.listener=="mother" and trip.foot==before,"she waits until she has answered")
	await capture("answer")
	for i in 450:
		walk_time(.025)
		if trip.foot.distance_to(before)>31: break
	check(trip.whistle_path.target==site and trip.foot.distance_to(before)>31,"walk around the stool")
	await capture("approach")
	var here: Vector2 = trip.foot
	await reenter()
	trip=g.mother_walk
	w=g.whistle
	check(trip.whistle_path.target.distance_to(site)<1 and trip.foot.distance_to(here)<1 and w.held==-1 and not w.playing,"a mid-walk save remembers footsteps, not sounding notes")
	key(KEY_D,true)
	walk_time(.68)
	key(KEY_D,false)
	for i in 650:
		var previous: Vector2 = trip.foot
		walk_time(.025)
		check(g.Map.on_floor("home",trip.foot,g.world) and trip.foot.distance_to(previous)<3.,"step stays on real ground")
		if not trip.whistle_path.target.is_finite() or not failures.is_empty(): break
	check(trip.foot.distance_to(site)<41 and trip.foot.distance_to(g.hero)>85 and trip.mode=="waiting","arrive at the sound, not the player's new position")
	await capture("arrival")
	breath(KEY_Z,.61)
	walk_time(.14)
	breath(KEY_X,.65)
	walk_time(5.2)
	check(trip.hand.can_offer(g) and not trip.hand.joined(g) and not g.notes.has("whistle_father"),"a second keyboard call brings her within reach, with no forced action")
	tap(KEY_U)
	check(trip.hand.joined(g) and not trip.whistle_path.target.is_finite(),"take her hand again")
	await capture("together")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("WHISTLE_PATH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
