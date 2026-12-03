extends "res://tests/mother_walk_route.gd"

func move_hand(at:Vector2)->void:
	var e:=InputEventMouseMotion.new();e.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(e,true)

func sit()->void:
	var name_:String="回炉边接着冲茶" if g.world.has("tea_counter_mix") else "借茶灶，冲一碗茶"
	choose_at("teaman",name_)
	check(g.screen=="tea_counter","the working tea stove opens through tea uncle's normal conversation")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("tea-counter-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("tea");sit()
	var tea=g.tea_counter
	tap(KEY_F);check(g.screen=="tea_counter" and not tea.own(g),"cannot serve an empty bowl")
	mouse(tea.GREEN.get_center(),true);move_hand(tea.CUP.get_center());mouse(tea.CUP.get_center(),false)
	check(tea.leaves==1,"pick up the rolled tea from the actual upper bamboo dish")
	mouse(tea.REST,true);move_hand(Vector2(810,350));walk_time(.9)
	check(tea.spill>.1 and tea.water<.01,"pouring the kettle outside the rim wets the table")
	move_hand(tea.CUP.get_center());walk_time(1.3)
	check(tea.water>.24 and tea.water<.58,"the water level rises when the painted spout reaches the bowl")
	await capture("在茶伯柜前提壶注水")
	mouse(tea.CUP.get_center(),false);walk_time(.25)
	key(KEY_W,true);walk_time(.25);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var pause_water:float=tea.water;var pause_steep:float=tea.steep
	walk_time(1.4);key(KEY_W,false)
	check(not tea.lifting and is_equal_approx(pause_water,tea.water) and is_equal_approx(pause_steep,tea.steep),"unfocused hands cannot fill or oversteep the cup")
	tap(KEY_ESCAPE);await reenter();sit();tea=g.tea_counter
	check(tea.leaves==1 and is_equal_approx(tea.water,pause_water) and absf(tea.steep-pause_steep)<.16,"the tea and its real fill level survive a restart")
	for i in 60:
		if tea.strength(tea.mixture())>.38:break
		walk_time(.05)
	tap(KEY_F)
	check(g.screen=="talk" and g.notes.has("tea_at_counter") and not g.world.has("tea_counter_mix"),"serve clear and lightly steeped tea directly to uncle")
	finish_talk();sit()
	tap(KEY_1);tap(KEY_2);key(KEY_W,true);walk_time(1.85);key(KEY_W,false);walk_time(.8)
	mouse(tea.COVER.get_center(),true);move_hand(tea.CUP.get_center());mouse(tea.CUP.get_center(),false);finish_talk()
	var gift:Dictionary=tea.cup(g).duplicate()
	check(tea.own(g) and gift.flowers and gift.water>.32 and not g.notes.has("tea_for_mother"),"cover and carry the exact osmanthus bowl without handing it over")
	use("exit");await reenter();tea=g.tea_counter
	check(tea.cup(g)==gift,"the same lidded brew travels and keeps its strength across saves")
	use("home");approach("mother");tap(KEY_E)
	var line:int=g.menu_items().find("揭盖，把这碗茶递过去")
	check(line>=0,"mother can receive the cup in person")
	if line>=0:
		while g.focus!=line:tap(KEY_S)
		tap(KEY_E)
	check(not tea.own(g) and g.notes.has("tea_for_mother") and g.lines[0].contains("桂花"),"mother recognizes the blossom the player actually put into her tea")
	await capture("娘掀开盖闻见桂花")
	finish_talk();use("exit");use("tea");sit()
	tap(KEY_1);tap(KEY_1);key(KEY_W,true);walk_time(1.4);key(KEY_W,false);walk_time(4.5)
	check(tea.strength(tea.mixture())>.74,"two pinches and a longer steep suit the ferrywoman")
	tap(KEY_C);finish_talk();use("exit");choose_at("boatwoman","揭盖，把这碗茶递过去")
	check(g.notes.has("tea_for_ferrier") and not tea.own(g),"deliver a second brew to the real ferrier")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("TEA_COUNTER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
