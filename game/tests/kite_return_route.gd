extends "res://tests/kite_drag_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tail-home-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("放飞纸燕");settle()
	var k=g.kite
	var m=k.memory
	var nav=g.scene_walk
	tap(KEY_HOME)
	check(not nav.kite_visit,"an ordinary kite stays put")
	var p:Vector2=k.on_screen(g)
	mouse(p,true);lead(p+Vector2(135,-100));walk_time(1.38)
	mouse(p,false);settle()
	check(m.offers_walk(g),"the flight suggests a visit without taking over")
	await frame("ask")
	var start:Vector2=g.hero
	tap(KEY_HOME);walk_time(.31)
	check(g.room=="street" and nav.kite_visit and g.hero.x<start.x-5,"walk toward the house")
	key(KEY_D,true);walk_time(.13);key(KEY_D,false);settle()
	check(not nav.kite_visit and m.offers_walk(g),"change direction to stay outside")
	click_book((m.tag(g)-g.cam)*g.zoom_factor)
	for i in 220:
		if g.room=="home":break
		walk_time(.025)
	check(g.room=="home" and g.screen=="walk" and nav.kite_visit and nav.spot_id=="home_window","cross the door on foot")
	walk_time(.6);await frame("inside")
	for i in 200:
		if g.screen=="home_window":break
		walk_time(.025)
	check(g.screen=="home_window" and m.active and not nav.kite_visit and not m.seen,"the flight starts once, at the window")
	walk_time(1.77);await frame("again")
	walk_time(1.65);tap(KEY_RIGHT);tap(KEY_E);settle()
	check(g.notes.has("kite_flower"),"find the flower in person")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);use("exit")
	walk(Vector2(688,511));settle()
	check(not m.offers_walk(g),"no permanent sign after discovery")
	await frame("homeward")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITE_RETURN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
