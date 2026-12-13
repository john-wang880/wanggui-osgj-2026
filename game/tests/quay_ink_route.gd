extends "res://tests/cord_turn_route.gd"

func press_mark(box:Rect2)->void:
	drag_hand(box.get_center())
	hold(box.get_center(),true)
	hold(box.get_center(),false)
	walk_time(.51)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("mark-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(.25)
	await frame("start")
	g.picture.switch(g,true)
	check(g.picture.compact and root.content_scale_size==g.picture.SMALL,"turn on the low resolution canvas")
	press_mark(n.PULL)
	press_mark(n.PULL)
	check(n.foul>=0 and n.PULL.has_point(n.hover),"the highlighted command stops at the real post")
	drag_hand(n.GIVE.get_center())
	await frame("blocked")
	press_mark(n.GIVE)
	press_mark(n.GIVE)
	check(n.foul<0 and n.depth==n.START,"pay out using the second mark")
	hold(n.near_hand(),true)
	var at:=draw_to(n,102.,-82.)
	drag_hand(at)
	check(n.hauling and n.angle< -65,"hold and steer under the compact canvas")
	await frame("small")
	hold(at,false)
	for i in 4:press_mark(n.PULL)
	check(n.depth==n.BANK and not g.world.lamp,"the title leaves the step visible")
	for i in 5:tap(KEY_D)
	g.picture.switch(g,true)
	await frame("both")
	press_mark(n.PULL)
	check(g.world.lamp and g.screen=="interact","confirm the lift after restoring native scale")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("QUAY_INK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
