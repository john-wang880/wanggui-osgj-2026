extends "res://tests/skiff_sail_route.gd"

func project(wet:Vector2)->Vector2:
	return g.skiff.deck.camera(g.skiff)*wet

func motion(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true)

func grip_position(side:int)->Vector2:
	return project(g.skiff.sail.clew(g.skiff) if side==2 else g.skiff.deck.tip(g.skiff,side))

func draw_blade(side:int,travel:float)->void:
	var at:=grip_position(side)
	var end:Vector2=at+Vector2.DOWN.rotated(g.skiff.bearing)*travel*g.skiff.deck.scale_factor
	mouse(at,true);motion(end);mouse(end,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("deck-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	click_book(g.skiff.deck.SWITCH.get_center());glide(.5)
	var initial:Vector2=g.skiff.pos
	var before:float=g.skiff.bearing
	check(g.skiff.deck.close and g.skiff.deck.scale_factor>2.4,"board view is available before owning the sail")
	await capture("从红桩坐到船边")
	draw_blade(-1,2);glide(.2)
	check(g.skiff.pos==initial and is_equal_approx(before,g.skiff.bearing),"tapping a blade cannot move the boat")
	draw_blade(-1,26);glide(.26)
	check(g.skiff.pos.distance_to(initial)>10 and g.skiff.bearing>before+.24,"a full left stroke moves the hull and yaws it right")
	draw_blade(1,26);glide(.24)
	check(absf(g.skiff.bearing-before)<.05,"matched strokes cancel the turn")
	tap(KEY_R);initial=g.skiff.pos
	draw_blade(1,-22);glide(.2)
	check((g.skiff.pos-initial).dot(Vector2.DOWN.rotated(before))>3 and g.skiff.bearing>before,"pushing a blade reverses both travel and yaw")
	tap(KEY_R);mouse(grip_position(-1),true)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(g.skiff.deck.grip==0 and g.skiff.anchored,"an interrupted stroke releases the blade")
	var target:Vector2=g.skiff.pos+Vector2(23,-56)
	click_book(project(target));glide(3)
	check(g.skiff.pos.distance_to(target)<12,"close-view water clicks use the projected river position")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();spawn();tap(KEY_ENTER)
	check(g.skiff.deck.close and g.skiff.deck.grip==0,"continue on deck with hands free")
	tap(KEY_C);glide(.5);paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);tap(KEY_C);glide(.5);tap(KEY_R)
	var trim:float=g.skiff.sail.sheet
	draw_blade(2,-23)
	check(g.skiff.sail.sheet>trim+40 and g.skiff.sail.clean_leg,"ease the knot on the moving cloth without dipping an oar")
	draw_blade(2,18);check(g.skiff.sail.sheet<trim+20,"pull towards the stern to shorten the sheet")
	draw_blade(2,-26)
	click_book(project(g.skiff.pos+Vector2(120,15)));glide(.55)
	await capture("手边的风帆")
	check(g.skiff.sail.fullness(g.skiff)>.5,"the sheet pulled on deck powers the same sail")
	tap(KEY_C);glide(.5);paddle_to(g.skiff.BERTHS[2])
	tap(KEY_C);glide(.5);click_book(g.skiff.LAND.get_center());tied_at(2)
	check(g.world.get("wind_to_reeds",false),"using the physical rope preserves the wind-only crossing")
	g.hush();g.writer.poll(true);await create_timer(.26).timeout;cleanup();await create_timer(.26).timeout
	print("SKIFF_DECK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
