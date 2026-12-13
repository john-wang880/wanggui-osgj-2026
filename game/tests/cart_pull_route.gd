extends "res://tests/lamplight_route.gd"

func on_screen(p:Vector2)->Vector2:
	return (p-g.cam)*g.zoom_factor

func begin_pull()->void:
	g._process(.75)
	mouse(on_screen(g.cart_pull.grip(g)),true)
	check(g.screen=="roll_cart" and g.cart_pull.held,"catch the red loop")
	g._process(.7)
	var safe:=Rect2(24,30,912,480)
	check(safe.has_point(on_screen(g.cart_pull.goal)) and safe.has_point(on_screen(g.cart_pull.origin)),"see both handles from either side")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("trolley-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");use("up_front")
	walk(Vector2(762,570));g._process(.6)
	var cart=g.cart_pull
	var before:Vector2=g.hero
	move_ring(on_screen(cart.grip(g)));await capture("grip")
	begin_pull()
	move_ring(on_screen(cart.elbow))
	g._process(.3)
	check(not cart.seated and g.hero.y>before.y+130 and not g.world.get("measure_parked",false),"the player walks with the measuring table")
	await capture("turn")
	mouse(on_screen(cart.elbow),false);g._process(.9)
	check(g.screen=="walk" and g.hero.distance_to(before)<.1 and g.can_stand(g.hero),"release on the turn rolls back to the secured stop")
	begin_pull();move_ring(on_screen(cart.goal));tap(KEY_ESCAPE);g._process(.95)
	check(g.screen=="walk" and g.hero.distance_to(before)<.1 and not g.world.get("measure_parked",false),"escape before seating does not commit")
	begin_pull();move_ring(on_screen(cart.elbow));move_ring(on_screen(cart.goal))
	g._process(.5)
	check(cart.seated and not g.world.get("measure_parked",false),"hold a notch before release")
	await capture("notch")
	mouse(on_screen(cart.goal),false);g._process(.65)
	check(g.screen=="walk" and g.world.get("measure_parked",false) and g.can_stand(g.hero),"the wheels seat at the railing")
	await capture("bay")
	walk(Vector2(614,646));begin_pull()
	move_ring(on_screen(cart.elbow));move_ring(on_screen(cart.goal))
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);g._process(1.)
	check(g.world.get("measure_parked",false) and not cart.held and g.screen=="walk","lost grip leaves the open passage")
	begin_pull();move_ring(on_screen(cart.elbow));move_ring(on_screen(cart.goal))
	g._process(.5)
	await capture("returning")
	mouse(on_screen(cart.goal),false);g._process(.6)
	check(g.screen=="walk" and not g.world.get("measure_parked",false) and g.can_stand(g.hero) and g.hero.y<490,"reverse from the far side")
	begin_pull();await capture("far")
	mouse(cart.down_at,false);g._process(1.8)
	check(g.screen=="walk" and g.world.get("measure_parked",false) and g.can_stand(g.hero),"quick tap retains automatic movement")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("CART_PULL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
