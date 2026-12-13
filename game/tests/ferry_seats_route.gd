extends "res://tests/mill_route.gd"

func click_seat(i:int)->void:
	var seats=g.ferry_seats
	click_serving(seats.boat_frame()*(seats.BENCHES[i]-Vector2(0,25)))

func swap_seats(a:int,b:int)->void:
	click_seat(a);click_seat(b);g._process(.5)

func board()->void:choose_at("boatwoman","我来安排船上的座位")

func start_from(at:String,id:String)->void:
	chapter_file=dest.path_join(id+"-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(at,chapter_file)==OK,"read boarding save")
	spawn();tap(KEY_ENTER);board()
	check(g.screen=="ferry_seats","enter at Shen's boat from the title screen")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	start_from(args[1],"fore")
	await capture("石阶旁的四个座")
	tap(KEY_F);check(g.screen=="ferry_seats" and g.ferry_seats.words.contains("娘"),"child needs to reach mother")
	swap_seats(2,3);swap_seats(1,2);tap(KEY_F)
	check(g.screen=="ferry_seats" and g.ferry_seats.words.contains("膝"),"father needs a handhold to extend his leg")
	tap(KEY_ESCAPE);pause_reload();board()
	check(g.ferry_seats.seats==["chengsu","douzi","father","basket"],"return to the last arrangement")
	swap_seats(0,2);swap_seats(1,2)
	click_serving(g.ferry_seats.CAST_OFF.get_center())
	check(g.screen=="ferry_seats" and g.ferry_seats.words.contains("船头压水"),"adjacency alone does not trim the hull")
	await capture("船头低了半掌")
	tap(KEY_E);tap(KEY_LEFT);tap(KEY_E);g._process(.6)
	check(g.ferry_seats.seats==["father","douzi","chengsu","basket"] and g.ferry_seats.snag()=="","keyboard swaps trim the hull")
	await capture("挨着娘坐")
	tap(KEY_F)
	check(g.screen=="crossing" and g.world.get("ferry_seating",[])==["father","douzi","chengsu","basket"] and not g.world.has("ferry_seat_draft"),"cast off with real seats")
	g._process(2);g._process(4);finish_talk()
	approach("chengsu");tap(KEY_E)
	var row:int=g.menu_items().find("说几句话")
	if row>=0:
		while g.focus!=row:tap(KEY_S)
		tap(KEY_E)
	check(g.room=="street" and str(g.lines).contains("袖口"),"dock conversation remembers the side where Douzi sat")
	finish_talk();g.writer.poll(true);cleanup()
	start_from(args[1],"aft")
	swap_seats(1,3);click_serving(g.ferry_seats.CAST_OFF.get_center())
	check(g.screen=="crossing" and g.world.get("ferry_seating",[])==["chengsu","douzi","basket","father"],"father can also brace himself against canopy")
	g.writer.poll(true);cleanup()
	# A long synchronous replay can consume the timer in one frame. Give
	# the audio driver time to release both the river and the final stroke.
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_SEATS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
