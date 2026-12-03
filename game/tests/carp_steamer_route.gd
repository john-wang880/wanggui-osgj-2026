extends "res://tests/quay_fishing_route.gd"

func reload_supper()->void:
	tap(KEY_ESCAPE);pick("存档并回标题")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();spawn()
	pick("水街片段");pick("归家的第一筷")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("kitchen-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("归家的第一筷")
	approach("mother");tap(KEY_E)
	check(not g.menu_items().has("把西渡的鲫鱼带到灶边"),"kitchen needs a fish earned from the water")
	tap(KEY_ESCAPE);use("exit");fish_from_rod()
	var f=g.fishing
	click_book(f.school());wait_for_bite();play_fish();tap(KEY_E);tap(KEY_ESCAPE)
	tap(KEY_Q);pick("盛银鲫的鱼篓");use("home");choose_at("mother","把西渡的鲫鱼带到灶边")
	var stove=g.steamer
	check(g.screen=="carp_steamer" and not g.world.has("quay_carp_basket") and g.active=="hands","one fish goes from the player's creel to the steamer")
	await capture("西渡鲫鱼进竹笼")
	mouse(stove.FIREBOX.get_center(),true);wait_water(3);mouse(stove.FIREBOX.get_center(),false)
	check(stove.cooked==0,"an uncovered fish does not steam")
	var hand:Vector2=stove.center()+Vector2(45,-8)
	mouse(hand,true);mouse(hand+Vector2(stove.RIM.x-stove.TABLE.x,0),false)
	check(stove.cover>.98,"the actual lid can be pulled over the rim")
	key(KEY_E,true);wait_water(3.1)
	check(stove.heat>.85 and stove.caption().contains("笃"),"high fire makes the covered basket rattle")
	var before:float=stove.cooked
	wait_water(.7);check(stove.cooked==before,"roaring steam needs the player's attention")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);wait_water(.8)
	check(stove.resting and not stove.fan and stove.cooked==before,"losing focus rests the fire")
	tap(KEY_E);wait_water(2.6)
	check(stove.heat<.85 and stove.cooked>before,"easing fire steams the fish again")
	await capture("细汽从竹笼边冒出来")
	tap(KEY_ESCAPE);await reload_supper();choose_at("mother","接着照看灶上的鱼")
	stove=g.steamer
	check(stove.cover>.98 and stove.cooked>=before and not g.world.has("quay_carp_basket"),"the pot resumes without another fish")
	for i in 130:
		if stove.cooked>=1:break
		if stove.heat<.56:key(KEY_E,true)
		if stove.heat>.77:key(KEY_E,false)
		wait_water(.15)
	key(KEY_E,false)
	check(stove.cooked>=1 and not g.world.get("carp_on_table",false),"finish steaming before the dish is served")
	tap(KEY_E);check(stove.words.contains("揭"),"cannot take the plate through the lid")
	for i in 10:tap(KEY_LEFT)
	click_book(stove.ACTION.get_center());finish_talk()
	check(g.world.get("carp_on_table",false) and g.notes.has("steamed_carp") and not g.world.has("carp_steaming"),"uncover and serve the real catch")
	choose_at("mother","把爹的碗翻过来");pick("坐下夹一筷菜")
	tap(KEY_LEFT);tap(KEY_E);tap(KEY_E)
	check(g.serving.portion(g.world,0)==2 and g.serving.words.contains("西渡石阶") and g.serving.journal(g.world).contains("西渡蒸鲫"),"father tastes the actual fish from the western steps")
	await capture("把自己蒸的鲫鱼夹给爹")
	g.hush();g.writer.poll(true);await create_timer(.30).timeout;cleanup();await create_timer(.3).timeout
	print("CARP_STEAMER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
