extends "res://tests/bridge_steps_route.gd"

func steps_button()->Vector2:
	var ui=g.prompts
	var rows:Array=ui.layout(g.renderer,g,ui.active_spot(g))
	for item in rows:
		if item.code==KEY_SPACE:
			var center:Vector2=item.box.get_center()
			check(ui.ZONE.encloses(item.box) and ui.hit(g.renderer,g,center)==KEY_SPACE,"the whole step target fits on screen")
			return center
	return Vector2.INF

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("river-count-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	approach("mother");tap(KEY_U);walk_time(.5);use("exit");walk_time(.4)
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(732,519));finish_talk();walk_time(.32)
	check(Boards.can_pace(g),"counting available after her story")
	await frame("first")
	var button:=steps_button()
	check(button.is_finite(),"the next step takes precedence over looking over the rail")
	if failures.is_empty():
		var hover_event:=InputEventMouseMotion.new()
		hover_event.position=g.renderer.get_global_transform_with_canvas()*button
		root.push_input(hover_event,true)
		await frame("close")
		click_book(button);walk_time(1.)
		check(Boards.number(g)==1,"one button, one step")
		await frame("one")
		tap(KEY_U);walk_time(.2)
		check(not steps_button().is_finite(),"stepping aside restores nearby actions")
		await frame("rest")
		tap(KEY_U);walk_time(.4)
		g.picture.switch(g,true);walk_time(.22)
		check(g.picture.compact and steps_button()==button,"the counting key stays put in lightweight mode")
		for i in range(1,4):
			click_book(button);walk_time(1.2)
			check(g.world[Boards.KEY].count==i+1,"one touch per stone")
			await frame("step"+str(i+1))
		check(g.notes.count(Boards.NOTE)==1 and not steps_button().is_finite(),"give the corner back")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("RIVER_COUNT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
