extends "res://tests/mother_walk_route.gd"

func beats(seconds:float)->void:
	for i in ceili(seconds*60):g._process(1./60.)

func slide_to(t:float)->void:
	var s=g.bridge_listen
	var k:=KEY_RIGHT if t>s.ear else KEY_LEFT
	key(k,true);beats(absf(t-s.ear)/275.);key(k,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("stone-rail-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");point_world(Vector2(650,512));point_world(Vector2(742,480))
	check(g.screen=="walk" and g.knocking.listening,"reaching the rail first lets the child listen while walking")
	point_world(Vector2(742,480));var s=g.bridge_listen
	check(g.screen=="bridge_listen" and not g.knocking.listening,"touch the same painted stone a second time to lean over it")
	slide_to(s.WEST.x);key(KEY_SPACE,true);beats(3.7);key(KEY_SPACE,false)
	check(not g.notes.has("rail_pair") and not g.notes.has("plank"),"the separate metal ring cannot stand in for the pair")
	slide_to(s.DRAIN.x);key(KEY_SPACE,true);beats(3.0);key(KEY_SPACE,false)
	check(not g.notes.has("rail_pair"),"continuous water is a distinct false lead")
	var spot:=Vector2(740,424);mouse(spot,true)
	var move:=InputEventMouseMotion.new();move.position=g.renderer.get_global_transform_with_canvas()*Vector2(910,424);root.push_input(move,true);mouse(Vector2(910,424),false)
	check(s.ear>s.POST.x-120,"a real drag along the continuous rail brings the contact point farther east")
	slide_to(s.POST.x);beats(2.6)
	check(not g.notes.has("rail_pair"),"overlooking the east pile without touching the stone is not evidence")
	key(KEY_SPACE,true)
	for i in 140:
		g._process(1./60.)
		if s.first_at>0.:break
	check(s.first_at>0. and not g.notes.has("rail_pair"),"one physical impact alone is not a pair")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var stopped:float=s.age;beats(2.5)
	check(not s.held and s.age==stopped and not g.notes.has("rail_pair"),"changing window releases the hand and silences the close listen")
	key(KEY_SPACE,false);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);await reenter();approach("bridge");tap(KEY_L);s=g.bridge_listen
	check(g.screen=="bridge_listen" and absf(s.ear-s.POST.x)<6.,"a keyboard visitor returns to the same stretch of stone")
	mouse(Vector2(s.ear-s.offset(),426),true);beats(2.64)
	check(g.notes.count("rail_pair")==1 and g.notes.has("two_knocks") and not g.notes.has("plank"),"holding through two knocks locates the sound without inventing the cause")
	await capture("在柳桥东头的石栏下听见两次木声")
	var top:Vector2=g.hero
	mouse(Vector2(910,424),false);click_book(s.FOLLOW.get_center());arrive();check(g.screen=="bridge_trial" and g.hero.distance_squared_to(g.local_spots.plank.p)<g.REACH_SQUARED and g.hero.distance_to(top)>48.,"leave the rail and actually walk down to the existing pile experiment")
	if g.screen=="bridge_trial":
		var b=g.bridge_trial;mouse(b.wood_center(),true);beats(2.7);mouse(b.wood_center(),false);beats(2.7)
		check(g.notes.has("plank") and g.world.get("tested_bridge_wood",false),"the pair only becomes evidence for a wooden knock after making it stop and return")
		tap(KEY_ESCAPE);use("home");approach("mother");tap(KEY_E)
		check(g.menu_items().has("说起柳桥底下那两声"),"the witnessed experiment can be told to Ma through normal conversation")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("BRIDGE_LISTEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
