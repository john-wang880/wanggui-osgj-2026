extends "res://tests/west_pointer_route.gd"

func paddle(k:Key,count:int)->void:
	key(k,true)
	for i in count:
		g._physics_process(1.0/60)
		g._process(1.0/60)
	key(k,false)

func click_water(where:Vector2)->void:
	click_book((where-g.cam)*g.zoom_factor)

func point_toward(where:Vector2,limit:int)->void:
	for i in limit:
		if g.hero.distance_to(where)<23:return
		var delta:Vector2=where-g.hero
		var k:Key=(KEY_D if delta.x>0 else KEY_A) if absf(delta.x)>absf(delta.y) else (KEY_S if delta.y>0 else KEY_W)
		paddle(k,6)
	check(g.hero.distance_to(where)<37,"reach a navigable channel waypoint "+str(where)+" from "+str(g.hero))

func cross_with_father(saved:String)->void:
	chapter_file=dest.path_join("punt-companion.cfg")
	check(DirAccess.copy_absolute(saved,chapter_file)==OK,"load a real ready-to-rescue save")
	spawn();tap(KEY_ENTER);choose_at("boatwoman","可以接人了");tap(KEY_ESCAPE);finish_talk()
	choose_at("father","陪爹沿岸走走");use("south_e");use("reed_e");use("punt_east")
	check(g.punt.aboard(g) and g.walking_with_father(),"board together on the return journey")
	paddle(KEY_A,88);check(g.follow_foot.distance_to(g.hero+Vector2(-29,-2))<.01,"the second passenger travels on the same deck")
	tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();tap(KEY_ENTER)
	check(g.punt.aboard(g) and g.follow_foot.distance_to(g.hero+Vector2(-29,-2))<.01,"restore both passengers mid-water")
	point_toward(Vector2(650,548),130);point_toward(Vector2(350,545),130);tap(KEY_E)
	check(g.walking_with_father() and g.can_stand(g.follow_foot) and g.can_stand(g.hero),"both feet land on the west pier")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("reed-punt-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");use("south_w");use("reed_e")
	approach("punt_east");g._process(.5);click_water(g.punt.BERTHS[1]);arrive()
	check(g.punt.aboard(g) and g.hero==g.punt.BERTHS[1],"step from the east pier onto the visible raft")
	if g.punt.aboard(g):
		click_water(g.hero+Vector2(-180,20))
		ticks(30);g._process(.5)
		check(g.hero.x<g.punt.BERTHS[1].x-35,"one mouse stroke moves the deck and the actor together")
		paddle(KEY_A,64)
		var at:Vector2=g.hero
		check(g.punt.nearest(at)==-1 and not g.can_stand(at),"floating between banks on ordinarily impassable water")
		tap(KEY_E);check(g.punt.aboard(g) and not g.notes.has("punt_landing"),"a mid-water step cannot become a landing")
		await capture("竹排滑出棚下的码头")
		tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		check(g.punt.aboard(g) and g.hero.distance_to(at)<.1,"resume aboard at the same point")
		paddle(KEY_W,200)
		check(g.hero.y>501 and g.punt.floatable(g.hero),"the floating bridge blocks northward strokes")
		point_toward(Vector2(650,548),130);point_toward(Vector2(350,545),130)
		click_book(g.punt.MOOR.get_center())
		check(not g.punt.aboard(g) and g.punt.dock(g.world)==0 and g.can_stand(g.hero),"moor on the west stone pier")
		check(g.notes.has("punt_landing") and g.Notebook.entry(g,"punt_landing")[3]=="punt_west","journal pins the actual arrival")
		use("punt_east");check(not g.punt.aboard(g),"a second raft cannot appear across the bay")
		use("punt_west");point_toward(Vector2(445,552),130);point_toward(Vector2(443,658),130)
		click_water(g.punt.POSTS[2]);check(not g.punt.aboard(g) and g.punt.dock(g.world)==2 and g.can_stand(g.hero),"third blue cloth post leads to the south embankment")
		check(g.notes.count("punt_landing")==1 and g.Notebook.entry(g,"punt_landing")[3]=="punt_west","the first route stays in the journal")
		await capture("南堤网架旁系好了竹排")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	for arg in args:
		if arg.begins_with("companion="):await cross_with_father(arg.trim_prefix("companion="))
	print("REED_PUNT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
