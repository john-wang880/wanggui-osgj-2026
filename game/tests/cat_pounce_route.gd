extends "res://tests/hand_to_person_route.gd"

func phase(which:int,limit:=4.)->bool:
	for i in ceili(limit*90):
		if g.cat_pounce.mood==which:return true
		g._process(1./90)
	return false

func snapshot(label_:String)->void:
	if not graphics or not failures.is_empty():return
	g.renderer.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(label_+".png"))==OK,"capture the live leap")

func tug(at:Vector2)->void:
	var toy=g.cat_pounce
	mouse(toy.aim,true);lift_at(at);mouse(at,false)

func board_play()->void:
	var c=g.cat_pounce
	tug(Vector2(505,280))
	check(phase(c.Mood.LEAP),"lowering the actual moving hopper brings the cat into a leap")
	var target:Vector2=c.jump_at
	tug(Vector2(830,126))
	check(c.jump_at==target,"once airborne, the cat cannot turn toward a new rod position")
	check(phase(c.Mood.REST) and not c.pinned and not g.notes.has("cat_hopper_shelf"),"lifting the reed away makes a genuine miss")
	flow(1.25);tug(Vector2(572,304))
	check(phase(c.Mood.LEAP),"a second invitation can begin from the new landing")
	flow(.28);await snapshot("橘子探出白爪去扑草蚱蜢")
	check(phase(c.Mood.PIN) and c.toy.distance_to(c.paw)<1.,"only physical paw contact pins the toy")
	tug(Vector2(c.paw.x,127));flow(.9)
	check(c.pinned and not g.notes.has("cat_hopper_shelf"),"pulling the string tight cannot take a catch away")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var time:float=c.clock
	flow(.7);check(c.clock==time and c.held.is_empty(),"focus loss stops the little chase")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	tug(Vector2(c.paw.x,390));flow(.73)
	check(g.notes.has("cat_hopper_shelf") and not g.world.get("cat_home",false),"release slack lets the cat point toward the stool, without moving the furniture")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("pounce-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("perch","用草蚱蜢逗一逗橘子")
	var c=g.cat_pounce
	check(g.screen=="cat_pounce" and not g.world.get("cat_home",false),"visit the net shed from a fresh title without moving a stool first")
	flow(1.4);check(c.mood==c.Mood.WATCH,"a still toy does not score by itself")
	await board_play();tap(KEY_ESCAPE);await reenter()
	choose_at("perch","蹲下给橘子挪地方");var stool=g.cat_stool
	check(stool.feedback.contains("伸爪") and not g.world.get("basket_aside",false),"the cat's actual previous game changes what the player notices")
	click_book(c.BUTTON.get_center());tap(KEY_ESCAPE)
	check(g.screen=="cat_stool","put the rod back and return to the same work on the stool")
	drag_piece(stool.basket-Vector2(0,26),stool.on_stones(g.Wharf.BASKET_DRY)-Vector2(0,26))
	drag_piece(stool.stool-Vector2(0,25),stool.on_stones(g.Wharf.STOOL)-Vector2(0,25))
	tap(KEY_ESCAPE);walk(Vector2(237,531))
	check(g.world.get("cat_home",false),"the shelf and the newly accessible mat are different places")
	choose_at("basket","用草蚱蜢逗一逗橘子");c=g.cat_pounce
	var start:Vector2=c.aim
	key(KEY_LEFT,true);key(KEY_DOWN,true);flow(.47);key(KEY_LEFT,false);key(KEY_DOWN,false)
	check(c.aim.distance_to(start)>125 and g.screen=="cat_pounce","the keyboard actually moves the rod")
	check(phase(c.Mood.PIN,5.),"a keyboard-led invitation can reach the paws on the mat")
	key(KEY_DOWN,true);flow(.65);key(KEY_DOWN,false);flow(.65)
	check(g.notes.has("cat_hopper_mat") and g.notes.has("cat_hopper_shelf"),"the cat returns the toy onto the mat after the line goes slack")
	await snapshot("橘子在西渡席上拨回草蚱蜢")
	tap(KEY_ESCAPE);await reenter()
	check(g.notes.has("cat_hopper_mat") and g.world.get("cat_home",false),"both memories and the real cat's place persist")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.22).timeout
	print("CAT_POUNCE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
