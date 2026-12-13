extends "res://tests/lamp_turn_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for mouse_only in [false,true]:
		collect_lamp();feel()
		var n=g.renderer.Narration
		check(n.can_ask(g) and not n.can_pass(g),"Shen can advise, but cannot yet touch the cord")
		await capture("alone")
		tap(KEY_R)
		check(g.screen=="talk" and not g.notes.has("fiber_witness"),"no handing the cut end across the river")
		if mouse_only:click_book(n.VISIT.get_center())
		else:tap(KEY_O)
		check(g.screen=="walk" and g.active=="lamp" and g.scene_walk.reply_action=="strand","go on foot with the actual object")
		if not mouse_only:
			key(KEY_D,true);g._physics_process(.05);key(KEY_D,false);arrive()
			check(g.screen=="walk" and g.scene_walk.reply_action=="" and not g.notes.has("fiber_witness"),"interruption keeps the observation but no testimony")
		else:
			arrive()
			check(g.screen=="talk" and g.speaker=="沈娘" and g.notes.count("fiber_witness")==1 and not g.notes.has("mill_iron"),"Shen suggests a comparison without identifying the hook")
			check(not n.can_ask(g) and g.hero.distance_to(g.local_spots.boatwoman.p)<78,"a first-hand reply at the quay")
			await capture("reply")
		await close_bench_session()
	print("LAMP_WITNESS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
