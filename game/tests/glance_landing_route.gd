extends "res://tests/glance_drag_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tray-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	g.enter("street",Vector2(317,590),0);settle()
	var lens=g.glance
	var thread=lens.thread
	var trip=g.scene_walk.lamp_trip
	var start:Vector2=g.hero
	tap(KEY_X)
	var pole:Vector2=lens.points[detail(lens,"rack")].at
	var lamp:Vector2=lens.points[detail(lens,"lamp")].at
	lift_at(lamp);tap(KEY_SPACE)
	check(thread.origin>=0 and not lens.reading_card().has_point(pole),"spot a way to reach the tray")
	await frame("question")
	lift_at(pole);tap(KEY_E)
	check(thread.landing(lens) and g.hero==start and not g.world.hook,"match without taking the hook")
	await frame("match")
	tap(KEY_E)
	check(trip.leg==trip.Leg.RACK and not g.world.hook,"first walk to the rack")
	key(KEY_A,true);g._physics_process(.025);key(KEY_A,false)
	check(trip.leg==trip.Leg.NONE and not g.world.hook,"turn away before picking it up")
	tap(KEY_X)
	pole=lens.points[detail(lens,"rack")].at
	lamp=lens.points[detail(lens,"lamp")].at
	touch_glance(pole,true);lift_at(lamp);touch_glance(lamp,false)
	check(thread.landing(lens) and not g.world.hook,"a drag in the opposite direction")
	await frame("ready")
	click_book(lens.walk_button().get_center())
	arrive();walk_time(.86)
	check(g.screen=="bank_hook" and g.world.hook and not g.world.lamp and g.Map.WEST_STEPS.has_point(g.hero),"step down and take the pole in hand")
	await frame("low")
	tap(KEY_ESCAPE);settle();tap(KEY_X)
	check(not thread.links.has(detail(lens,"rack")),"no second loan")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("GLANCE_LANDING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
