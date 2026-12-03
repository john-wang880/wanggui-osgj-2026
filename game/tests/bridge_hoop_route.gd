extends "res://tests/mother_walk_route.gd"

func cycle(right:bool,pointer:bool)->void:
	var keycode:=KEY_D if right else KEY_A
	key(keycode,true)
	if pointer:click_book(g.hoop.BUTTON.get_center())
	else:tap(KEY_K)
	walk_time(.52);key(keycode,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("hoop-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	var toy=g.hoop
	walk(toy.START-Vector2(27,0));walk_time(.25)
	var at:Vector2=(toy.prop_box().get_center()-g.cam)*g.zoom_factor
	click_book(at);check(toy.upright and toy.velocity==Vector2.ZERO,"pick up the actual red-bound hoop from the paving")
	cycle(true,false);cycle(true,true)
	check(toy.foot.x>toy.WEST.x and toy.side==1 and not g.notes.has("rolled_bridge"),"push from the western chalk mark and pursue along the bridge")
	var p:Vector2=toy.foot
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);walk_time(.45)
	check(toy.foot==p,"losing application focus freezes the wheel")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.31).timeout;cleanup();spawn();tap(KEY_ENTER);toy=g.hoop
	check(toy.foot.distance_to(p)<1 and toy.side==1 and toy.velocity.length()>40,"resume a moving hoop between the two markers")
	cycle(true,true);walk_time(.02)
	await capture("追着红线头把铁环推上柳桥")
	for i in 8:
		if g.notes.has("rolled_bridge"):break
		cycle(true,i%2==0)
	check(g.notes.has("rolled_bridge") and toy.foot.x>=toy.EAST.x,"a real moving hoop passes both chalk lines without toppling")
	walk_time(3.1)
	check(not toy.upright and toy.foot.x>g.hero.x+74,"let it run away and fall to the paving")
	var rest:Vector2=toy.foot
	tap(KEY_K);check(not toy.upright and toy.foot==rest,"cannot summon a distant hoop with the rod")
	await reenter();toy=g.hoop
	check(toy.foot.distance_to(rest)<1 and not toy.upright,"fallen iron remains in the actual street after quitting")
	walk(toy.foot-Vector2(22,0));walk_time(.15);tap(KEY_K)
	key(KEY_W,true);tap(KEY_K);walk_time(.30);key(KEY_W,false);walk_time(3)
	check(not toy.upright and toy.foot.y<rest.y-25 and g.Map.on_floor("street",toy.foot,g.world),"an off-course push catches the edge and leaves the wheel on reachable paving")
	approach(toy.ID);tap(KEY_E);check(toy.upright,"stand the wheel upright after hitting an edge")
	use("tea");use("exit");check(not g.hoop.upright and g.hoop.foot.y<rest.y-25,"visiting another room lays the same hoop down in the street")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.23).timeout
	print("BRIDGE_HOOP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
