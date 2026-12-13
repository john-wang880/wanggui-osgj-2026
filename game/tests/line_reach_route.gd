extends "res://tests/cord_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("reach-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(.5)
	for i in 5:tap(KEY_LEFT)
	for i in 4:
		tap(KEY_E);walk_time(.5)
	var knot:Vector2=n.knot()
	var palm:Vector2=n.near_hand()
	var reach:=knot.lerp(palm,.24)+Vector2.DOWN*13.*sin(PI*.24)
	drag_hand(reach)
	await frame("over")
	hold(reach,true)
	await frame("take")
	check(n.hauling and not n.gripping,"take the painted rope a quarter of the way from the ring")
	if n.hauling:
		check(n.near_hand().distance_to(palm)<=67.,"do not stretch the arm to the far post")
		var p:=draw_to(n,57.,0.)
		drag_hand(p)
		check(n.depth<n.at_start-30.,"the first length pays in a real stroke")
		await frame("pull")
		hold(p,false)
		check(not n.hauling and not g.world.lamp,"rest before the steps")
		for i in range(1,27):
			var t:=i/26.
			var cord:Vector2=n.knot().lerp(n.near_hand(),t)+Vector2.DOWN*13.*sin(PI*t)
			check(n.end_at(cord)!=0 or n.line_grip(cord),"no lost length at %d"%i)
		hold(n.knot(),true)
		check(n.gripping and not n.hauling,"the iron ring still steers")
		hold(n.knot(),false)
		var away:Vector2=n.knot().lerp(n.near_hand(),.35)+Vector2(-64,60)
		hold(away,true)
		check(not n.gripping and not n.hauling,"open water stays quiet")
		hold(away,false)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("LINE_REACH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
