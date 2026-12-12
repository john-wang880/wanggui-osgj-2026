extends "res://tests/fold_walk_route.gd"

func name_at(m,id:String)->Vector2:
	for entry in m.legends:
		if entry.id==id and entry.box.has_area():return entry.box.get_center()
	check(false,"name on paper "+id)
	return Vector2.ZERO

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("marks")
	use("exit")
	g._process(.4)
	var m=g.minimap
	var from:Vector2=g.hero
	press_map(m.SIZE/2)
	var tea:=name_at(m,"tea")
	var hover:=InputEventMouseMotion.new()
	hover.position=m.get_global_transform_with_canvas()*tea
	root.push_input(hover,true)
	check(m.fold.preview(m)=="tea" and m.pencil.position.distance_to(m.map_point(g.local_spots.tea.p))<.001,"hover the word, sight the door")
	await capture("name")
	press_map(tea)
	check(not m.picker.pending and m.walking_route.short_route,"a clear lane across Willow Bridge needs no grid wait")
	settle()
	g._process(.02)
	check(g.hero==from and m.fold.can_go(m) and g.map_mark.get("near","")=="茶铺","mark a real approach, not the roof")
	if not failures.is_empty():quit(1);return
	check(g.can_stand(g.map_mark.p) and g.local_spots.tea.p.distance_to(g.map_mark.p)<72.,"can stand near tea")
	await capture("tea")
	var bridge:=Vector2(744.25,516.5)
	send_button(tea,true)
	send_button(m.map_point(bridge),false)
	settle()
	check(g.map_mark.p.distance_to(bridge)<.01,"dragging off a name preserves precise pinning")
	press_map(name_at(m,"lamp"))
	settle()
	check(g.map_mark.near=="西渡低阶","steps by the water")
	await capture("steps")
	tap(KEY_TAB)
	tap(KEY_K)
	check(m.aiming and not m.fold.focused.is_empty(),"keyboard name mode")
	tap(KEY_LEFT)
	check(m.fold.focused.is_empty(),"an arrow returns to precise pencil aiming")
	for i in m.legends.size():
		tap(KEY_J)
		if m.fold.focused=="tea":break
	check(m.fold.focused=="tea","cycle to the shop")
	tap(KEY_O)
	check(m.aiming and m.expanded and g.scene_walk.pin_id.is_empty(),"no walk to the old steps while previewing tea")
	await capture("keys")
	tap(KEY_E)
	settle()
	g._process(.02)
	check(not m.aiming and g.map_mark.near=="茶铺","keyboard uses the same approach")
	tap(KEY_O)
	for i in 1300:
		if g.scene_walk.pin_id.is_empty():break
		g._physics_process(.016)
		g._process(.016)
	check(g.room=="street" and g.screen=="walk" and g.hero.distance_to(g.local_spots.tea.p)<75. and g.scene_walk.pin_id.is_empty(),"arrive outside the tea shop")
	await capture("door")
	g.hush()
	g.writer.poll(true)
	await create_timer(.28).timeout
	cleanup()
	await create_timer(.28).timeout
	print("MAP_LABEL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
