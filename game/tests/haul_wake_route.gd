extends "res://tests/cord_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wake-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	var wake=n.wake
	walk_time(.3)
	check(not n.tick(.1) and wake.ripples.is_empty(),"idle water does not request a redraw")
	tap(KEY_E)
	walk_time(.27)
	check(not wake.ripples.is_empty(),"the visible ends displace the water")
	await frame("draw")
	tap(KEY_E);walk_time(.39)
	check(n.foul>=0,"stop at a post")
	tap(KEY_E);walk_time(1.2)
	check(wake.ripples.is_empty() and not n.tick(.2),"no phantom wake at a standstill")
	await frame("post")
	tap(KEY_S);walk_time(.5)
	tap(KEY_S);walk_time(.48)
	hold(n.near_hand(),true)
	var at:=draw_to(n,102.,-82.)
	drag_hand(at);walk_time(.09)
	check(wake.ripples.size()>=4 and n.foul<0,"a hard turn curls off both ends")
	await frame("curl")
	hold(at,false)
	for i in 3:
		tap(KEY_E);walk_time(.25)
		check(wake.ripples.size()<=wake.LIMIT,"bounded drawing cost")
	await frame("gap")
	tap(KEY_ESCAPE);use("scoop_post");tap(KEY_E)
	check(n.wake.ripples.is_empty() and not n.tick(.02),"no stale trail on return")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HAUL_WAKE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
