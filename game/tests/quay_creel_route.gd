extends "res://tests/cord_turn_route.gd"

func sit()->void:
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");use("fishing_rod")
	walk_time(.35)
	check(g.screen=="quay_fishing","sit down at the foot of the steps")

func tap_mark(at:Vector2)->void:
	hold(at,true);hold(at,false)

func bring_in(pictures:=false)->void:
	var f=g.fishing
	tap_mark(f.school())
	walk_time(2.05)
	check(f.phase==f.Phase.NIBBLE,"first little nod")
	if pictures:await frame("nibble")
	walk_time(.68)
	check(f.phase==f.Phase.BITE,"the float goes under")
	if pictures:await frame("bite")
	hold(f.HAND.get_center(),true)
	for i in 540:
		if f.phase!=f.Phase.PLAYING:break
		if f.running()==f.held:hold(f.HAND.get_center(),not f.held)
		walk_time(.025)
	hold(f.HAND.get_center(),false)
	check(f.phase==f.Phase.LANDED and g.world.has("west_carp_live"),"guide a fish to shore")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("creel-%d.cfg"%Time.get_ticks_usec())
	sit()
	var f=g.fishing
	await frame("start")
	await bring_in(true)
	drag_hand(f.shallows().get_center())
	await frame("release")
	tap_mark(f.shallows().get_center()-Vector2(0,29))
	check(f.phase==f.Phase.READY and not g.world.has("west_carp_live") and not g.world.has("quay_carp_basket"),"tap the painted fish to release it")
	await bring_in()
	drag_hand(f.CREEL.get_center())
	await frame("keep")
	var catch_=g.world.get("west_carp_live")
	tap_mark(f.CREEL.get_center()-Vector2(0,44))
	check(g.world.get("west_carp_creel")==catch_ and g.world.get("quay_carp_basket",false),"take this fish home")
	await bring_in()
	tap_mark(f.CREEL.get_center())
	check(f.phase==f.Phase.LANDED and g.world.get("west_carp_creel")==catch_ and f.words.contains("已经"),"never overwrite a fish")
	await frame("full")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	tap_mark(f.shallows().get_center())
	check(f.phase==f.Phase.LANDED,"first returning click only resumes")
	tap(KEY_R)
	check(f.phase==f.Phase.READY and not g.world.has("west_carp_live"),"keep keyboard choice")
	tap_mark(f.EXIT.get_center())
	check(g.screen=="walk","previous location")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("QUAY_CREEL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
