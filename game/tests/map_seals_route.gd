extends "res://tests/map_label_route.gd"

func aim_at(m,point:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.position=m.get_global_transform_with_canvas()*point
	root.push_input(event,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("seals")
	use("exit");g._process(.4)
	var m=g.minimap
	press_map(m.SIZE/2)
	for id in ["home","lamp","tea","ferry_board"]:
		var place:Vector2=m.map_point(g.local_spots[id].p)
		aim_at(m,place)
		check(m.fold.preview(m)==id and not m.pencil.visible,"the seal lights without the crosshair "+id)
		aim_at(m,name_at(m,id))
		check(m.fold.preview(m)==id and not m.pencil.visible,"the label lights the same seal "+id)
	var tea:Vector2=m.map_point(g.local_spots.tea.p)
	aim_at(m,tea)
	await capture("tea")
	press_map(tea);settle()
	check(g.map_mark.get("landmark","")=="tea" and m.fold.can_go(m),"click the cup to reach the shop")
	await capture("pin")
	var bridge:=Vector2(744.25,516.5)
	send_button(tea,true);send_button(m.map_point(bridge),false);settle()
	check(not g.map_mark.has("landmark") and g.map_mark.p.distance_to(bridge)<.01,"drag off the seal onto a precise bridge point")
	tap(KEY_TAB)
	for i in m.legends.size():
		tap(KEY_K)
		if m.fold.focused=="lamp":break
	check(m.fold.focused=="lamp" and not m.pencil.visible,"only the lamp is highlighted")
	await capture("lamp")
	tap(KEY_RIGHT)
	check(m.fold.focused=="" and m.pencil.visible,"nudge to return to the precision pencil")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	g.enter("tea",g.Map.SPAWN.tea,1);g._process(.5)
	press_map(m.SIZE/2)
	await capture("kettle")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("MAP_SEALS ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
