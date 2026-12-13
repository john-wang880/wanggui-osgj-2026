extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("lantern-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(.26)
	check(g.screen=="net_haul" and n.end_at(n.frame(n.depth,0)*n.Ink.FOOT)==0,"the lamp stays off the handles")
	await frame("start")
	for i in 5:tap(KEY_LEFT)
	for i in 6:
		tap(KEY_E)
		walk_time(.52)
		var hull:Transform2D=n.frame(n.shown_depth(),n.angle)
		var at:Vector2=hull*n.Ink.FOOT
		check(at.y>72 and not n.blocked(n.depth,n.angle) and not g.world.lamp,"clear the posts before taking the lamp")
		if i==1:await frame("between")
		if i==4:await frame("edge")
	for i in 5:tap(KEY_RIGHT)
	check(n.depth<=n.BANK+.1 and absf(n.angle)<=16.,"square with the bank")
	await frame("shore")
	tap(KEY_E)
	check(g.world.lamp and g.notes.count("dock_scoop")==1 and g.screen=="interact","lift the same lamp")
	await frame("landed")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HAUL_LANTERN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
