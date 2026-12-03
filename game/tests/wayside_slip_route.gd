extends "res://tests/mother_walk_route.gd"

func settle()->void:walk_time(.7)

func point_out(index:int)->void:
	var s=g.wayslip
	var at:Vector2=(s.LOOK[index].get_center()-g.cam)*g.zoom_factor
	check(Rect2(0,0,960,540).has_point(at),"the depicted landmark is identifiable within the real scene")
	click_book(at)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("wayside-slips-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","请娘画一张去西渡的路笺")
	var slip=g.wayslip
	check(slip.available(g) and slip.opened(g) and slip.stage(g,"west")==0 and g.guide_target=="","the first drawing can be read without pinning an automatic destination")
	tap(KEY_L);tap(KEY_E)
	check(g.screen=="wayside_look" and slip.words.contains("身边") and slip.stage(g,"west")==0,"an indoor guess cannot credit the exterior doorway")
	tap(KEY_ESCAPE);use("exit");settle()
	tap(KEY_L);point_out(0)
	check(g.screen=="walk" and slip.stage(g,"west")==1,"compare the hanging net on the actual doorway from the street")
	tap(KEY_L);point_out(0)
	check(g.screen=="wayside_look" and slip.words.contains("不一样") and slip.stage(g,"west")==1,"the previous object does not fit the next drawing")
	tap(KEY_ESCAPE);click_book(slip.FOLD.get_center()+slip.paper_offset(g));check(not slip.opened(g),"a mouse folds the paper away")
	await reenter();slip=g.wayslip
	check(not slip.opened(g) and slip.stage(g,"west")==1,"a folded note remembers the next landmark")
	tap(KEY_Q);pick("娘的指路笺")
	check(slip.opened(g) and g.active=="hands","the same paper opens from the bag and leaves the hands free")
	walk(Vector2(463,694));settle();click_book(slip.COMPARE.get_center()+slip.paper_offset(g));point_out(1)
	check(slip.stage(g,"west")==2,"recognise the pair of pots under white flowers")
	walk(Vector2(500,722));settle();tap(KEY_L)
	if slip.selected!=2:tap(KEY_RIGHT)
	await capture("对着纸上小景认西渡的乌篷")
	tap(KEY_E)
	check(slip.stage(g,"west")==3 and g.notes.has("walked_west_slip") and not g.world.lamp,"identify the covered boat without taking the lamp")
	use("home");choose_at("mother","请娘画一张去茶铺的路笺")
	check(slip.stage(g,"west")==3 and slip.stage(g,"east")==0 and slip.route(g)=="east","ask for a different itinerary and preserve the first")
	use("exit");walk(Vector2(743,516));settle();tap(KEY_L);point_out(3)
	check(slip.stage(g,"east")==1,"compare the four posts on the bridge")
	walk(Vector2(1370,461));settle();tap(KEY_L);point_out(4)
	check(slip.stage(g,"east")==2,"recognize the kettle outside the shop before entering")
	use("tea");approach("kettle");settle();tap(KEY_L);tap(KEY_E)
	check(slip.stage(g,"east")==3 and g.notes.count("walked_tea_slip")==1 and g.notes.count("walked_west_slip")==1,"real indoor stove finishes the tea route")
	await capture("两岸的路认进手里")
	tap(KEY_P);key(KEY_M,true);walk_time(.5)
	check(g.minimap.expanded and g.minimap.cached_expanded and not slip.available(g),"the expanded map keeps its original map controls")
	key(KEY_M,false);g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("WAYSIDE_SLIP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
