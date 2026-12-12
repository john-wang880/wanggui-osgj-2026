extends "res://tests/local_map_route.gd"

func send_button(local: Vector2, down: bool, which := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = g.minimap.get_global_transform_with_canvas() * local
	e.global_position = e.position
	e.button_index = which
	e.pressed = down
	root.push_input(e, true)

func press_map(local: Vector2, which := MOUSE_BUTTON_LEFT) -> void:
	send_button(local, true, which)
	send_button(local, false, which)
	g._process(.016)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("fold")
	use("exit")
	g._process(.4)
	var origin: Vector2 = g.hero
	var m = g.minimap
	var foot := Vector2(744.25,516.5)
	var river := Vector2(710,700)
	press_map(m.SIZE/2)
	check(m.expanded and m.fold.latched and not m.map_key_down, "tap opens paper without M")
	await capture("open")
	send_button(m.map_point(foot),true)
	send_button(Vector2(-10,90),false)
	check(not m.fold.dragging and not m.picker.pending and g.map_mark.is_empty(),"release off page cancels")
	click_world(foot)
	settle()
	g._process(.016)
	check(m.fold.can_go(m) and g.hero==origin, "click only marks the road")
	click_world(river)
	settle()
	g._process(.016)
	check(m.picker.rejected and not m.fold.can_go(m), "water hides the previous walk button")
	await capture("water")
	press_map(m.fold.GO.get_center())
	tap(KEY_O)
	check(g.scene_walk.pin_id.is_empty() and m.expanded and g.map_mark.p.distance_to(foot)<.002, "old destination does not start by accident")
	send_button(m.map_point(foot),true)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	g._process(.03)
	check(not m.fold.dragging and not m.expanded and not m.fold.latched, "focus loss releases paper")
	tap(KEY_M)
	g._process(.03)
	check(not m.cached_open, "small map hidden")
	press_map(m.fold.TAB.get_center())
	press_map(Vector2(10,10),MOUSE_BUTTON_RIGHT)
	check(not m.expanded and not m.cached_open, "right click restores folded tab")
	press_map(m.fold.TAB.get_center())
	press_map(Vector2(-15,100))
	check(not m.expanded and not g.scene_walk.destination.is_finite(), "outside click dismisses without walking")
	press_map(m.fold.TAB.get_center())
	send_button(m.map_point(river),true)
	check(m.fold.dragging and not m.fold.can_go(m),"drag previews before committing")
	send_button(m.map_point(foot),false)
	settle()
	g._process(.03)
	check(g.map_mark.p.distance_to(foot)<.002 and m.fold.can_go(m), "drag lands on the release point")
	await capture("bridge")
	press_map(m.fold.GO.get_center())
	check(g.hero==origin and not m.expanded and g.scene_walk.pin_id==g.Mark.ID, "begin a real walk")
	for i in 900:
		if g.scene_walk.pin_id.is_empty(): break
		var before: Vector2 = g.hero
		g._physics_process(.016)
		g._process(.016)
		check(before.distance_to(g.hero)<4 and g.can_stand(g.hero),"regular, walkable steps")
		if i==52: await capture("crossing")
	g._process(.03)
	check(g.screen=="walk" and g.hero.distance_to(foot)<g.Mark.ARRIVAL and g.scene_walk.pin_id=="","arrive without interaction")
	check(not m.cached_open and not g.show_minimap, "temporary map leaves saved preference alone")
	await capture("arrive")
	expand_map()
	click_world(origin)
	settle()
	tap(KEY_O)
	fold_map()
	check(not g.show_minimap and g.scene_walk.pin_id==g.Mark.ID,"O followed by M release leaves the trip running")
	tap(KEY_O)
	check(g.scene_walk.pin_id.is_empty(), "O can interrupt the walk")
	g.hush()
	g.writer.poll(true)
	# Give the audio thread a chance to release the last walking sound.
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.15).timeout
	print("FOLD_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
