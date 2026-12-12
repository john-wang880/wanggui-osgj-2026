extends "res://tests/quote_pair_route.gd"

func test_threads(page) -> void:
	var pair=page.pair
	for start in 4:
		for end in 4:
			if start==end:continue
			var old:Array=pair.marked.duplicate()
			mouse(pair.clip(start).get_center(),true)
			lift_at(pair.clip(end).get_center())
			var preview:String=pair.thought(page.question)
			check(pair.held==start and pair.hover==end and pair.marked==old,"preview before release")
			mouse(pair.clip(end).get_center(),false)
			check(pair.held<0 and pair.marked==[start,end] and preview==pair.thought(page.question),"keep two endpoints in either order")
			if start==0 and end==3:await capture(page.question+"-across")
			if start==1 and end==2:await capture(page.question+"-reverse")
			if start==0 and end==1:await capture(page.question+"-one")
	var old:Array=pair.marked.duplicate()
	for how in ["esc","focus","margin"]:
		mouse(pair.clip(1).get_center(),true)
		lift_at(Vector2(526,260))
		if how=="esc":
			await capture(page.question+"-lift")
			tap(KEY_ESCAPE)
		if how=="focus":
			g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		mouse(page.ANSWERS[1].get_center(),false)
		check(not page.question.is_empty() and pair.held<0 and pair.marked==old,"no drop onto answer by "+how)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("thread-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	question_at("mother","问爹几时离的家")
	tap(KEY_B)
	pin(0,0)
	tap(KEY_ESCAPE)
	finish_talk()
	use("exit")
	question_at("boatwoman","问起西渡的木托")
	tap(KEY_B)
	pin(1,1)
	tap(KEY_F)
	var page=g.testimony
	await test_threads(page)
	tap(KEY_E)
	check(page.question=="west" and not page.pair.doubt.is_empty() and page.pair.marked==[3,2] and not g.notes.has("witness_west"),"reconsider in place")
	await capture("why")
	drag_piece(page.pair.clip(3).get_center(),page.pair.clip(0).get_center())
	check(page.pair.doubt.is_empty() and page.pair.marked==[3,0],"new evidence replaces the prompt")
	click_book(page.ANSWERS[1].get_center())
	check(g.notes.has("witness_west"),"judge without reopening")
	tap(KEY_ESCAPE)
	finish_talk()
	use("tea")
	question_at("teaman","问桥东的响声")
	tap(KEY_B)
	pin(2,3)
	tap(KEY_F)
	check(page.question=="east" and page.pair.marked.is_empty(),"separate page")
	await test_threads(page)
	click_book(page.ANSWERS[1].get_center())
	check(page.question=="east" and not g.notes.has("witness_east") and page.pair.marked==[3,2],"keep east evidence")
	tap(KEY_UP)
	tap(KEY_ENTER)
	check(g.notes.count("witness_east")==1,"keyboard retry")
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.3).timeout
	print("QUOTE_THREAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
