extends "res://tests/kite_focus_route.gd"

var draws:=0
func painted()->void:
	draws+=1

func feed(ticks:int)->int:
	if graphics:
		await process_frame
		await RenderingServer.frame_post_draw
	draws=0
	for i in ticks:
		walk_time(.025)
		if graphics:
			await process_frame
			await RenderingServer.frame_post_draw
	return draws

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("spool-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("放飞纸燕");settle();walk_time(.65)
	var k=g.kite
	g.renderer.draw.connect(painted)
	await frame("short")
	key(KEY_SPACE,true)
	var paying:=await feed(16)
	await frame("pay")
	key(KEY_SPACE,false)
	check(k.knot()>40 and k.knot()<54 and not k.steering(),"a little less than a third of the thread")
	var mid:int=k.knot()
	walk_time(.35)
	check(k.knot()==mid,"releasing holds the red knot")
	await frame("stop")
	mouse(k.PAY.get_center(),true);walk_time(2.)
	var end:=await feed(14)
	mouse(k.PAY.get_center(),false)
	check(k.knot()==144 and not k.steering(),"pay the rest by hand")
	await frame("long")
	mouse(k.REEL_IN.get_center(),true)
	var taking:=await feed(15)
	await frame("back")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(Vector2.ZERO,false)
	check(k.winding==0 and k.knot()<115,"release line with the window")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	if graphics:
		check(paying==16 and taking==15,"the line moves throughout both strokes")
		check(end==0,"a still knot does not keep painting")
	g.renderer.draw.disconnect(painted)
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("KITE_KNOT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"paints":[paying,end,taking]}))
	quit(0 if failures.is_empty() else 1)
