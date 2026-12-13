extends "res://tests/lock_ink_route.gd"

var draws:=0

func count_paint()->void:
	draws+=1

func watch(how_many:int,move:bool)->int:
	draws=0
	for i in how_many:
		if move:
			var e:=InputEventMouseMotion.new()
			e.position=g.renderer.get_global_transform_with_canvas()*Vector2(148+13*i,181)
			root.push_input(e,true)
		walk_time(.05)
		if graphics:
			await process_frame
			await RenderingServer.frame_post_draw
	return draws

func shade(tag:String,f)->void:
	g.renderer.draw.connect(count_paint)
	await swatch(tag+"live")
	var flowing:=await watch(6,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	var stopped:float=f.clock
	await swatch(tag+"rest")
	check(f.paused and (not graphics or draws>flowing),"paint a pause on losing focus")
	var still:=await watch(12,false)
	var moved:=await watch(12,true)
	check(f.paused and f.clock==stopped,"the tide stops")
	tap(KEY_ESCAPE)
	var again:=await watch(6,false)
	check(not f.paused and f.clock>stopped,"the tide resumes")
	await swatch(tag+"back")
	print("FLOW ",tag," ",[flowing,still,moved,again])
	if graphics:check(still==0 and moved==0 and flowing==6 and again==6,"only repaint a moving boat or a new pause")
	g.renderer.draw.disconnect(count_paint)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await lock_trip()
	await shade("gate",g.market_lock)
	await done_bank()
	var first:=failures.duplicate()
	failures.clear()
	await doorstep("second")
	tap(KEY_2);walk_time(3.5)
	wait_for_boat(1);tap(KEY_C);walk_time(3.4);tap(KEY_C);walk_time(.3);finish_talk();walk_time(.2)
	tap(KEY_T);walk_time(.65)
	check(g.screen=="bamboo_inlet","take the bamboo boat")
	g.picture.switch(g,true);walk_time(.17)
	await shade("bend",g.bamboo_inlet)
	failures.append_array(first)
	await done_bank()
	print("BOAT_PAUSE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
