extends "res://tests/scarf_signal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await doorstep("start")
	tap(KEY_2);walk_time(3.65)
	var trip=g.mother_walk
	wait_for_boat(0)
	tap(KEY_C);walk_time(3.4)
	await swatch("berth")
	check(g.notice_time<=0. and g.greeting.speaker=="mother" and "阿婆" in g.greeting.words,"only Ma speaks to introduce the woman with vegetables")
	var w=g.prompts
	var spot:Dictionary=w.active_spot(g)
	var choices:Array=w.layout(g.renderer,g,spot)
	g.scene_walk.hover_id=spot.id
	check(choices==w.layout(g.renderer,g,spot),"pointing at a stone keeps the actions in place")
	g.scene_walk.hover_id=""
	if choices.size()==2:
		check(choices[0].box.end.x<choices[1].box.position.x and choices[0].box.position.y==choices[1].box.position.y,"both alternatives share a narrow line")
		for item in choices:
			check(w.hit(g.renderer,g,item.box.get_center())==item.code,"collapsed choices accept taps on their visible labels")
		click_book(choices[1].box.get_center());walk_time(.12)
		await swatch("target")
		check(g.closest().id!=spot.id and trip.mode=="tied","can still choose the skiff")
	else:check(false,"ordinary step and skiff are both available")
	tap(KEY_C);finish_talk();walk_time(.25)
	await swatch("board")
	check(g.market_lock.offer(g) and not g.world.has("market_passage"),"room to decide")
	tap(KEY_T);walk_time(.22)
	check(g.screen=="market_lock","the trip is still available")
	await done_bank()
	if failures.is_empty():
		await doorstep("second")
		tap(KEY_2);walk_time(3.5)
		wait_for_boat(1)
		tap(KEY_C);walk_time(3.4)
		check(g.notice_time<=0. and g.greeting.speaker=="mother" and "竹子" in g.greeting.words,"ask the bamboo carrier where he is headed")
		await swatch("bamboo")
		tap(KEY_C);finish_talk();walk_time(.24)
		check(g.bamboo_inlet.offer(g),"bamboo inlet is still open")
		await swatch("offer")
		await done_bank()
	print("BERTH_WORDS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
