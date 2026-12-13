extends "res://tests/lamp_bench_route.gd"

func frame(name:String)->void:
	if not failures.is_empty() or not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name+".png"))==OK,"capture "+name)

func from_water()->void:
	spawn();g.set_process(false);row("开始行走");use("exit")
	choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	tap(KEY_ESCAPE);bench()

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stroke-%d.cfg"%Time.get_ticks_usec())
	from_water()
	var b=g.lamp_bench
	check(not b.busy(g) and b.dry(g)==0,"wet and at rest")
	tap(KEY_E)
	click_book(b.DROPS[2])
	check(b.dry(g)==4,"switching to touch applies only the selected bead")
	g.hush();g.writer.poll(true);cleanup()
	chapter_file=dest.path_join("long-%d.cfg"%Time.get_ticks_usec())
	from_water()
	b=g.lamp_bench
	key(KEY_E,true)
	g._process(.12)
	check(b.wiping and b.dry(g)==0,"lift the cloth before touching the first bead")
	await frame("lift")
	g._process(.31)
	check(b.dry(g)==1 and b.glint>0. and b.at.y<54.,"follow the handle to the crown")
	await frame("curve")
	key(KEY_E,false);g._process(.7)
	check(not b.busy(g) and b.dry(g)==1,"releasing E stops the stroke")
	var hover:=InputEventMouseMotion.new()
	hover.position=g.renderer.get_global_transform_with_canvas()*b.DROPS[2]
	root.push_input(hover,true)
	check(b.dry(g)==1,"mouse hover after keyboard control cannot wipe")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	key(KEY_E,true);g._process(.4)
	check(b.dry(g)==3,"resume on the unwiped crown")
	await frame("top")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	g._process(.9);key(KEY_E,false)
	check(not b.busy(g) and b.dry(g)==3,"focus loss cancels the held key")
	key(KEY_E,true);g._process(.42);g._process(.9)
	check(b.dry(g)==7 and b.held=="" and not b.busy(g) and not g.world.lit,"always stop before picking up the glowing paper")
	await frame("dry")
	key(KEY_E,false);tap(KEY_E);tap(KEY_E)
	check(g.world.lit,"light the dry lamp separately")
	g._process(.92)
	check(not b.busy(g),"the flame needs no idle tick")
	await frame("lit")
	await close_bench_session()
	print("LAMP_WIPE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
