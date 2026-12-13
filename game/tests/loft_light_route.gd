extends "res://tests/loft_route.gd"

func see_cart(where:String)->void:
	g._process(.05)
	var table:Vector2=g.Loft.cart(g.world).get_center()
	check(g.scene_view.cart_actor.position==table+Vector2(0,24),"wheel line follows "+where)
	check(g.local_spots.measure_cart.p==table and not g.can_stand(table),"handle and collision agree at "+where)
	await capture(where)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("loom-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");use("up_front")
	check(g.room=="loft","front stair")
	await capture("west")
	walk(Vector2(762,566))
	await see_cart("close")
	tap(KEY_E);finish_roll()
	await see_cart("parked")
	walk(Vector2(762,484));check(g.can_stand(g.hero),"walk up the new aisle")
	approach("loft_window")
	await capture("view")
	tap(KEY_E);check(g.screen=="loft_window","real view through the lattice");tap(KEY_ESCAPE)
	walk(Vector2(614,644));tap(KEY_E);finish_roll()
	await see_cart("returned")
	approach("down_back");await capture("east")
	tap(KEY_E)
	check(g.room=="market" and g.can_stand(g.hero),"back stairs finish the loop")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("LOFT_LIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
