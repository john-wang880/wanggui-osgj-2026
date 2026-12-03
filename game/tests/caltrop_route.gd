extends "res://tests/mother_walk_route.gd"

func haul(k:Key,t:float,fast:bool=false)->void:
	if fast:key(KEY_SHIFT,true)
	key(k,true);walk_time(t);key(k,false)
	if fast:key(KEY_SHIFT,false)

func caltrops()->Dictionary:return g.chestnuts.record(g.world)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("caltrop-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	var yoke=g.chestnuts;var at:Vector2=g.local_spots.chestnut_yoke.p
	click_book((at-g.cam)*g.zoom_factor);arrive()
	check(g.screen=="caltrop_yoke" and caltrops().left==6,"open the painted pair of baskets directly from the first room")
	await capture("两只竹篮一头重")
	click_book(yoke.side_center(0))
	check(caltrops().left==5 and caltrops().right==3,"transfer one visible caltrop to the other pan")
	tap(KEY_LEFT);tap(KEY_LEFT);tap(KEY_LEFT)
	check(caltrops().left==8 and caltrops().right==0,"every last fruit can move into one pan")
	click_book(yoke.LIFT.get_center())
	check(g.screen=="walk" and yoke.carrying(g) and not g.local_spots.has("chestnut_yoke"),"the two baskets leave the floor and move with the girl")
	haul(KEY_S,.97,true);haul(KEY_D,.27,true);walk_time(.12)
	check(caltrops().has("loose") and caltrops().left+caltrops().right==7,"rushing with an unbalanced load spills a real fruit on the floor")
	await capture("菱角滚在挑担人的脚边")
	await reenter();yoke=g.chestnuts
	check(yoke.carrying(g) and g.local_spots.has("loose_caltrop"),"the same shoulder load and the fallen fruit return after loading")
	if g.local_spots.has("loose_caltrop"):
		var fruit:Vector2=g.local_spots.loose_caltrop.p
		approach("loose_caltrop");click_book((fruit-Vector2(0,3)-g.cam)*g.zoom_factor);arrive()
	check(not caltrops().has("loose") and caltrops().left+caltrops().right==8,"approach and pick up the fruit")
	tap(KEY_J)
	check(g.screen=="caltrop_yoke" and caltrops().room=="home","set the real load down to redistribute it")
	while caltrops().left>caltrops().right:tap(KEY_RIGHT)
	check(caltrops().left==4 and caltrops().right==4,"equalize the two sides with the keyboard")
	walk_time(.6);check(absf(g.chestnuts.tilt)<.01,"the balanced pole settles visibly level")
	await capture("两篮齐平再挑上肩")
	tap(KEY_ESCAPE);await reenter()
	check(caltrops().state=="set" and caltrops().at.distance_to(g.hero)<2,"save and resume at the exact place the load was set down")
	use("chestnut_yoke");tap(KEY_E);use("exit")
	check(g.room=="street" and yoke!=g.chestnuts and g.chestnuts.carrying(g),"carry the balanced load through the original door")
	walk(Vector2(386,513));walk_time(.45)
	await capture("出家门挑菱角去西渡")
	approach("boatwoman");choose_at("boatwoman","把菱角送给沈娘")
	check(caltrops().state=="given" and caltrops().received==8 and g.notes.has("caltrop_quay"),"the present reaches Shen's hands in full")
	await reenter()
	check(caltrops().state=="given" and g.notes.count("caltrop_quay")==1 and not g.world.get("met_father",false),"delivery stands on its own after a restart")
	g.hush();g.writer.poll(true);await create_timer(.28).timeout;cleanup();await create_timer(.28).timeout
	print("CALTROP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
