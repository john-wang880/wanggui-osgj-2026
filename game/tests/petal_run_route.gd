extends "res://tests/paper_current_route.gd"

func collect(i: int) -> void:
	var pool = g.paper_current
	var flowers = pool.petals
	for attempt in 60:
		if flowers.mask & (1 << i) or pool.phase != pool.Phase.AFLOAT: break
		var delta: Vector2 = flowers.centre(i) - pool.boat
		var aim: Vector2 = (delta - pool.speed*.35 - Vector2(17,0)).normalized()
		mouse(pool.boat,true)
		mouse(pool.boat+aim*86.,false)
		glide(.325)
	check((flowers.mask & (1 << i)) != 0,"steer through flower %d with a series of strokes"%i)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("petals-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("和豆子折纸船")
	choose_at("douzi","把鱼纹纸角递给他")
	tap(KEY_E)
	tap(KEY_E)
	tap(KEY_F)
	var pool = g.paper_current
	tap(KEY_F)
	check(pool.phase==pool.Phase.IN_HAND,"plain launch until a first catch")
	tap(KEY_E)
	guide_into_sieve()
	tap(KEY_SPACE)
	glide(.85)
	check(pool.offers_petals(g),"catch unlocks a choice")
	await capture("again")
	click_book(pool.Art.PETALS.get_center())
	var flowers = pool.petals
	check(flowers.active and flowers.mask==0,"choose a fresh trip")
	click_book(flowers.centre(1))
	glide(.65)
	check(flowers.mask==0,"touching a distant petal does not pick it up")
	await capture("flowers")
	collect(0)
	check(flowers.count_petals()==1 and not g.notes.has("petal_boat"),"first cargo")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var still: Vector2 = flowers.centre(2)
	glide(1.5)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(still==flowers.centre(2),"flowers rest with the hull")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	pick("存档并回标题")
	g.writer.poll(true)
	g.hush()
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.32).timeout
	spawn()
	pick("水街片段")
	pick("和豆子折纸船")
	choose_at("douzi","陪豆子到水边放纸船")
	pool = g.paper_current
	flowers = pool.petals
	check(flowers.active and flowers.mask==1 and still.distance_to(flowers.centre(2))<1,"resume this bank and its one flower")
	await capture("one")
	collect(1)
	await capture("two")
	collect(2)
	check(flowers.mask==flowers.FULL and not g.notes.has("petal_boat"),"must land the cargo")
	await capture("three")
	guide_into_sieve()
	click_book(pool.BASKET)
	glide(1.)
	check(g.notes.count("petal_boat")==1 and g.Notebook.entry(g,"petal_boat")[2]=="mill" and not g.world.has("petal_run_mill"),"three delivered together")
	await capture("landed")
	click_book(pool.Art.PAGE.get_center())
	check(g.screen=="journal" and g.current_note()=="petal_boat" and g.Notebook.text_for(g,"petal_boat").contains("最小那瓣"),"open the real keepsake page")
	await capture("book")
	tap(KEY_TAB)
	check(g.screen=="walk","return to the bank")
	choose_at("douzi","陪豆子到水边放纸船")
	tap(KEY_F)
	collect(0)
	tap(KEY_R)
	check(flowers.active and flowers.mask==0,"retry clears cargo but keeps the challenge")
	guide_into_sieve()
	tap(KEY_SPACE)
	check(pool.phase==pool.Phase.CAUGHT and pool.words.contains("水里还有") and g.notes.count("petal_boat")==1,"an early catch counts as a normal catch")
	tap(KEY_R)
	check(not flowers.active,"ordinary launch still available")
	g.hush()
	g.writer.poll(true)
	await create_timer(.26).timeout
	cleanup()
	await create_timer(.32).timeout
	print("PETAL_RUN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
