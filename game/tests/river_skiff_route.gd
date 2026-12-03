extends "res://tests/west_pointer_route.gd"

func glide(seconds:float)->void:
	for i in ceili(seconds*40):g._process(.025)

func paddle_to(p:Vector2,painted_pier:=Vector2.INF)->void:
	click_book(painted_pier if painted_pier.is_finite() else p)
	glide(12)
	check(g.skiff.pos.distance_to(p)<20,"reach the chosen water beside "+str(p))

func tied_at(i:int)->void:
	check(g.room==g.skiff.ROOMS[i] and g.screen=="walk" and g.can_stand(g.hero),"land on walkable pavement at "+str(i))
	check(not g.world.has("skiff_afloat") and g.local_spots.has("river_skiff") and g.skiff.dock(g.world)==i,"the physical hull waits at this bank")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("river-skiff-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	check(g.screen=="river_skiff" and g.skiff.nearby()==0,"a fresh player can launch at Shen's red post")
	if g.screen=="river_skiff":
		await capture("一桨分两岸")
		click_book(Vector2(110,94));check(g.skiff.words.contains("落") or g.skiff.words.contains("地"),"the dye house cannot be rowed through")
		var start:Vector2=g.skiff.pos
		key(KEY_RIGHT,true);glide(.3);key(KEY_RIGHT,false)
		key(KEY_UP,true);glide(1.4);key(KEY_UP,false)
		check(start.distance_to(g.skiff.pos)>65 and g.skiff.nearby()<0,"paddle and turn with the keyboard")
		tap(KEY_E);check(g.screen=="river_skiff" and g.skiff.words.contains("离岸"),"cannot step out in open water")
		await capture("两岸都看得见")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		var still:Vector2=g.skiff.pos;glide(.6);check(g.skiff.pos==still and g.skiff.held.is_empty(),"losing focus rests the oars")
		tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();spawn();tap(KEY_ENTER)
		check(g.screen=="river_skiff" and g.skiff.pos.distance_to(still)<1,"continue from the title at the moored midstream position")
		paddle_to(g.skiff.BERTHS[2]);await capture("看见听鸟棚的芦花");click_book(g.skiff.LAND.get_center());tied_at(2)
		choose_at("blind","靠着棚柱静静看水面");check(g.screen=="reed_hide","disembark directly into an existing playable activity")
		tap(KEY_ESCAPE);approach("river_skiff")
		check(g.scene_walk.target_at(g,g.skiff.TIED[2])=="river_skiff","the boat painted at the reed bank can be clicked")
		point_world(g.skiff.TIED[2]);check(g.screen=="river_skiff","board by clicking the physical hull")
		paddle_to(g.skiff.BERTHS[1],Vector2(169,146));tap(KEY_E);tied_at(1);await capture("小划子系在南市")
		use("north_w");check(g.room=="street" and not g.local_spots.has("river_skiff"),"returning on foot cannot duplicate the boat")
		choose_at("boatwoman","问起那条小划子");check(g.screen=="walk" and g.skiff.dock(g.world)==1,"Shen remembers which shore holds the skiff")
		use("south_w");approach("river_skiff");tap(KEY_E);paddle_to(g.skiff.BERTHS[0]);tap(KEY_E);tied_at(0)
		tap(KEY_E)
		click_book(g.skiff.PAUSE.get_center())
		check(g.screen=="skiff_pause","a mouse player can pause even next to the dock")
		pick("继续划船");tap(KEY_E)
		check(not g.world.get("met_father",false) and not g.world.lamp,"the river trip leaves the search for father playable")
	if failures.is_empty():
		tap(KEY_ESCAPE);pick("存档并回标题");pick("水街片段");pick("接一家人回西渡");choose_at("boatwoman","可以接人了")
		tap(KEY_E);finish_talk();choose_at("father","陪爹沿岸走走")
		choose_at("boatwoman","借小划子认水路");check(g.walking_with_father() and g.screen=="river_skiff","father rides with his daughter")
		paddle_to(g.skiff.BERTHS[1]);tap(KEY_E)
		check(g.room=="market" and g.walking_with_father() and g.can_stand(g.follow_foot),"father disembarks at the new town bank")
	g.hush();g.writer.poll(true);await create_timer(.30).timeout;cleanup();await create_timer(.25).timeout
	print("RIVER_SKIFF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
