extends "res://tests/map_stitches_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("stops");use("exit");g._process(.4)
	var m=g.minimap
	var hud=g.renderer.Hud
	g.greeting.doorstep_time=5.5
	press_map(m.SIZE/2)
	var tea:=name_at(m,"tea")
	press_map(tea);settle()
	press_map(tea)
	check(m.fold.on_trip(g) and g.greeting.doorstep_time==0 and hud.named_stop(g,true)=="tea","a chosen journey replaces the old directions")
	for i in 1300:
		if not m.fold.on_trip(g):break
		g._physics_process(.016);g._process(.016)
		if i==110:await capture("bridge")
	check(hud.named_stop(g,false)=="tea" and g.map_arrival=="tea" and g.guide_target=="","one arrival seal without the long toast")
	await capture("door")
	g.alert("炉火还旺着。")
	check(hud.named_stop(g,false)=="" and g.map_arrival=="","the next message owns the space")
	await capture("story")
	press_map(m.SIZE/2)
	var home:=name_at(m,"home")
	press_map(home);settle()
	tap(KEY_O)
	for i in 1300:
		if not m.fold.on_trip(g):break
		g._physics_process(.016);g._process(.016)
	check(hud.named_stop(g,false)=="home","the home seal works on keyboard arrival")
	await capture("house")
	for i in 210:g._process(.016)
	check(hud.named_stop(g,false)=="","location heading returns after arrival")
	await capture("bank")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("MAP_STOP ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
