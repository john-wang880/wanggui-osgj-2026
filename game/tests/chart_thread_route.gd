extends "res://tests/chart_route.gd"

func point(at: Vector2, down: int = -1) -> void:
	var e: InputEventMouse
	if down < 0:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		e = move
	else:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = down != 0
		e = button
	e.position = g.renderer.get_global_transform_with_canvas()*at
	e.global_position = e.position
	root.push_input(e,true)

func run() -> void:
	dest = OS.get_cmdline_user_args()[0]
	graphics = OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("chart-thread-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	var q = g.chart_thread
	var chart: Dictionary = g.Guide.CHART
	tap(KEY_G)
	click_at(chart.market)
	point(chart.home,1)
	point(chart.tea)
	check(q.held and q.stretched and selected()=="tea" and g.guide_target=="","passing another village does not pin it")
	await capture("pull")
	point(Vector2(364,260),0)
	check(selected()=="market" and not q.held and g.guide_target.is_empty(),"a loose end restores the prior selection")
	point(chart.home,1)
	point(chart.loft)
	tap(KEY_ESCAPE)
	point(chart.loft,0)
	check(g.screen=="journal" and selected()=="market" and not q.held,"escape drops only the thread")
	point(chart.home,1)
	point(chart.tea)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	point(chart.tea,0)
	check(g.screen=="journal" and selected()=="market" and g.guide_target=="","a release after focus loss cannot move")
	click_at(chart.home)
	check(selected()=="home" and not q.held,"a tap still selects the current bank")
	point(chart.home,1)
	point(chart.west,0)
	check(g.screen=="walk" and g.guide_target=="west" and g.scene_walk.pin_id=="exit","a single stroke takes the first leg")
	for i in 640:
		if not g.scene_walk.destination.is_finite(): break
		g._physics_process(.016)
		g._process(.016)
	check(g.screen=="walk" and g.room=="home" and g.scene_walk.at_pin(g,"exit"),"stop at the door before crossing")
	tap(KEY_E)
	check(g.room=="street","cross on explicit action")
	tap(KEY_G)
	point(chart.west,1)
	point(chart.mill,0)
	check(selected()=="west" and g.guide_target=="west" and g.screen=="journal","a hidden mill is not a drop zone")
	point(chart.west,1)
	point(chart.tea+Vector2(9,20))
	await capture("bridge")
	point(chart.tea+Vector2(9,20),0)
	check(g.screen=="walk" and g.scene_walk.pin_id=="tea","drop on a caption across the bridge")
	tap(KEY_G)
	tap(KEY_F)
	click_at(chart.gauge)
	click_at(chart.west-Vector2(8,8))
	check(not q.held and selected()==g.Mark.ID,"a personal pencil mark is independently accessible")
	tap(KEY_ESCAPE)
	g.enter("market",Vector2(336,465),0)
	tap(KEY_G)
	point(chart.market,1)
	point(Vector2(391,233))
	check(selected()=="market" and g.guide_target=="tea","loose thread shows the current bank but keeps the old guide")
	await capture("loose")
	point(chart.tea)
	await capture("cross")
	point(chart.tea,0)
	check(g.scene_walk.pin_id=="north_e" and g.guide_target=="tea","the same guides choose the South Bridge crossing")
	tap(KEY_O)
	tap(KEY_ESCAPE)
	tap(KEY_S)
	tap(KEY_E)
	tap(KEY_D)
	point(chart.market,1)
	point(chart.shed,0)
	check(g.screen=="journal" and not q.held and not g.scene_walk.destination.is_finite(),"no gesture walk while reading from pause")
	g.hush()
	g.writer.poll(true)
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.2).timeout
	print("CHART_THREAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
