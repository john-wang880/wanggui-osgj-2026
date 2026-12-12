extends "res://tests/bowl_setting_route.gd"

func by_window(tag: String) -> void:
	chapter_file=dest.path_join("bowl-sun-"+tag+"-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g._process(.45)
	tap(KEY_SPACE)
	arrive()
	g._process(.4)
	check(g.screen=="bowl_setting","carry the rice to the table")

func shine(step: float) -> void:
	var b = g.bowl_setting
	for i in 510:
		g._process(step)
		if b.sun.aligned(b):return
	check(false,"missed the light")

func done() -> void:
	check(g.screen=="talk" and g.lines[0].contains("西渡还有客") and g.notes.count("departure")==1,"mother responds once")
	check(g.world.rice_place=="table" and not g.world.has("bowl_laying"),"only the real bowl is left")
	g.hush()
	g.writer.poll(true)
	await create_timer(.23).timeout
	cleanup()
	await create_timer(.15).timeout

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	by_window("slow")
	var b=g.bowl_setting
	await capture("table")
	key(KEY_SPACE,true)
	g._process(.10)
	g._process(.10)
	check(b.center.x>b.START.x and b.center.x<b.RING.x,"the bowl slides across real wood")
	key(KEY_SPACE,false)
	check(not b.sun.holding(b) and not g.notes.has("departure") and g.screen=="bowl_setting","early release retains an incomplete draft")
	key(KEY_SPACE,true)
	for i in 7:g._process(.1)
	check(b.angle<0. and not b.sun.aligned(b),"turn toward the nearer side")
	await capture("ray")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stopped: float=b.angle
	g._process(.2)
	key(KEY_SPACE,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(b.angle==stopped and b.grip=="" and g.screen=="bowl_setting","focus loss stops the bowl before a missed key-up")
	tap(KEY_ESCAPE)
	await reenter()
	approach("chair")
	tap(KEY_R)
	b=g.bowl_setting
	check(b.grip=="" and absf(b.angle-stopped)<.001,"restore the angle with both hands free")
	key(KEY_SPACE,true)
	shine(.18)
	check(b.sun.rang and g.screen=="bowl_setting" and not g.notes.has("departure"),"entering the light does not automatically settle the bowl")
	for i in 3:g._process(.18)
	check(b.sun.aligned(b),"slow frames still give time to release")
	await capture("spark")
	key(KEY_SPACE,false)
	await capture("memory")
	await done()
	by_window("pointer")
	b=g.bowl_setting
	mouse(b.SET.get_center(),true)
	shine(.033)
	mouse(Vector2(425,370),false)
	check(g.screen=="bowl_setting" and b.grip.is_empty() and not g.notes.has("departure"),"dragging off the hold button cancels even if the nail shines")
	tap(KEY_R)
	tap(KEY_R)
	mouse(b.SET.get_center(),true)
	shine(1./60.)
	mouse(b.SET.get_center(),false)
	await done()
	by_window("latency")
	b=g.bowl_setting
	key(KEY_SPACE,true)
	shine(.065)
	for i in 20:
		if not b.sun.aligned(b):break
		g._process(.065)
	g._process(.1)
	check(not b.sun.aligned(b) and b.sun.glowing(b),"the glint persists through a delayed input frame")
	key(KEY_SPACE,false)
	await done()
	by_window("late")
	b=g.bowl_setting
	key(KEY_SPACE,true)
	shine(1./60.)
	for i in 21:g._process(.08)
	key(KEY_SPACE,false)
	check(g.screen=="bowl_setting" and not g.notes.has("departure") and not b.sun.aligned(b),"overshooting calls for another turn")
	key(KEY_SPACE,true)
	shine(.025)
	key(KEY_SPACE,false)
	await done()
	print("BOWL_SUN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
