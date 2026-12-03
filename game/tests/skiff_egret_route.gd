extends "res://tests/river_skiff_route.gd"

func look_at_bird()->void:
	var boat=g.skiff
	click_book(boat.deck.camera(boat)*(boat.bird.STOPS[boat.bird.perch]-Vector2(0,13)))

func until_feeding()->void:
	for i in 480:
		g._process(.025)
		if g.skiff.bird.quiet>=1.28:return
	check(false,"see the egret dip its head at "+str(g.skiff.bird.perch))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("bird-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走")
	point_world(Vector2(370,744));point_world(Vector2(380,854));point_world(Vector2(383,951))
	point_world(g.skiff.TIED[0]);key(KEY_LEFT,true);glide(2);key(KEY_LEFT,false);tap(KEY_E);tap(KEY_E)
	var boat=g.skiff;var bird=boat.bird
	check(g.screen=="river_skiff" and bird.perch==0 and not g.notes.has("skiff_egret"),"the bird is waiting before the new player's first stroke")
	var loud_slot:=chapter_file+".splash.cfg";g.hush();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,loud_slot)==OK,"preserve the real departure for the fast approach")
	look_at_bird();until_feeding()
	check(bird.perch==0 and g.world.get("egret_first_fish",-1)==0 and not g.notes.has("skiff_egret"),"quiet watching reveals the first fish without reporting a landing")
	await capture("西渡收桨看白鹭捕鱼")
	for i in 130:
		g._process(.025)
		if bird.perch==1:break
	check(bird.perch==1 and bird.flight<bird.FLIGHT,"the bird sets off from the driftwood")
	glide(.6);await capture("白翅飞过桃树石尖")
	tap(KEY_ESCAPE);pick("存档并回标题");g.writer.poll(true);g.hush();await create_timer(.3).timeout;cleanup();spawn();tap(KEY_ENTER)
	boat=g.skiff;bird=boat.bird
	check(g.screen=="river_skiff" and bird.perch==1 and g.world.get("egret_first_fish",-1)==0,"resume the boat and the last bird destination together")
	look_at_bird()
	for i in 480:
		g._process(.025)
		if boat.anchored:break
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);glide(5)
	check(bird.quiet==0 and bird.perch==1,"an unattended window cannot make a sighting")
	tap(KEY_R);until_feeding();glide(5)
	check(bird.perch==2 and bird.flight>=bird.FLIGHT,"the second flight leads to the real reed shelter")
	look_at_bird();until_feeding();glide(2.15)
	check(g.notes.count("skiff_egret")==1 and "西渡沉木边" in g.Notebook.text_for(g,"skiff_egret"),"the entry names the place where this player witnessed the first catch")
	paddle_to(boat.BERTHS[2]);tap(KEY_E);tied_at(2)
	choose_at("blind","靠着棚柱静静看水面")
	check(g.screen=="reed_hide" and g.reed_hide.origin==2 and "青石" in g.reed_hide.message,"from shore the same bird is at the blue stone")
	tap(KEY_ESCAPE);g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup()
	chapter_file=loud_slot;spawn();tap(KEY_ENTER);boat=g.skiff;bird=boat.bird
	paddle_to(Vector2(335,304));click_book(Vector2(249,312))
	for i in 200:
		g._process(.025)
		if bird.perch!=0:break
	check(bird.perch==1 and not g.world.has("egret_first_fish") and not g.notes.has("skiff_egret"),"rowing hard into the bird's shelter flushes it without a fish sighting")
	glide(3.8);look_at_bird();until_feeding()
	check(g.world.get("egret_first_fish",-1)==1,"a missed catch can be observed at a later stop")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("SKIFF_EGRET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
