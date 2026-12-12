extends "res://tests/hand_to_person_route.gd"

func eye(p:Vector2)->Vector2:return (p-g.cam)*g.zoom_factor

func room_drag(destination:Vector2)->void:
	drag_piece(eye(g.bowl_setting.BENCH_FACE.get_center()),eye(destination))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("first-bowl-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g._process(.6);var b=g.bowl_setting;var before:Vector2=g.hero
	room_drag(g.Map.Supper.TABLE+Vector2(-28,-77))
	check(g.Map.Supper.where(g.world)=="bench" and not g.scene_walk.destination.is_finite() and not g.notes.has("rice_saved"),"dropping on the actual dishes leaves the real bowl on its stool")
	mouse(eye(b.BENCH_FACE.get_center()),true);lift_at(eye(b.PLACE_FACE.get_center()))
	g.scene_view.sync()
	check(b.dragging_bowl() and g.scene_view.bowl_bench.bowl_state == "empty", "the moving bowl is the only one drawn")
	await capture("矮凳上的青碗和桌边空位在同一间屋里")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(eye(b.PLACE_FACE.get_center()),false)
	check(not b.drag_from_room and not g.scene_walk.destination.is_finite(),"losing focus cancels a pointing gesture before any carrying starts")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	g.scene_view.sync()
	check(g.scene_view.bowl_bench.bowl_state == "bench", "the bowl comes back on an interrupted drag")
	room_drag(b.PLACE_FACE.get_center() + Vector2(0, 31))
	check(g.scene_walk.spot_id=="rice_bench" and g.hero==before and g.Map.Supper.where(g.world)=="bench","the first step of a single drag walks to the real bench")
	for frame in 500:
		if g.Map.Supper.where(g.world)=="hand":break
		g._physics_process(1./60.)
	check(g.Map.Supper.where(g.world)=="hand" and g.scene_walk.spot_id=="chair","walked the first leg and lifted the single existing bowl")
	key(KEY_A,true);g._physics_process(.03);key(KEY_A,false)
	check(not g.scene_walk.destination.is_finite() and g.Map.Supper.where(g.world)=="hand","ordinary walking interrupts the second leg with the bowl still in the child's hands")
	approach("chair");tap(KEY_R)
	check(g.screen=="bowl_setting","bring the same carried bowl to the table on foot")
	drag_piece(b.center,Vector2(114,199));tap(KEY_E)
	check(b.words.contains("菜盘") and not g.notes.has("rice_saved"),"the occupied dishes reject the bowl")
	drag_piece(b.center,Vector2(452,258));tap(KEY_E)
	check(b.words.contains("水印"),"the empty wood and the chair's worn place feel different")
	drag_piece(b.center,b.RING);click_book(b.SET.get_center())
	check(b.words.contains("转一转") and not g.notes.has("departure"),"the old ring alone has not oriented the repaired rim")
	tap(KEY_R);tap(KEY_R);tap(KEY_ESCAPE);await reenter();approach("chair");tap(KEY_R);b=g.bowl_setting
	check(b.center.distance_to(b.RING)<1 and absf(b.angle-PI/4.)<.005 and g.Map.Supper.where(g.world)=="hand","the exact unfinished angle and bowl position survive a title reload")
	drag_piece(b.nail(),b.center+b.center.direction_to(b.WINDOW)*b.RADIUS)
	await capture("青碗落在旧水印上，锔钉朝窗")
	click_book(b.SET.get_center())
	check(g.speaker=="阿芸" and g.lines[0].contains("西渡还有客") and g.world.rice_place=="table" and g.notes.has("bowl_by_window") and g.notes.has("departure"),"actual placement prompts the mother's first main-story clue before asking any menu question")
	finish_talk();await reenter()
	check(not g.local_spots.has("rice_bench") and not g.world.has("bowl_laying") and g.notes.count("rice_saved")==1,"a completed setting leaves no second bowl or obsolete draft")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	chapter_file=dest.path_join("straight-to-chair-%d.cfg"%Time.get_ticks_usec());spawn();tap(KEY_ENTER);g._process(.4);b=g.bowl_setting
	room_drag(b.PLACE_FACE.get_center());arrive()
	check(g.screen=="bowl_setting" and g.Map.Supper.where(g.world)=="hand","a single drag from the new-game camera reaches the close view after both real walking legs")
	for i in 14:tap(KEY_RIGHT)
	tap(KEY_UP)
	for i in 9:tap(KEY_R)
	tap(KEY_E)
	check(g.notes.has("bowl_by_window") and g.notes.has("rice_saved"),"complete the place setting with the keyboard")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	chapter_file=dest.path_join("first-space-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g._process(.5)
	check(g.bowl_setting.first_offer(g), "first meal is offered while the opening help is visible")
	tap(KEY_SPACE)
	check(g.scene_walk.spot_id == "rice_bench" and g.hero == before, "the keyboard starts a real walk")
	arrive()
	check(g.screen == "bowl_setting" and not g.show_first_steps, "space reaches the same table as dragging")
	tap(KEY_ESCAPE);tap(KEY_SPACE)
	check(g.screen == "walk" and not g.scene_walk.destination.is_finite(), "the one-time shortcut retires after walking")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("BOWL_SETTING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
