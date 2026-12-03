extends "res://tests/hand_to_person_route.gd"

func loaf()->void:
	tap(KEY_1)
	for i in 6:
		tap(KEY_E)
		if i<5:tap(KEY_RIGHT)
	tap(KEY_DOWN)
	for i in 6:
		tap(KEY_E)
		if i<5:tap(KEY_LEFT)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("rice-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	var rice=g.rice
	approach(rice.ID);g._process(.45)
	check(g.scene_walk.target_at(g,rice.PROP.get_center())==rice.ID,"the small bamboo steamer is a distinct clickable object on the family table")
	point_world(rice.PROP.get_center());check(g.screen=="rice_wrap","a fresh player opens the steamer directly")
	if g.screen!="rice_wrap":quit(1);return
	var left:Vector2=rice.EDGES[0].get_center();var right:Vector2=rice.EDGES[1].get_center()
	drag_piece(rice.DISHES[2],rice.center_cell(2))
	check(not g.world.rice_work.has("芝麻糖"),"the sugar cannot stick to an empty leaf")
	drag_piece(left,left+Vector2(92,0))
	check(not g.world.rice_work.left and not rice.parcel(g),"bare leaf cannot become a meal")
	click_book(rice.DISHES[0]);drag_piece(rice.center_cell(0),rice.center_cell(5))
	check(g.world.rice_work.rice==63 and not rice.spread(g.world.rice_work),"the path leaves grains across every crossed cell, including sparse motion events")
	tap(KEY_ESCAPE);await reenter();rice=g.rice
	question_at("mother","接着包灶上的粢饭")
	check(g.screen=="rice_wrap" and g.world.rice_work.rice==63,"Ma remembers the same half-spread bed after loading the actual save")
	g.writer.poll(true)
	click_book(rice.DISHES[0]);drag_piece(rice.center_cell(6),rice.center_cell(11))
	drag_piece(rice.DISHES[1],rice.center_cell(2));drag_piece(rice.DISHES[2],rice.center_cell(9))
	check(rice.spread(g.world.rice_work) and g.world.rice_work.has("咸菜") and g.world.rice_work.has("芝麻糖"),"both toppings sit on rice precisely where each was deposited")
	await capture("在阿澄家的荷叶上铺饭放馅")
	drag_piece(left,left+Vector2(20,0))
	check(not g.world.rice_work.left,"a slipped leaf corner falls back")
	drag_piece(right,right-Vector2(90,0))
	check(g.world.rice_work.right and not rice.parcel(g),"one folded edge still leaves the other side open")
	g.writer.poll(true)
	tap(KEY_ESCAPE);await reenter();rice=g.rice
	question_at("mother","接着包灶上的粢饭")
	check(g.world.rice_work.right and g.world.rice_work.has("芝麻糖"),"a folded side and real fillings both survive the restart")
	tap(KEY_Q);check(g.screen=="rice_parcel" and g.world.get("wrapped_rice",-1)==3 and not g.world.has("rice_work"),"fold the second edge to carry exactly one mixed parcel")
	await capture("咸菜芝麻糖粢饭包好了")
	tap(KEY_E);use("exit");await reenter();use("home");rice=g.rice
	approach(rice.ID);tap(KEY_E)
	check(g.screen=="talk" and g.lines[0].contains("咸菜芝麻糖"),"returning to the steamer with a packed lunch preserves the exact meal")
	finish_talk();approach("mother");give_to("mother")
	check(g.screen=="talk" and g.speaker=="阿芸" and g.lines[0].contains("这头咸") and g.notes.has("rice_shared"),"carry the tied parcel over and let Ma actually taste the mix")
	check(not rice.parcel(g) and not g.pocket.ties(g).has(rice.ITEM),"giving it consumes one parcel and frees just its own loop")
	finish_talk();question_at("mother","跟娘包一团路上吃的粢饭")
	loaf();tap(KEY_R);tap(KEY_Q)
	check(g.world.get("wrapped_rice",-1)==0 and g.notes.count("rice_packed")==1,"make unsweetened rice from scratch entirely by keyboard without duplicating the memory")
	tap(KEY_E);approach("mother");tap(KEY_E);tap(KEY_1)
	check(g.screen=="talk" and g.lines[0].contains("一粒馅也没放"),"handing over a second parcel produces its own flavor response via the conversation loop")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("RICE_WRAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
