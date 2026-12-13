extends "res://tests/lamp_roll_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	collect_lamp();g.set_process(false)
	var page=g.lamp_marks
	var c=page.crescent
	click_book(g.renderer.Study.SPOTS[0])
	tap(KEY_E)
	var a:=Vector2(268,275)
	var b:=Vector2(340,241)
	mouse(a,true);glide(b);mouse(b,false)
	check(not c.active() and c.glint==0. and not c.from_right,"a straight shortcut gets reflected light")
	glide(Vector2(733,398))
	for j in 3:
		for i in 2:g._process(.12)
		await still("glow%d"%j)
	check(c.stroke.is_empty() and not g.world.identified and not g.world.has("lamp_tracing"),"light is not a tracing")
	for i in 20:g._process(.12)
	check(c.glint<0. and c.stroke.is_empty() and not g.world.identified,"the light settles without credit")
	await still("rest")
	mouse(b,true);glide(a);mouse(a,false)
	check(c.from_right and c.on_dent(0.).distance_to(b)<2.,"follow the starting end")
	g._process(.1)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(c.glint<0. and not c.active(),"rest on focus loss")
	mouse(a,true);glide(Vector2(308,276));mouse(Vector2(308,276),false)
	check(c.glint>=0.,"show the curve for a partial gesture")
	mouse(b,true)
	check(c.glint<0. and c.active(),"a new stroke always takes priority")
	glide(Vector2(330,258));glide(Vector2(308,276));mouse(a,false)
	check(g.world.identified and g.notes.count("owner")==1 and g.world.get("lamp_tracing",[]).size()==7,"keep only the final stroke")
	await still("remember")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("LAMP_GLINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
