extends "res://tests/scene_walk_route.gd"

func point_world(at:Vector2)->void:
	var screen_point:Vector2=(at-g.cam)*g.zoom_factor
	check(Rect2(0,0,960,540).has_point(screen_point),"the player can see the next thing they click")
	click_book(screen_point)
	arrive()
	g._process(.4)

func row(caption:String)->void:
	var i:int=g.menu_items().find(caption)
	check(i>=0,"menu contains "+caption)
	if i<0:return
	if g.renderer.inspecting_hand_lamp():
		click_book(g.renderer.Study.TAGS[i].get_center())
		return
	var box:Rect2=g.renderer.front_menu_box()
	click_book(box.get_center()+Vector2.DOWN*i*box.size.y)

func dismiss()->void:
	for i in 5:
		if g.screen!="talk":return
		var card: Rect2 = g.renderer.speech_rect()
		if not card.has_area():
			click_book(g.renderer.dialog_hit_box().get_center())
			continue
		var found := false
		for button in g.renderer.Voice.buttons(g.renderer, g, card):
			if button.code == KEY_E:
				click_book(button.box.get_center())
				found = true
				break
		check(found, "the floating portrait has a visible continue action")
	check(g.screen!="talk","the object narration can be read by clicking it")

func mouse(at:Vector2,down:bool)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=g.renderer.get_global_transform_with_canvas()*at;e.pressed=down
	root.push_input(e,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("west-point-%d.cfg"%Time.get_ticks_usec())
	spawn()
	row("开始行走")
	point_world(Vector2(370,744))
	point_world(Vector2(380,854))
	point_world(Vector2(383,951))
	check(g.screen=="walk" and g.room=="street","walk to the painted threshold and leave home")
	if g.room=="street":
		point_world(Vector2(454,620))
		check(g.screen=="interact" and g.source=="rack","walking to the painted hook opens the actual lending bench")
		if g.screen=="interact":
			row("拿起借用台上的长钩")
			check(g.world.hook and g.active=="hook","choose the hook at its real menu row")
			dismiss()
			await capture("搭着长钩找木托")
			point_world(Vector2(565,704))
			check(g.screen=="landing_lamp","click the floating tray and approach it from the low steps")
			if g.screen=="landing_lamp":
				var base:Vector2=g.renderer.EDDY_FLOAT
				var branch:Vector2=g.renderer.lamp_part(0,0,base)
				var ring:Vector2=g.renderer.lamp_part(2,0,base)
				mouse(branch,true);mouse(branch+Vector2(-221,4),false);g._process(.7)
				mouse(ring,true);mouse(ring+Vector2(-483,36),false);g._process(1.2)
				check(g.world.lamp and g.source=="lamp_detail","bring the tray to the lamp inspection screen")
				await capture("捞起木托以后")
				row("翻看灯底的补片")
				check(g.screen=="lamp_marks" and not g.world.identified,"picking up the lamp reveals no evidence by itself")
				var handle:Vector2=g.lamp_marks.BODY_BOX.get_center()
				mouse(handle,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(handle+Vector2.DOWN*125,false)
				check(not g.lamp_marks.turned,"losing focus releases the lamp")
				mouse(handle,true);mouse(handle+Vector2.DOWN*15,false)
				check(not g.lamp_marks.turned and not g.world.identified,"the lamp settles back after a short pull")
				click_book(g.lamp_marks.CLOSE.get_center());row("翻看灯底的补片")
				mouse(handle,true);mouse(handle+Vector2.DOWN*121,false)
				check(g.lamp_marks.turned,"the player turns the lamp over by dragging")
				await capture("翻灯辨痕")
				click_book(g.lamp_marks.SPOTS[2]);click_book(g.lamp_marks.SPOTS[0]);click_book(Vector2(170,333))
				check(g.screen=="lamp_marks" and not g.world.identified,"ordinary scratches, rivet and blank area preserve the mystery")
				click_book(g.lamp_marks.SPOTS[1]);dismiss()
				check(g.world.identified and g.notes.has("owner"),"the player can identify the lamp by mouse")
				check(g.scene_walk.target_at(g,Vector2(565,704))=="","no floating lamp remains in the empty water")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.3).timeout
	print("WEST_POINTER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
