extends "res://tests/tray_glint_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("solution-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	g.enter("street",Vector2(317,590),0);settle()
	var lens=g.glance
	var thread=lens.thread
	var start:Vector2=g.hero
	tap(KEY_X)
	var lamp:=lens_at("lamp")
	var hoop:=lens_at("scoop_post")
	var pole:=lens_at("rack")
	var i:=detail(lens,"lamp")
	check(i>=0 and thread.links.has(i) and thread.links[i].ends.size()==2,"two answers to the same question")
	if not failures.is_empty():quit(1);return
	lift_at(lamp);tap(KEY_SPACE)
	check(not lens.reading_card().has_point(pole) and not lens.reading_card().has_point(hoop),"both answers can be seen")
	await frame("both")
	click_book(pole)
	check(thread.landing(lens) and not thread.net(lens),"the hook still works")
	tap(KEY_ESCAPE)
	touch_glance(lamp,true);lift_at(hoop);touch_glance(hoop,false)
	check(thread.net(lens) and g.hero==start and not g.world.hook and not g.world.get("landing_partner",false),"try the other answer before walking")
	await frame("net")
	tap(KEY_ESCAPE)
	touch_glance(hoop,true);lift_at(lamp);touch_glance(lamp,false)
	check(thread.net(lens),"match in reverse")
	click_book(lens.walk_button().get_center());arrive();walk_time(.4)
	check(g.screen=="landing_lamp" and g.landing.method=="scoop" and not g.world.hook and g.world.get("landing_partner",false),"walk to the actual line")
	await frame("catch")
	tap(KEY_E);walk_time(1.)
	for j in 3:
		if g.screen!="landing_lamp" or g.landing.pick==2:break
		tap(KEY_D)
	tap(KEY_E);walk_time(1.25)
	check(g.world.get("landing_in_net",false) and not g.world.lamp,"net caught, not ashore")
	tap(KEY_ESCAPE);settle();tap(KEY_X)
	check(detail(lens,"lamp")<0 and detail(lens,"scoop_post")>=0,"one object in the net")
	lift_at(lens_at("scoop_post"));tap(KEY_E);arrive();tap(KEY_E)
	check(g.screen=="net_haul","return to the full net")
	await frame("haul")
	if g.screen=="net_haul":haul_through_posts()
	check(g.world.lamp and g.notes.has("dock_scoop") and not g.world.hook,"one lamp from the cooperative route")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("GLANCE_NET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
