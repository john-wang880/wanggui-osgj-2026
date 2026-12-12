extends "res://tests/tray_trace_route.gd"

func reach(id:String) -> void:
	var nav=g.minimap.walking_route
	nav.configure(g)
	var path:PackedVector2Array=nav.early_path(g,g.guided_spot())
	check(path.size()>=2 and nav.valid_path(g,path),"the footpath to "+id+" is ready before the grid")
	print("EARLY ",id," ",path)
	tap(KEY_O)
	tap(KEY_E)
	check(g.screen=="walk" and g.scene_walk.pin_id==id,"pressing E too early cannot open a nearby prop")
	for i in 540:
		if g.scene_walk.pin_id.is_empty(): break
		g._physics_process(1./60.)
		g._process(1./60.)
	check(g.screen=="walk" and g.closest().get("id")==id,"the correct threshold is in reach")
	g._process(.5)
	await capture(id)
	tap(KEY_E)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	collect_net_lamp()
	keyboard_lift()
	tap(KEY_E)
	tap(KEY_O)
	await reach("into_shed")
	check(g.room=="shed" and g.guide_note=="tray_thread","a signed path across the doorstep")
	await reach("shed_table")
	check(g.screen=="shed_bench" and not g.notes.has("shed_patch"),"follow the wet thread to the repair table without solving it")
	await capture("table")
	await close_bench_session()
	collect_lamp()
	keyboard_lift()
	tap(KEY_E)
	tap(KEY_O)
	await reach("rack")
	check(g.screen=="interact" and g.source=="rack","the hook trail ends at its bench")
	await close_bench_session()
	print("TRACE_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
