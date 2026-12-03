extends "res://tests/river_skiff_route.gd"

func drag_to(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at;e.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(e,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("cast-off-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走")
	point_world(Vector2(370,744));point_world(Vector2(380,854));point_world(Vector2(383,951))
	check(g.room=="street" and not g.world.get("borrowed_skiff",false),"leave the house without first obtaining permission through a menu")
	check(g.local_spots.has("river_skiff") and g.scene_walk.target_at(g,g.skiff.TIED[0])=="river_skiff","a fresh player's boat is visible and clickable")
	await capture("家门外的红桩与小划子")
	point_world(g.skiff.TIED[0])
	var line=g.cast_off
	await capture("岸边绷着一根缆绳")
	check(g.screen=="skiff_cast_off","click on the boat from the doorstep to reach the actual line")
	click_book(line.POST);check(not line.off_post and line.words.contains("咬住"),"a taut loop holds the boat")
	mouse(line.rope_point(.5),true);glide(.8);mouse(line.rope_point(.5),false)
	var drawn:float=line.hull_x
	glide(.5);check(line.hull_x>drawn and line.hull_x<line.DRIFT,"tide takes the skiff out slowly when released")
	key(KEY_LEFT,true);glide(.35);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stopped:float=line.hull_x
	glide(.8);check(line.hull_x==stopped and not line.pulling,"focus loss puts the line down and pauses the water")
	tap(KEY_E);check(not line.off_post,"resume input does not take the loop off the post")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题")
	g.hush();g.writer.poll(true)
	var keys_checkpoint:=chapter_file+".keys.cfg"
	check(DirAccess.copy_absolute(chapter_file,keys_checkpoint)==OK,"keep the actual partial haul for a separate keyboard continuation")
	await create_timer(.25).timeout;cleanup();spawn();tap(KEY_ENTER)
	point_world(g.skiff.FEET[0]-Vector2(0,8));line=g.cast_off
	check(g.screen=="skiff_cast_off" and absf(line.hull_x-stopped)<10,"the small drift resumes from the saved length of line")
	mouse(line.rope_point(.48),true);glide(2.4);mouse(line.rope_point(.48),false)
	await capture("把绷紧的缆绳收出个弯")
	mouse(line.POST,true);drag_to(line.POST-Vector2(0,15));mouse(line.POST-Vector2(0,15),false)
	check(not line.off_post,"a short lift settles back under the post's head")
	mouse(line.POST,true);drag_to(line.POST-Vector2(0,58));mouse(line.POST-Vector2(0,58),false)
	check(line.off_post and not g.world.get("borrowed_skiff",false),"lifting the slack loop frees the rope without launching")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();spawn();tap(KEY_ENTER)
	point_world(g.skiff.shore_point(g.world));line=g.cast_off
	check(line.off_post and g.screen=="skiff_cast_off","the boat rests alongside without replacing the loop")
	click_book(line.stern())
	check(g.screen=="river_skiff" and g.world.get("borrowed_skiff",false) and not g.world.has("skiff_line"),"step into the same navigable skiff and clear the line save")
	paddle_to(g.skiff.BERTHS[1],Vector2(169,146));tap(KEY_E);tied_at(1)
	check(not g.skiff.waiting("street",g.world),"leaving the boat in the market leaves the doorstep empty")
	point_world(g.skiff.TIED[1]);paddle_to(g.skiff.BERTHS[0]);tap(KEY_E);tied_at(0)
	point_world(g.skiff.TIED[0])
	check(g.screen=="river_skiff","the already-borrowed boat keeps its quick return from shore")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup()
	chapter_file=keys_checkpoint;spawn();tap(KEY_ENTER)
	point_world(g.skiff.TIED[0]);key(KEY_LEFT,true);glide(2);key(KEY_LEFT,false);tap(KEY_E)
	check(g.cast_off.off_post and g.screen=="skiff_cast_off","keyboard lifts a slack line")
	tap(KEY_ENTER);check(g.screen=="river_skiff","keyboard steps aboard")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("SKIFF_CAST_OFF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
