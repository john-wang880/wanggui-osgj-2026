extends "res://tests/bank_hook_route.gd"

func stretch_hook() -> void:
	var pole: Vector2 = g.bank_hook.canvas(g,Vector2(454,620))
	var tray: Vector2 = g.bank_hook.canvas(g,g.landing.float_box(g).get_center())
	mouse(pole,true)
	lift_at(tray)
	mouse(tray,false)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("lamp-journey-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g.enter("street",Vector2(317,590),0)
	drift(.8)
	var journey = g.scene_walk.lamp_trip
	var hook = g.bank_hook
	var pole: Vector2 = hook.canvas(g,Vector2(454,620))
	var tray: Vector2 = hook.canvas(g,g.landing.float_box(g).get_center())
	var duck: Vector2 = hook.canvas(g,g.duck_course.world_box(g).get_center())
	mouse(duck,true)
	check(not journey.origin.is_finite() and g.scene_walk.by_duck,"duck keeps its own click")
	mouse(duck,false)
	g.scene_walk.stop()
	lift_at(pole)
	check(g.scene_walk.hover_id=="rack" and not g.scene_walk.hover_duck,"hover the painted bamboo handle")
	await capture("rack")
	mouse(pole,true)
	lift_at(tray)
	check(journey.lifted and journey.over_tray(g,tray),"the destination is the floating tray")
	await capture("lift")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(tray,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not journey.lifted and not g.world.hook and not g.scene_walk.destination.is_finite(),"losing focus puts the hook back")
	mouse(pole,true)
	lift_at(tray+Vector2.RIGHT*70)
	mouse(tray+Vector2.RIGHT*70,false)
	check(not g.scene_walk.destination.is_finite() and not g.world.hook,"open water is not the lamp")
	stretch_hook()
	check(journey.leg==journey.Leg.RACK and not g.world.hook,"the hook waits at the rack")
	key(KEY_A,true)
	g._physics_process(.02)
	key(KEY_A,false)
	check(journey.leg==journey.Leg.NONE and not g.world.hook,"walking away cancels before pickup")
	stretch_hook()
	for i in 200:
		if g.world.hook:break
		g._physics_process(1./60)
	check(g.world.hook and g.active=="hook" and g.hero.distance_to(g.local_spots.rack.p)<78 and journey.leg==journey.Leg.STEP,"collect only when close enough")
	await capture("step")
	key(KEY_D,true)
	g._physics_process(.02)
	key(KEY_D,false)
	check(g.world.hook and journey.leg==journey.Leg.NONE and g.screen=="walk","stepping away keeps the borrowed pole")
	g.world.hook=false
	g.active="hands"
	g.chosen_spot="rack"
	check(g.renderer.secondary_action(g.closest())==["空格","下阶捞灯"],"keyboard alternative at the lending rack")
	tap(KEY_SPACE)
	arrive()
	check(g.screen=="bank_hook" and g.Map.WEST_STEPS.has_point(g.hero),"the keyboard takes the same steps")
	if g.screen=="bank_hook": tap(KEY_ESCAPE)
	g.world.hook=false
	g.active="hands"
	g.enter("street",Vector2(317,590),0)
	drift(.8)
	stretch_hook()
	arrive()
	drift(.8)
	check(g.screen=="bank_hook" and g.world.hook and not g.world.lamp and g.zoom_factor>2.1,"both legs end in a playable close-up")
	await capture("bank")
	if g.screen=="bank_hook":
		take_grip()
		move_tip(hook.TWIG)
		move_tip(hook.TWIG+hook.LEVER)
		mouse(hook.canvas(g,hook.rest(g)),false)
		check(g.world.get("landing_branch_free",false) and not g.world.lamp,"the player frees the branch")
		take_grip()
		move_tip(hook.ring(g))
		move_tip(hook.SHORE)
		check(g.screen=="interact" and g.source=="lamp_detail" and g.world.lamp and g.notes.count("dock_hook")==1 and not g.world.identified,"land exactly one lamp and leave its marks to investigate")
	g.hush()
	g.writer.poll(true)
	await create_timer(.2).timeout
	cleanup()
	await create_timer(.25).timeout
	print("LAMP_JOURNEY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
