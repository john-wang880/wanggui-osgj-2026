extends "res://tests/river_skiff_route.gd"

func guide_into_sieve()->void:
	var pool=g.paper_current
	for i in 90:
		if pool.phase!=pool.Phase.AFLOAT or pool.inside_sieve():break
		var lead:Vector2=pool.BASKET-pool.boat
		# Read the moving boat, then touch the water on the opposite side.
		var aim:=Vector2(1,clampf(lead.y/63,-2.4,2.4)).normalized()
		click_book(pool.boat-aim*35)
		glide(.31)
	check(pool.inside_sieve(),"guide the freely drifting boat over the submerged sieve")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("paper-run-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("和豆子折纸船")
	approach("douzi");tap(KEY_E)
	check(not g.menu_items().has("陪豆子到水边放纸船"),"an unfolded sheet is not a boat")
	pick("把鱼纹纸角递给他");tap(KEY_R);tap(KEY_E);tap(KEY_E);finish_talk()
	choose_at("douzi","陪豆子到水边放纸船")
	var pool=g.paper_current
	check(g.screen=="paper_current" and pool.phase==pool.Phase.IN_HAND,"reach the pool with the child's own fold")
	await capture("石阶上的鱼纹纸船")
	click_book(pool.boat);click_book(pool.BASKET)
	check(pool.words.contains("空筛") and not g.notes.has("caught_paper"),"lifting too soon brings up an empty sieve")
	click_book(pool.boat)
	check(pool.ripples.is_empty(),"touching the paper itself does not steer")
	glide(38)
	check(pool.phase==pool.Phase.IN_HAND and not g.notes.has("caught_paper"),"a straight unattended drift misses the catch and can be retried")
	tap(KEY_E)
	tap(KEY_UP);tap(KEY_E);glide(.1)
	check(pool.speed.length()<1,"the disturbance travels before pushing the hull")
	glide(.3);check(pool.speed.y>20,"a wave from above pushes the boat down")
	click_book(pool.boat-Vector2(37,27));await capture("两圈水纹送纸船")
	glide(.9);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var still:Vector2=pool.boat;glide(2)
	check(pool.resting and pool.boat==still,"backgrounding rests the little boat")
	click_book(pool.boat);check(not pool.resting,"a new gesture resumes play")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题")
	g.writer.poll(true);g.hush();await create_timer(.24).timeout;cleanup();spawn()
	pick("水街片段");pick("和豆子折纸船");choose_at("douzi","陪豆子到水边放纸船")
	pool=g.paper_current
	check(pool.phase==pool.Phase.AFLOAT and still.distance_to(pool.boat)<1,"resume the saved bank and boat position")
	guide_into_sieve();click_book(pool.BASKET)
	check(pool.phase==pool.Phase.CAUGHT and g.notes.count("caught_paper")==1 and pool.words.contains("船舷"),"the sieve catches the outside-fish fold")
	await capture("豆子接住了纸船")
	click_book(pool.HAND.get_center());guide_into_sieve();tap(KEY_SPACE)
	check(g.notes.count("caught_paper")==1,"a second launch keeps the same boat and a single memory")
	click_book(pool.BACK.get_center());tap(KEY_ESCAPE);pick("存档并回标题");pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","可以接人了");tap(KEY_E);finish_talk()
	choose_at("douzi","陪豆子到水边放纸船");pool=g.paper_current;tap(KEY_SPACE)
	guide_into_sieve();tap(KEY_SPACE)
	check(g.room=="street" and g.Notebook.entry(g,"caught_paper")[2]=="west" and pool.words.contains("船肚"),"a previously folded boat reaches the western sieve with its original face")
	g.hush();g.writer.poll(true);await create_timer(.28).timeout;cleanup();await create_timer(.28).timeout
	print("PAPER_CURRENT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
