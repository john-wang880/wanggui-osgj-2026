extends "res://tests/mothers_hand_route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("past-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.25)
	approach("mother");tap(KEY_U);use("exit");walk_time(.4)
	var trip=g.mother_walk
	var hand=trip.hand
	check(hand.joined(g),"hand in hand")
	var west:Vector2=g.local_spots.south_w.p
	check(walk(west,"south_w"),"use movement keys, without a pin")
	walk_time(.7)
	print("MANUAL ",g.hero," ",trip.mode," ",trip.foot)
	check(hand.joined(g) and not g.notes.has("hand_to_ferry"),"walking past does not start a boat visit")
	check(absf(trip.foot.x-g.hero.x)>=25. and absf(trip.foot.y-g.hero.y)<8.,"stand side by side on the narrow stones")
	await capture("past")
	if hand.joined(g):
		stroll(Vector2(476,659))
		walk_time(.14)
		check(hand.joined(g),"brief hesitation is still a walk")
		walk_time(.66)
		check(g.notes.has("hand_to_ferry") and trip.mode=="watch" and trip.on_step(g),"stop at the low steps to watch")
		print("BACK ",g.hero," ",trip.mode," ",trip.foot)
		await capture("wait")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("WALK_PAST ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
