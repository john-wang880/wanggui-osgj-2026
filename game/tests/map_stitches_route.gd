extends "res://tests/map_seals_route.gd"

func sight(m,id:String)->void:
	aim_at(m,name_at(m,id))
	m.sync(.01)
	for frame in 1200:
		if not m.preview_route.waiting:break
		m.sync(.016)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("thread")
	use("exit");g._process(.4)
	var m=g.minimap
	var line=m.preview_route
	press_map(m.SIZE/2)
	sight(m,"tea")
	check(line.id=="tea" and line.points.size()>=3 and line.visible,"hot tea door projects a route over the bridge")
	check(g.map_mark.is_empty() and g.guide_target=="" and m.walking_route.target=="","preview does not set a target")
	var intended:PackedVector2Array=line.points.duplicate()
	await capture("tea")
	press_map(name_at(m,"tea"));settle();m.sync(.016)
	check(not line.visible and m.trail.visible and intended==m.trail.points,"dotted ink matches the chosen path")
	var mark:Dictionary=g.map_mark.duplicate()
	sight(m,"lamp")
	check(line.id=="lamp" and line.points.size()>=2 and not m.trail.visible,"show one path at a time")
	await capture("steps")
	aim_at(m,Vector2(276,16));m.sync()
	check(not line.visible and m.trail.visible and m.trail.points==intended and g.map_mark==mark,"moving off the name restores the previous ink")
	tap(KEY_TAB)
	for i in m.legends.size():
		tap(KEY_K)
		if m.fold.focused=="lamp":break
	m.sync()
	check(line.id=="lamp" and not line.points.is_empty(),"keyboard sees the same approach")
	tap(KEY_LEFT);m.sync()
	check(not line.visible and g.map_mark==mark,"nudge the pencil without writing over the pin")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	g.enter("hinge",Vector2(615,514),0);g._process(.5)
	press_map(m.SIZE/2)
	sight(m,"hinge_east")
	check(line.blocked and line.points.is_empty() and not line.waiting,"no dotted trail through the open gap")
	await capture("gap")
	sight(m,"hinge_west")
	check(not line.blocked and not line.points.is_empty(),"reachable bank clears the warning")
	await capture("west")
	tap(KEY_ESCAPE);m.sync()
	check(not line.visible and g.map_mark==mark,"closing preserves the original pin")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("MAP_STITCHES ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
