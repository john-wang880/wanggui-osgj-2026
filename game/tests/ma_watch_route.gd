extends "res://tests/scarf_signal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await doorstep("home")
	tap(KEY_2);walk_time(3.55)
	var trip=g.mother_walk
	wait_for_boat(0)
	tap(KEY_C);walk_time(3.42);tap(KEY_C);walk_time(.28);finish_talk();walk_time(.33)
	tap(KEY_J);walk_time(4.14)
	await swatch("bank")
	tap(KEY_Y)
	walk_time(.15);await swatch("choice")
	check(g.greeting.reply.opened and g.greeting.speaker=="mother","Ma can keep an eye out for one of the crews")
	if failures.is_empty():
		tap(KEY_1);walk_time(.2)
		check(trip.watch_cargo==0,"requested vegetables")
		await reenter();g.set_process(false);trip=g.mother_walk
		walk_time(.24)
		check(trip.watch_cargo==0,"resume the wait after a restart")
		await swatch("greens")
		walk_time(7.)
		check(trip.mode=="watch" and trip.kind()==1 and not g.notes.has("bamboo_boat"),"the bamboo boat passes without stopping")
		for i in 650:
			if trip.mode=="coming":break
			walk_time(.035)
		check(trip.ma_raised and trip.raised>0. and trip.watch_cargo<0,"only Ma waves and only once")
		walk_time(.25)
		await swatch("signal")
		walk_time(3.1)
		check(trip.kind()==0 and trip.mode=="tied" and not g.notes.has("scarf_berth"),"Mother's wave brings only the named boat")
		await swatch("moored")
	await done_bank()
	if failures.is_empty():
		await doorstep("other")
		tap(KEY_2);walk_time(3.55)
		trip=g.mother_walk
		wait_for_boat(0);tap(KEY_C);walk_time(3.42);tap(KEY_C);walk_time(.28);finish_talk();walk_time(.33)
		tap(KEY_J);walk_time(4.14);tap(KEY_Y)
		var reply=g.greeting.reply
		click_book(reply.row(g,0).get_center());walk_time(.18)
		tap(KEY_Y)
		walk_time(.15);await swatch("take")
		click_book(reply.row(g,0).get_center());walk_time(.18)
		check(trip.watch_cargo<0,"choose to raise the scarf yourself")
		walk_time(3.4)
		tap(KEY_Y);tap(KEY_1);walk_time(.13)
		tap(KEY_J);walk_time(.3)
		check(g.screen=="hail_scarf" and trip.watch_cargo<0,"take the cloth yourself in the close-up")
		tap(KEY_ESCAPE);walk_time(.2)
		tap(KEY_Y);tap(KEY_2);walk_time(.19)
		for i in 750:
			if trip.mode=="tied":break
			walk_time(.045)
		check(trip.mode=="tied" and trip.kind()==1 and not g.notes.has("bamboo_boat"),"the carrier still has to be asked")
		await swatch("bamboo")
		tap(KEY_C);finish_talk();walk_time(.21)
		check(g.bamboo_inlet.offer(g),"the carrier can take you to the inlet")
		await done_bank()
	print("MA_WATCH ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
