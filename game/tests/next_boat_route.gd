extends "res://tests/scarf_signal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await doorstep("home")
	tap(KEY_2);walk_time(3.7)
	var trip=g.mother_walk
	for n in 3:
		var cargo:=n%2
		wait_for_boat(cargo)
		tap(KEY_C);walk_time(3.3)
		tap(KEY_C);walk_time(.15);finish_talk();walk_time(.22)
		check(g.greeting.speaker!="mother","the question stops when the answer comes")
		await swatch("choose"+str(n))
		check(trip.mode=="offer" and trip.kind()==cargo,"wait for a real offer")
		if n==2:
			tap(KEY_T);walk_time(.1)
			check(g.screen=="market_lock","accept the next vegetable boat")
			break
		if n==0:tap(KEY_J)
		else:click_book(g.hailing_scarf.ENTER.get_center())
		walk_time(.45)
		check(g.screen=="walk" and trip.mode=="leaving" and not g.world.has("market_passage") and not g.world.has("bamboo_passage"),"wave one boat on without boarding it")
		if not failures.is_empty():break
		check(g.notes.has("greens_boat") and g.notes.has("bamboo_boat")==(n==1),"only keep what we heard")
		await swatch("wave"+str(n))
		if n==0:
			var pos:Vector2=trip.boat_position()
			await reenter();g.set_process(false);trip=g.mother_walk
			check(trip.mode=="leaving" and trip.boat_position().distance_to(pos)<2,"resume the same departing boat")
		walk_time(3.4)
		check(trip.mode=="watch" and trip.kind()!=cargo,"a different cargo comes downstream")
		await swatch("next"+str(n))
	await done_bank()
	print("NEXT_BOAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
