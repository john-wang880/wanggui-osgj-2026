extends "res://tests/ribbon_route.gd"

func restart_at_title()->void:
	g.writer.poll(true);g.hush();await create_timer(.3).timeout
	cleanup();await create_timer(.3).timeout;spawn();row("续上次的脚步")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("net-float-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");approach("inlet");g._process(.4)
	point_world(Vector2(1069,418))
	tie_from(g.ribbon.STRIP.get_center(),g.ribbon.BIND)
	click_book(g.ribbon.TAKE.get_center());point_world(Vector2(1036,429))
	point_world(Vector2(1069,418));tie_from(g.ribbon.STRIP.get_center()+Vector2(145,0),g.ribbon.BIND);click_book(g.ribbon.TAKE.get_center())
	g._process(18)
	check(g.world.get("float_knot_north",-1)==1 and g.world.float_knot==0 and not g.notes.has("water"),"a different spare stays ashore and the transit was not witnessed")
	approach("drift_west");g._process(.4);point_world(Vector2(551,673))
	check(g.screen=="west_catch","the floating mark and the painted fork open the actual eddy")
	if g.screen=="west_catch":
		var c=g.west_catch
		tie_from(c.CORK,Vector2(109,315))
		tie_from(c.wood(g),Vector2(115,322))
		check(g.world.float_rest_north and not g.notes.has("float_west"),"the cork is tethered and the player's wooden marker is still caught")
		tie_from(c.SNAG,c.SNAG+Vector2(33,-19))
		check(not g.world.get("float_west_loose",false),"pulling toward the fork leaves the cloth caught")
		await capture("枝头挂着原来的双尾结")
		tie_from(c.SNAG,c.SNAG+Vector2(-64,26))
		check(g.world.get("float_west_loose",false) and not g.notes.has("water"),"cloth clears the willow, but the float is not yet recovered")
		click_book(c.CLOSE.get_center());await restart_at_title();point_world(Vector2(550,674))
		c=g.west_catch
		check(g.world.get("float_west_loose",false),"return to the already loosened cloth")
		tie_from(c.wood(g),Vector2(366,361))
		check(g.world.float_rest_north,"letting go over water does not count as a catch")
		tie_from(c.wood(g),Vector2(112,329));dismiss()
		check(not g.world.float_rest_north and g.notes.has("float_west") and g.notes.has("water") and not g.notes.has("float_mouth"),"bringing the chip onto stone proves its arrival only")
		check(g.world.get("float_west_mark",-1)==1 and not g.world.has("float_west_loose"),"remember the launched knot, then clear the completed catch")
		point_world(Vector2(552,673));click_book(g.west_catch.SNAG)
		check(g.notes.count("float_west")==1 and not g.world.float_rest_north,"the recovered chip disappears, leaving the net cork")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("WEST_FLOAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
