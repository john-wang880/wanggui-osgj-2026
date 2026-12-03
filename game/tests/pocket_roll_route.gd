extends "res://tests/tea_counter_route.gd"

func item_at(name_:String)->Vector2:
	var items:Array=g.carried_items()
	var i:=items.find(name_)
	check(i>=0,"the cloth actually contains "+name_)
	return g.pocket.cell(maxi(0,i),items.size()).get_center()

func drag_item(from:Vector2,to:Vector2)->void:
	mouse(from,true);move_hand(from.lerp(to,.54));move_hand(to);mouse(to,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("pocket-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.32)
	var pocket=g.pocket
	click_book(pocket.BAG_BUTTON.get_center())
	check(g.screen=="bag" and g.carried_items()==["空手"],"the normal walking HUD opens a fresh, genuinely empty cloth")
	click_book(pocket.EXIT.get_center())
	point_world(g.whistle.BED.get_center());finish_talk()
	choose_at("mother","请娘画一张去西渡的路笺");tap(KEY_P)
	use("exit");choose_at("rack","拿起借用台上的长钩")
	approach("lamp");tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);tap(KEY_ESCAPE)
	tap(KEY_Q);var hook:=item_at("长钩")
	mouse(hook,true);move_hand(pocket.KEEPERS[0]);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(pocket.KEEPERS[0],false)
	check(pocket.ties(g)==["",""],"a dropped drag cannot create any binding")
	drag_item(hook,pocket.KEEPERS[0]);drag_item(item_at("木托旧灯"),pocket.KEEPERS[1])
	check(pocket.ties(g)==["长钩","木托旧灯"] and g.screen=="bag","two real tools now occupy separate cloth ears")
	await capture("布囊边系着长钩和旧灯")
	tap(KEY_Q);tap(KEY_1);check(g.active=="hook" and g.screen=="walk","pull the hook without opening the roll")
	click_book(pocket.quick_rect(1).get_center());check(g.active=="lamp" and g.screen=="walk","mouse takes out the lamp from the world HUD")
	await reenter();pocket=g.pocket
	check(pocket.ties(g)==["长钩","木托旧灯"] and g.active=="lamp","ties and equipped hand survive a disk round trip")
	tap(KEY_Q);move_hand(item_at("长钩"));tap(KEY_2)
	check(pocket.ties(g)==["","长钩"],"moving the same object never duplicates it")
	drag_item(pocket.KEEPERS[1],item_at("空手"))
	check(not g.world.has("pocket_ties"),"pull an object back onto the cloth to untie it")
	drag_item(item_at("娘的指路笺"),pocket.KEEPERS[0]);tap(KEY_Q);tap(KEY_1)
	check(g.wayslip.opened(g) and g.active=="lamp","the road drawing opens from the loop without displacing the lamp")
	tap(KEY_P);use("tea");sit()
	tap(KEY_1);tap(KEY_2);key(KEY_W,true);walk_time(1.8);key(KEY_W,false);walk_time(.7);tap(KEY_C);finish_talk()
	tap(KEY_Q);drag_item(item_at("扣盖的茶碗"),pocket.KEEPERS[1]);tap(KEY_Q);tap(KEY_2)
	check(g.screen=="talk" and g.lines[0].contains("桂花"),"a loop opens the actual currently carried brew")
	finish_talk();use("exit");use("home");choose_at("mother","揭盖，把这碗茶递过去")
	tap(KEY_2)
	check(g.screen=="walk" and not g.tea_counter.own(g) and g.notice.contains("空着") and pocket.walk_slot(g,pocket.quick_rect(1).get_center())<0,"giving away a cup removes its quick action immediately")
	tap(KEY_Q);move_hand(item_at("空手"));tap(KEY_2);tap(KEY_Q)
	check(pocket.ties(g)==["娘的指路笺",""],"empty hand can loosen a tie entirely from the keyboard")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("POCKET_ROLL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
