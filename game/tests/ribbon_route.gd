extends "res://tests/west_pointer_route.gd"

func tie_from(at:Vector2,where:Vector2)->void:
	mouse(at,true)
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*where
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)
	mouse(where,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ribbon-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");approach("inlet");g._process(.5)
	point_world(Vector2(1069,418))
	check(g.screen=="float_knot","the red cloth on the actual bank opens tying")
	if g.screen=="float_knot":
		var r=g.ribbon
		var middle:Vector2=r.STRIP.get_center()
		var end:Vector2=middle+Vector2(143,0)
		tie_from(middle,Vector2(660,86))
		check(not r.tied and not g.world.rag,"cloth falls back when the tie misses the wood")
		mouse(end,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(r.BIND,false)
		check(not r.tied,"a lost grip does not leave a knot")
		click_book(r.BOARD.get_center());check(g.knot_flipped,"turn the chip to see the other face")
		tie_from(end,r.BIND);check(r.tied and g.knot_pick==0 and not g.world.rag,"an end makes an uneven tail while the chip remains on the sill")
		click_book(r.BIND);check(not r.tied,"untie without consuming the cloth")
		tie_from(middle,r.BIND);check(r.tied and g.knot_pick==1,"fold at the middle to make two short tails")
		await capture("木节上两条红尾巴")
		click_book(r.TAKE.get_center())
		check(g.screen=="walk" and g.world.float_knot==1 and g.active=="float","take the actual mark into the street")
		point_world(Vector2(1036,429));check(g.world.drift=="moving" and g.world.float_run_knot==1,"release the double tail from the visible channel lip")
		point_world(Vector2(1070,417));tie_from(end,r.BIND);click_book(r.BOARD.get_center())
		check(g.world.float_knot==0 and g.world.float_run_knot==1,"tying a spare leaves the moving chip alone")
		g.writer.poll(true);g.hush();await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
		spawn();row("续上次的脚步")
		check(g.world.float_knot==0 and g.world.float_run_knot==1,"both tails survive returning through the title")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("RIBBON_ROUTE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
