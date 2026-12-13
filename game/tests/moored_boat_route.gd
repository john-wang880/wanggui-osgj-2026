extends "res://tests/scarf_signal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for hull in 2:
		if not failures.is_empty():break
		await doorstep("walk"+str(hull))
		tap(KEY_2);walk_time(3.55)
		var trip=g.mother_walk
		wait_for_boat(hull)
		tap(KEY_C);walk_time(3.4)
		check(trip.mode=="tied" and trip.kind()==hull,"the selected boat is moored")
		await swatch("moored"+str(hull))
		var water:Vector2=trip.BERTH+Vector2(0,29)
		var bow:Vector2=trip.BERTH+Vector2(-59,-7)
		var pilot:Vector2=trip.BERTH+Vector2(40,-26)
		check(not trip.click_boat(g,water),"the water below the boat is not an invitation")
		check(not trip.click_boat(g,trip.BERTH+Vector2(0,-28)),"leave clear air above the cargo")
		if g.screen=="walk":
			ground(bow)
			check(g.screen=="talk" and g.notes.has("greens_boat" if hull==0 else "bamboo_boat"),"tap the actual bow to talk")
			await swatch("ask"+str(hull))
			finish_talk();walk_time(.3)
			check(trip.mode=="offer","conversation gives a choice")
			if trip.mode=="offer":
				ground(pilot)
				walk_time(.22)
				check(g.screen==("market_lock" if hull==0 else "bamboo_inlet"),"tap the boatman to accept the ride")
				await swatch("board"+str(hull))
		await done_bank()
	print("MOORED_BOAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
