extends "res://tests/caltrop_route.gd"

func stand_angle()->float:
	walk_time(.4)
	var prop = g.scene_view.chestnut_load
	check(prop.visible and prop.on_stand and not prop.on_shoulder,"baskets at the home stand")
	return prop.angle

func open_stand()->void:
	click_book((g.local_spots.chestnut_yoke.p-g.cam)*g.zoom_factor)
	arrive()
	check(g.screen=="caltrop_yoke","reach the stand")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("rack-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	var start:=stand_angle()
	check(start<-.10,"six fruits on the left lower that end")
	await capture("tilt")
	open_stand()
	check(g.chestnuts.tilt<0,"the close-up agrees with the room")
	tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_ESCAPE)
	check(is_zero_approx(stand_angle()),"equal weights bring the beam level")
	await capture("even")
	open_stand()
	tap(KEY_D);tap(KEY_D);tap(KEY_ESCAPE)
	check(is_equal_approx(stand_angle(),-start),"a reversed pair mirrors the first frame")
	await capture("right")
	await reenter()
	g.set_process(false)
	check(is_equal_approx(stand_angle(),-start),"the same side hangs low on reload")
	open_stand()
	tap(KEY_D);tap(KEY_D);tap(KEY_ESCAPE)
	check(stand_angle()<=.136 and caltrops().right==8,"do not push the basket through the floor")
	open_stand();tap(KEY_E);walk_time(.2)
	check(g.scene_view.chestnut_load.on_shoulder and not g.scene_view.chestnut_load.on_stand,"carry freely")
	haul(KEY_S,.27);tap(KEY_J);tap(KEY_ESCAPE);walk_time(.3)
	var prop = g.scene_view.chestnut_load
	check(not prop.on_shoulder and not prop.on_stand and is_zero_approx(prop.angle),"both baskets rest on the floor away from the rack")
	await capture("floor")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("RACK_WEIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
