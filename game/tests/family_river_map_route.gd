extends "res://tests/family_letter_route.gd"

func beats(seconds:float)->void:
	for i in ceili(seconds*60):g._process(1.0/60)

func board()->void:
	choose_at("mother","和娘摊开家里的河图")
	check(g.screen=="family_map","mother opens her table map at home")

func place_token(i:int,site:int)->void:
	var m=g.family_map
	mouse(m.TRAY[i],true);mouse(m.CENTRES[site],false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("family-river-map-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);board()
	var m=g.family_map
	check(not m.available(g,1) and not m.available(g,3) and not g.notes.has("departure"),"only mother's unspoken clue lies on the fresh table")
	await capture("家里桌上摊开一幅河图")
	mouse(m.TRAY[0],true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(m.CENTRES[0],false)
	check(not m.placed(g,0) and g.notes.has("departure"),"the spoken clue is heard but an interrupted drag makes no mark")
	place_token(0,2)
	check(not m.placed(g,0) and m.words.contains("茶铺"),"an incorrect location cannot establish a new fact")
	tap(KEY_E);tap(KEY_LEFT);tap(KEY_LEFT);tap(KEY_E)
	check(m.placed(g,0),"a keyboard player can place the mother's knot at the actual west quay")
	click_book(m.VISIT.get_center())
	check(g.screen=="walk" and g.guide_target=="west" and g.guided_spot().id=="exit","selecting this confirmed site guides through the actual doorway")
	use("exit");choose_at("rack","拿起借用台上的长钩")
	if approach("lamp"):
		tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);read_lamp_dent()
	check(g.world.identified and g.notes.has("owner"),"retrieve father's lamp and inspect the actual repair")
	approach("plank");tap(KEY_R);check(g.screen=="bridge_trial","lean over the actual bridge piling");beats(2.5)
	var wood:Vector2=g.bridge_trial.wood_center()
	mouse(wood,true);beats(2.6);mouse(wood,false);beats(2.6);tap(KEY_ESCAPE)
	check(g.notes.has("plank"),"test the bridge noise at the piling before representing it")
	use("tea");choose_at("teaman","问桥东的响声");use("exit");use("home");board()
	check(m.available(g,1) and m.available(g,2) and m.available(g,3) and not m.available(g,4),"independent firsthand and spoken evidence comes back to the table")
	place_token(1,1);place_token(2,2);place_token(3,0)
	click_book(m.PINS[0]);click_book(m.PINS[2])
	check(not g.notes.has("map_lamp_thread") and not g.notes.has("map_sound_thread"),"two unconnected observations do not become evidence by string alone")
	mouse(m.PINS[0],true);mouse(m.PINS[3],false)
	check(g.notes.has("map_lamp_thread") and not g.notes.has("report"),"the west testimony is corroborated without guessing father's whereabouts")
	click_book(m.PINS[1]);click_book(m.PINS[2])
	check(g.notes.has("map_sound_thread"),"the hands-on bridge experiment explains the sound heard at the tea house")
	await capture("用红线分清目击和听闻")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();spawn();tap(KEY_ENTER);board();m=g.family_map
	check(m.placed(g,1) and m.placed(g,2) and m.placed(g,3) and g.notes.has("map_sound_thread"),"the family's actual positions and conclusions survive restarting")
	tap(KEY_TAB);tap(KEY_TAB);tap(KEY_G)
	check(g.screen=="walk" and g.guide_target=="tea" and g.guided_spot().id=="exit","the revisited map can lead the player to a different investigation")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	if failures.is_empty():
		chapter_file=dest.path_join("river-map-mill-%d.cfg"%Time.get_ticks_usec())
		find_father();choose_at("father","爹，脚还疼吗？")
		walk(g.market_lock.Reach.MILL_FOOT);tap(KEY_T);use("home");board();m=g.family_map
		check(m.available(g,4) and m.witness(g,4).contains("亲眼"),"a firsthand visit has distinct testimony on the family map")
		place_token(4,3);click_book(m.VISIT.get_center())
		check(g.guide_target=="mill" and not g.world.get("rescued",false),"a known mill can be revisited without prematurely completing the rescue")
		g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("FAMILY_RIVER_MAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
