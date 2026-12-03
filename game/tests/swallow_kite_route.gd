extends "res://tests/eaves_garden_route.gd"

func moments(frames:int)->void:
	for i in frames:
		g._physics_process(1./60.);g._process(1./60.)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("fly-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	var kite=g.kite
	approach(kite.ID);g._process(.5)
	check(g.scene_walk.target_at(g,kite.PROP.get_center())==kite.ID,"a painted swallow rests against the west bridge rail")
	point_world(kite.PROP.get_center());finish_talk()
	check(g.active=="kite" and not g.local_spots.has(kite.ID) and g.carried_items().has(kite.ITEM),"borrow the real kite before the family has even visited the boat")
	walk(Vector2(430,505));key(KEY_SPACE,true);moments(75);key(KEY_SPACE,false)
	check(kite.cord>140 and kite.height<12 and not g.notes.has("kite_span"),"merely unspooling under the eaves never launches the swallow")
	mouse(kite.REEL_IN.get_center(),true);moments(22);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(Vector2.ZERO,false)
	var stopped:float=kite.cord;moments(35)
	check(kite.winding==0 and is_equal_approx(kite.cord,stopped),"losing the window releases the winder wherever the pointer was")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);key(KEY_Z,true);moments(74);key(KEY_Z,false)
	check(is_equal_approx(kite.cord,kite.SHORT),"the reel physically takes up the loose cord")
	walk(Vector2(556,513));moments(20)
	key(KEY_D,true);moments(13)
	check(kite.height>2 and kite.cord==kite.SHORT,"running into the wind first lifts the nose on the short line")
	key(KEY_SPACE,true);moments(67);key(KEY_SPACE,false);key(KEY_D,false)
	check(g.hero.x>710 and g.hero.x<895 and kite.height>100 and g.notes.has("kite_span"),"release line while moving into the bridge wind and clear the willow")
	await capture("阿澄牵着纸燕跑过柳桥")
	var old_height:float=kite.height;var length:float=kite.cord
	await reenter();kite=g.kite
	check(g.active=="kite" and absf(kite.height-old_height)<1 and absf(kite.cord-length)<1 and not g.local_spots.has(kite.ID),"the same kite stays at the same height and line length across a restart")
	mouse(kite.REEL_IN.get_center(),true);moments(90);mouse(kite.REEL_IN.get_center(),false)
	check(kite.height<=kite.SHORT and kite.cord==kite.SHORT,"reeling brings a flying kite down to hand height")
	use("home");check(kite.height==0 and not g.world.has("kite_flight") and g.carried_items().has(kite.ITEM),"carry it folded through the real home doorway")
	question_at("mother","问娘窗里有没有看见纸燕")
	check(g.screen=="talk" and g.speaker=="阿芸" and g.lines[0].contains("红尾巴"),"Ma really noticed the flight above the willow")
	finish_talk();use("exit");tap(KEY_Q)
	var i:int=g.carried_items().find(kite.ITEM)
	while g.focus!=i:tap(KEY_S)
	tap(KEY_1);tap(KEY_Q);tap(KEY_1)
	check(g.screen=="walk" and g.active=="kite" and kite.cord==kite.SHORT,"the same kite works from the bag or either quick loop")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("SWALLOW_KITE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
