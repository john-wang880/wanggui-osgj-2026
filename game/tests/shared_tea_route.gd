extends "res://tests/mothers_hand_route.gd"

func slide(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(e,true)

func put_down(source:Vector2,at:Vector2)->void:
	mouse(source,true);slide(at);mouse(at,false)

func brew(flowers:bool)->void:
	choose_at("teaman","借茶灶，冲一碗茶")
	tap(KEY_1)
	if flowers:tap(KEY_2)
	key(KEY_W,true);walk_time(2.3);key(KEY_W,false);tap(KEY_C);finish_talk()

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("shared-tea-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","牵娘的手，我来带路");use("exit")
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(731,523));finish_talk()
	stroll(Vector2(820,519));use("tea");walk_time(.5)
	check(g.room=="tea" and g.mother_walk.hand.joined(g) and g.local_spots.has("mother"),"enter the shop together after walking across the bridge")
	stroll(Vector2(407,719));walk_time(.5);tap(KEY_U)
	var waited:Vector2=g.mother_walk.foot
	use("exit");use("home");check(not g.local_spots.has("mother"),"no duplicate mother at home while she waits in the tea shop")
	use("exit");use("tea");check(g.mother_walk.mode=="waiting" and waited.distance_to(g.mother_walk.foot)<.5,"return to her original place by the tea table")
	brew(true)
	var original:Dictionary=g.tea_counter.cup(g).duplicate()
	choose_at("mother","和娘坐到窗边，分这碗茶")
	check(g.screen=="shared_tea" and not g.tea_counter.own(g),"sit and uncover the same sealed tea in front of her")
	if g.screen=="shared_tea":
		var table=g.shared_tea
		tap(KEY_E);check(not table.sipped[2],"an empty tea cup has no sip")
		mouse(table.POTS[0],true);slide(table.POTS[2]);walk_time(.6)
		await capture("窗边给娘分一盏桂花茶")
		walk_time(1.4)
		check(table.amounts[2]>0 and table.amounts[0]>0,"the near-full smaller cup still leaves some tea for the daughter")
		mouse(table.POTS[2],false);put_down(table.POTS[2],table.HAND.get_center())
		check(not table.sipped[2],"mother waits until her daughter has a share")
		mouse(table.POTS[2],true);slide(table.POTS[1]);walk_time(.56);mouse(table.POTS[1],false)
		check(table.amounts[1]>.07,"pour from a smaller cup into the other to rebalance")
		tap(KEY_A);key(KEY_W,true);walk_time(.2);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		var saved:Array=table.amounts.duplicate();walk_time(.5);key(KEY_W,false)
		check(table.amounts==saved and table.held==-1,"unfocused hands stop pouring")
		tap(KEY_ESCAPE);await reenter();choose_at("mother","回窗边，接着分茶");table=g.shared_tea
		for i in 3:check(is_equal_approx(table.amounts[i],saved[i]),"every pot keeps its fill level across a restart")
		check(table.brew.flowers==original.flowers and table.brew.leaves==original.leaves and is_equal_approx(table.brew.steep,original.steep) and is_equal_approx(saved[0]+saved[1]+saved[2],original.water),"all the original brewed water survives leaving and reloading")
		put_down(table.POTS[2],table.HAND.get_center());check(table.sipped[2] and table.words.contains("桂花"),"bring the real osmanthus cup to mother's painted hand")
		await capture("娘尝过窗边的桂花")
		tap(KEY_ESCAPE);await reenter();choose_at("mother","回窗边，接着分茶")
		tap(KEY_A);tap(KEY_E);check(g.screen=="talk" and g.notes.has("tea_together") and not g.world.has(table.SHARE) and not g.tea_counter.own(g),"the second sip completes this shared brew once")
		finish_talk();brew(false);choose_at("mother","和娘坐到窗边，分这碗茶")
		tap(KEY_D);key(KEY_W,true);walk_time(.35);key(KEY_W,false);tap(KEY_R)
		check(g.shared_tea.amounts[1]==0 and g.shared_tea.amounts[2]==0,"recombine both small cups")
		tap(KEY_ESCAPE);choose_at("teaman","收回窗边剩下的茶")
		check(g.tea_counter.own(g) and not g.tea_counter.cup(g).flowers and not g.world.has(table.SHARE),"a separately brewed plain bowl can be packed up with its remaining tea")
		choose_at("mother","我自己去找，娘先回家吧")
		for i in 1100:
			walk_time(.025)
			if g.mother_walk.location=="":break
		check(not g.local_spots.has("mother"),"dismissed mother physically walks to the shop door")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("SHARED_TEA ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
