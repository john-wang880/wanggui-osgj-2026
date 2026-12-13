extends "res://tests/quay_ink_route.gd"

func click_at(p:Vector2)->void:
	drag_hand(p)
	hold(p,true)
	hold(p,false)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("piling-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(.8)
	press_mark(n.PULL)
	var open:float=n.depth
	click_at(n.POSTS[0])
	check(n.depth==open and n.foul<0,"a clear post cannot pay out")
	press_mark(n.PULL)
	check(n.foul>=0 and n.depth<open,"real contact after two attempts")
	var struck:Vector2=n.POSTS[n.foul]
	var saved:float=n.depth
	await frame("caught")
	click_at(n.POSTS[1-n.foul])
	check(n.depth==saved and n.foul>=0,"the other post cannot help")
	drag_hand(struck)
	await frame("touch")
	click_at(struck)
	check(n.foul<0 and n.depth>saved+42. and n.depth<n.START and not n.hauling and not n.gripping,"push off the lit post by one stroke")
	if failures.is_empty():
		walk_time(.53)
		await frame("away")
		var paid:float=n.depth
		click_at(struck)
		check(n.depth==paid and is_zero_approx(n.angle) and not g.world.lamp,"no second push, turn or free lamp")
		tap(KEY_S);walk_time(.52)
		for i in 5:tap(KEY_LEFT)
		for i in 6:
			press_mark(n.PULL)
			check(not n.blocked(n.depth,n.angle),"take the narrow end through")
		for i in 5:tap(KEY_RIGHT)
		press_mark(n.PULL)
		check(g.world.lamp and g.notes.count("dock_scoop")==1,"recover the one and only lamp")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PILING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
