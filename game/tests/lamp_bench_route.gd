extends "res://tests/west_pointer_route.gd"

func glide(point:Vector2)->void:
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*point
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)

func close_bench_session()->void:
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.3).timeout

func bench()->void:
	point_world(Vector2(454,620))
	row("擦干灯把，借火点灯")
	check(g.screen=="lamp_bench","the visible lending bench opens the lamp scene")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("workbench-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit")
	choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	check(g.world.lamp and not g.world.lit and not g.world.identified,"arrive with the recovered, unexamined lamp")
	tap(KEY_ESCAPE);bench()
	var b=g.lamp_bench
	mouse(b.EMBER,true);mouse(b.WICK,false)
	check(not g.world.lit and b.held=="","a wet handle makes the player put off the ember")
	await capture("台上未点的灯")
	mouse(b.CLOTH,true);glide(b.DROPS[0]);mouse(b.DROPS[0],false)
	check(b.dry(g)==1 and not g.world.lit,"only the part touched by the rag is dry")
	click_book(b.CLOSE.get_center());tap(KEY_ESCAPE)
	await close_bench_session();spawn();row("续上次的脚步");bench()
	b=g.lamp_bench
	check(b.dry(g)==1 and not g.world.lit,"the first wiped spot survives an actual save and reload")
	mouse(b.CLOTH,true);glide(b.DROPS[1]);glide(b.DROPS[2]);mouse(b.DROPS[2],false)
	mouse(b.EMBER,true);mouse(b.CLOTH,false)
	check(b.dry(g)==7 and not g.world.lit,"a misplaced ember does not set the lamp alight")
	mouse(b.EMBER,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(b.WICK,false)
	check(not g.world.lit,"a lost grab cannot light the lamp")
	mouse(b.EMBER,true);mouse(b.WICK,false)
	check(g.world.lit and g.world.wick and g.active=="lamp" and not g.world.identified,"the wick lights without claiming the lamp belongs to anyone")
	await capture("借火点芯")
	click_book(b.TAKE.get_center())
	check(g.screen=="walk" and not g.world.has("lamp_handle_dry"),"take the lit lamp back into the street")
	await close_bench_session();spawn();row("续上次的脚步")
	check(g.world.lit and g.active=="lamp","reload keeps the light in hand")
	point_world(Vector2(454,620))
	check(not g.menu_items().has("擦干灯把，借火点灯"),"a lit lamp cannot be lit again")
	await close_bench_session()
	print("LAMP_BENCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
