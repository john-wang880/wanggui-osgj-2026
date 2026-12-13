extends "res://tests/quay_creel_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("steam-%d.cfg"%Time.get_ticks_usec())
	sit()
	await bring_in()
	tap_mark(g.fishing.CREEL.get_center())
	tap(KEY_ESCAPE);use("home");choose_at("mother","把西渡的鲫鱼带到灶边")
	var s=g.steamer
	check(g.screen=="carp_steamer" and s.center().x>=50.,"basket to stove, with enough room to take the handle")
	await frame("kitchen")
	var handle:Vector2=s.center()-Vector2(0,39)
	hold(handle,true);drag_hand(handle+Vector2(177,0))
	await frame("lift")
	hold(handle+Vector2(s.RIM.x-s.TABLE.x,0),false)
	check(s.cover>.99,"cover pot in a single movement")
	tap_mark(s.RIM)
	check(not g.world.has("carp_on_table"),"no serving through the lid")
	hold(s.FIREBOX.get_center(),true)
	walk_time(3.25)
	await frame("hot")
	hold(s.FIREBOX.get_center(),false)
	walk_time(2.6)
	check(s.heat<.85 and s.cooked>0.,"release to steam")
	await frame("steam")
	var halfway:float=s.cooked
	tap(KEY_ESCAPE);await reenter();g.set_process(false);walk_time(.45)
	choose_at("mother","接着照看灶上的鱼")
	s=g.steamer
	check(s.cooked>=halfway and s.cover>=.99,"come back with the lid in place")
	for i in 110:
		if s.cooked>=1.:break
		if s.heat<.57:hold(s.FIREBOX.get_center(),true)
		if s.heat>.75:hold(s.FIREBOX.get_center(),false)
		walk_time(.15)
	hold(s.FIREBOX.get_center(),false)
	await frame("rice")
	check(s.cooked==1. and not g.world.has("carp_on_table"),"four kernels")
	tap_mark(s.ACTION.get_center())
	check(s.cover==0. and g.screen=="carp_steamer","the labelled lid control only uncovers")
	drag_hand(s.RIM)
	g.picture.switch(g,true)
	await frame("dish")
	tap_mark(s.RIM)
	check(g.screen=="talk" and g.world.get("carp_on_table",false) and g.notes.count("steamed_carp")==1,"tap the dish itself to serve it")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("STEAMER_SIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
