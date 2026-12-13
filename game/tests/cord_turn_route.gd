extends "res://tests/haul_lantern_route.gd"

func hold(at:Vector2,down:bool)->void:
	var e:=InputEventMouseButton.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down
	root.push_input(e,true)

func drag_hand(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func draw_to(n,distance:float,side:float)->Vector2:
	return n.grab+n.along*distance-n.along.orthogonal()*side

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cord-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(.26)
	tap(KEY_F);tap(KEY_D)
	check(n.angle>25 and n.depth==n.START,"thumb on the line can also steer from the keyboard")
	tap(KEY_A);tap(KEY_F)
	check(absf(n.angle)<.01 and not n.hauling,"a short sideways pull comes back to centre")
	# Compare one coalesced motion below against a whole stream of positions.
	hold(n.near_hand(),true)
	for i in range(1,21):
		drag_hand(draw_to(n,102.*i/20.,-82.*i/20.))
		check(not n.blocked(n.depth,n.angle),"no intermediate contact")
	var sampled:=Vector2(n.depth,n.angle)
	drag_hand(n.grab)
	hold(n.grab,false)
	check(n.depth==n.START and absf(n.angle)<.01,"pay it back on the same stroke")
	hold(n.near_hand(),true)
	drag_hand(draw_to(n,5.,11.))
	check(n.depth==n.START and n.angle==0,"ignore a shaky grip")
	await frame("grip")
	var target:=draw_to(n,102.,-82.)
	drag_hand(target)
	check(absf(n.angle+70.)<.1 and absf(n.depth-279.69)<.1 and n.near_hand().distance_to(target)<.1,"one diagonal stroke turns and pulls without jumping through wood")
	check(sampled.distance_to(Vector2(n.depth,n.angle))<.1,"the stroke is independent of event frequency")
	await frame("slant")
	hold(target,false)
	for i in 3:
		hold(n.near_hand(),true)
		check(n.hauling,"take a new grip")
		target=draw_to(n,102.,0.)
		hold(target,false)
		check(not n.blocked(n.depth,n.angle) and absf(n.angle+70.)<.1,"a straight pull keeps the previous heading")
		if i==0:await frame("gap")
	check(n.depth==n.BANK and not g.world.lamp,"a tilted tray still needs straightening")
	hold(n.near_hand(),true)
	target=draw_to(n,0.,82.)
	drag_hand(target)
	check(absf(n.angle)<.1 and not n.ready_to_lift(),"sideways alone cannot finish the rescue")
	await frame("level")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	hold(target,false);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not n.hauling and not g.world.lamp,"lost focus leaves the tray where it was")
	hold(n.near_hand(),true)
	target=draw_to(n,92.,0.);drag_hand(target)
	check(n.ready_to_lift(),"one last straight pull after regripping")
	await frame("lift")
	hold(target,false)
	check(g.world.lamp and g.notes.count("paired_haul")==1 and not g.world.has("haul_net"),"finish the crossing entirely at the rope")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CORD_TURN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
