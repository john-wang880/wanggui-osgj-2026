extends "res://tests/bank_label_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("quiet-map-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var m=g.minimap
	var home:Vector2=m.position+m.fold.COMPASS
	check(m.cached_open and not m.first_fold,"give new arrivals their bearings")
	await frame("arrival")
	walk_time(4.7)
	await frame("still")
	check(m.first_fold and not m.cached_open and m.pointer.visible and m.bank=="西岸水街","let the river show through after a pause")
	check(not m.fold.covers(m,Vector2(93,83)),"the world behind the folded map is clickable")
	click_book(home);walk_time(.15)
	check(m.expanded and m.fold.latched,"click the compass for the whole map")
	await frame("chart")
	tap(KEY_ESCAPE);walk_time(.55)
	check(m.cached_open and not m.first_fold,"glance at the route on closing it")
	walk_time(4.4)
	key(KEY_M,true);walk_time(.4)
	check(m.expanded,"hold M from the compass")
	key(KEY_M,false);walk_time(.3)
	g.guide_from_note("night");walk_time(5.8)
	check(m.cached_open and m.pin.visible and not m.first_fold,"never fold away the player's destination")
	await frame("route")
	g.guide_target=""
	tap(KEY_M);walk_time(4.8)
	check(not g.show_minimap and not m.first_fold and not m.cached_open,"honour the hidden map")
	tap(KEY_M);walk_time(5.2)
	check(g.show_minimap and m.cached_open,"asking for the small map keeps it open")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("QUIET_MAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
