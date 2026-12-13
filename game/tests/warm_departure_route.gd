extends "res://tests/hearth_touch_route.gd"

func by_fire()->void:
	spawn();g.set_process(false);tap(KEY_ENTER);flow(.4);sit()
	drag_wrist(Vector2(453,316));flow(3.48);tap(KEY_R);flow(3.48)
	tap(KEY_U)
	check(g.screen=="hearth_cuff" and not g.mother_walk.hand.joined(g),"share the warmth before standing up together")
	drag_piece(g.hearth_cuff.fingertips(),g.hearth_cuff.MA)
	flow(.65)
	check(g.hearth_cuff.joined,"put both hands together")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for method in ["hand","key","alone"]:
		chapter_file=dest.path_join("walk-%s-%d.cfg"%[method,Time.get_ticks_usec()])
		by_fire()
		if method=="hand":
			await frame("hands")
			click_book(Vector2(343,325))
			check(g.screen=="hearth_cuff","the corner of a sleeve does not start a walk")
			click_book(Vector2(496,226))
		elif method=="key":tap(KEY_U)
		else:tap(KEY_E)
		flow(.24)
		if method=="alone":
			check(g.screen=="walk" and not g.mother_walk.hand.joined(g) and not g.told.has("warm_hand_walk"),"standing up on your own keeps the later invitation")
		else:
			check(g.screen=="walk" and g.mother_walk.hand.joined(g) and g.greeting.words.contains("还是热的"),"lead Ma from the hearth by "+method)
			if method=="hand":await frame("room")
			if failures.is_empty():
				await reenter();g.set_process(false);flow(.3)
				check(g.mother_walk.hand.joined(g) and g.told.has("warm_hand_walk"),"resume together without repeating the line")
				use("exit");flow(.5)
				check(g.room=="street" and g.mother_walk.hand.joined(g),"step onto the bank together")
				if method=="key":await frame("bank")
				tap(KEY_U)
				check(g.mother_walk.mode=="waiting","let go again at the door")
		g.hush();g.writer.poll(true);await create_timer(.25).timeout
		cleanup();await create_timer(.25).timeout
		if not failures.is_empty():break
	print("WARM_DEPARTURE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
