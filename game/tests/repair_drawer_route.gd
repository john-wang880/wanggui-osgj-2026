extends "res://tests/stone_skip_route.gd"

func bag_pattern()->void:
	tap(KEY_Q)
	for i in g.carried_items().size():
		if g.menu_items()[g.focus]==g.repair_drawer.ITEM:break
		tap(KEY_S)
	tap(KEY_E)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("repair-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g._process(.5)
	var drawer=g.repair_drawer
	point_world(drawer.FACE.get_center())
	check(g.screen=="repair_drawer" and g.room=="home" and not drawer.loose(),"click the existing red cabinet from initial spawn and physically walk to the drawer")
	if g.screen!="repair_drawer":cleanup();quit(1);return
	check(drawer.tool_at(drawer.START[1]+Vector2(58,-20))==0,"the opening in the scissor handle exposes the actual cloth beneath")
	tap(KEY_F);tap(KEY_E);check(not g.notes.has("lamp_pattern") and drawer.words.contains("压纸"),"paper pinned by real tools cannot be taken by keyboard")
	await capture("开局拉开红木柜，薄纸压在剪子和布下面")
	drag_piece(drawer.START[1],Vector2(583,251))
	check(drawer.pos[1]==drawer.START[1],"drawer dividers physically prevent laying the scissors across two compartments")
	drag_piece(drawer.START[1],Vector2(727,151))
	mouse(drawer.START[0],true);pointer_move(Vector2(725,356));g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(Vector2(725,356),false)
	check(drawer.pos[0]==drawer.START[0] and not g.notes.has("lamp_pattern"),"interrupting the grip leaves the cloth on the original paper")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);await reenter()
	approach(drawer.ID);tap(KEY_E);drawer=g.repair_drawer
	check(drawer.pos[1]==Vector2(727,151) and not drawer.loose(),"reopen the same drawer with its scissors still in the upper compartment")
	tap(KEY_LEFT);tap(KEY_E)
	for i in 20:tap(KEY_RIGHT)
	for i in 4:tap(KEY_DOWN)
	tap(KEY_E)
	check(drawer.loose() and drawer.pos[0].x>650,"rearrange the other item with the keyboard, uncovering the drawing")
	click_book(drawer.SAMPLE)
	check(g.world.get("lamp_pattern",false) and g.carried_items().has(drawer.ITEM) and not g.world.identified,"take only a paper pattern from the drawer")
	await capture("挪开的工具还在各自的格里")
	tap(KEY_ESCAPE);bag_pattern();check(g.screen=="repair_paper" and not g.world.lamp,"before finding the lamp the paper can only be unfolded and read")
	tap(KEY_ESCAPE);tap(KEY_Q);use("exit");choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	check(g.source=="lamp_detail" and g.world.lamp and not g.world.identified,"recover the physical lantern at the west steps")
	pick("翻看灯底的补片");tap(KEY_E);click_book(g.lamp_marks.MATCH_PAPER.get_center())
	check(g.screen=="repair_fit","the flipped lamp accepts the paper straight from the drawer")
	tap(KEY_E);check(not g.world.identified and drawer.words.contains("碰不到"),"different positions do not identify the lamp")
	var prior:Vector2=drawer.at
	mouse(prior,true);pointer_move(drawer.PATCH);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(drawer.PATCH,false)
	check(drawer.at==prior and not g.world.identified,"leaving the window does not drop or fit the moving tracing")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	drag_piece(drawer.at,drawer.PATCH);tap(KEY_E)
	check(not g.world.identified and drawer.words.contains("另一头"),"overlapping the edge alone does not match a rotated hammer mark")
	tap(KEY_R);tap(KEY_R);tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	await reenter();drawer=g.repair_drawer;bag_pattern()
	check(g.screen=="repair_fit" and drawer.at.distance_to(drawer.PATCH)<1 and absf(drawer.angle+PI/6)<.01,"the inventory can reopen a partly aligned tracing after saving")
	click_book(drawer.TURN.get_center());await capture("把屉底旧纸样转到灯底，弯痕和瘪角叠在一起")
	click_book(drawer.PRESS.get_center())
	check(g.world.identified and g.notes.has("owner") and g.notes.has("lamp_pattern_fit"),"two matching features identify this lamp through the main investigation")
	finish_talk();use("home");approach("mother");tap(KEY_E)
	check(g.options.any(func(option):return str(option[0]).contains("灯")),"the mother can now be asked about the identified family lantern")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("REPAIR_DRAWER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
