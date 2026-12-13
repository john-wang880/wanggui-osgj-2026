extends "res://tests/slip_door_route.gd"

func frame(tag:String)->void:
	if failures.is_empty() and graphics:
		g.renderer.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stamp-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle()
	var s=g.wayslip
	var seal=s.impression
	drop_on(0)
	check(seal.in_flight(0) and s.stage(g,"west")==1 and s.prints.earned(g,0),"the first seal is usable on the first frame")
	g._process(.79)
	check(seal.age<=.17,"a slow first frame cannot skip the doorway")
	await frame("door")
	for i in 3:g._process(.33)
	check(seal.in_flight(0) and seal.age>.6,"even at low refresh the stamp crosses the street")
	await frame("flight")
	walk_time(.4)
	check(not seal.in_flight(0) and seal.id==0,"one print on the page")
	await frame("land")
	walk_time(.32)
	check(seal.id==-1,"idle page")
	drop_on(0)
	check(seal.id==-1,"no impression for a wrong answer")
	walk(Vector2(463,694));settle();tap(KEY_L);point_out(1)
	check(seal.in_flight(1) and seal.slot==1,"jar earns its own mark")
	tap(KEY_P);walk_time(.1)
	check(seal.id==-1 and s.stage(g,"west")==2,"fold in midair")
	tap(KEY_P)
	walk(Vector2(500,722));settle();tap(KEY_L)
	if s.selected!=2:tap(KEY_RIGHT)
	tap(KEY_E)
	check(seal.in_flight(2) and g.notes.count("walked_west_slip")==1,"boat completes route once")
	walk_time(.58)
	await frame("boat")
	tap(KEY_COMMA);walk_time(.1)
	check(seal.id==-1 and s.prints.leaf==2,"open the memory before the seal lands")
	tap(KEY_ESCAPE)
	await reenter()
	check(g.wayslip.impression.id==-1 and g.wayslip.stage(g,"west")==3,"save holds the stamps and no transient film")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.25).timeout
	print("WAYSIDE_SEAL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
