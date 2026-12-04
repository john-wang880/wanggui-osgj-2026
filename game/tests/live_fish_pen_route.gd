extends "res://tests/quay_fishing_route.gd"

func drag_to(a:Vector2,b:Vector2)->void:
	mouse(a,true)
	var e:=InputEventMouseMotion.new();e.position=g.renderer.get_global_transform_with_canvas()*b;root.push_input(e,true)
	mouse(b,false)

func take_carp()->Dictionary:
	fish_from_rod();click_book(g.fishing.school());wait_for_bite();play_fish();tap(KEY_E);tap(KEY_ESCAPE)
	check(g.world.get("quay_carp_basket",false),"carry the fish caught on the real rod")
	return g.fish_pen.basket(g).duplicate()

func pen()->void:
	use(g.fish_pen.ID)
	check(g.screen=="live_fish_pen","reach the pen from the west landing")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("reed-pen-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");var p=g.fish_pen
	approach(p.ID);g._process(.4);point_world(p.PROP.get_center())
	check(g.screen=="live_fish_pen" and p.swimmers.is_empty(),"click the actual bamboo pen to inspect an empty enclosure")
	tap(KEY_1);check(p.swimmers.is_empty() and not g.notes.has("west_pen_stock"),"an empty creel supplies no fish")
	tap(KEY_ESCAPE)
	var first:=take_carp();pen()
	drag_to(p.BANK.get_center(),Vector2(59,415))
	check(g.world.has("quay_carp_basket") and p.swimmers.is_empty(),"tilting onto the dry steps keeps the fish in the basket")
	drag_to(p.BANK.get_center(),Vector2(353,308));check(p.swimmers.size()==1 and p.residents(g)[0]==first and not g.carried_items().has(g.Story.ITEMS.carp),"the actual individual swims out of the carried creel")
	tap(KEY_ESCAPE);var second:=take_carp();pen();tap(KEY_1)
	check(p.swimmers.size()==2 and int(first.kind)!=int(second.kind),"a second catch has its own markings")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");g.writer.poll(true)
	g.hush();await create_timer(.24).timeout;cleanup();spawn();tap(KEY_ENTER);pen();p=g.fish_pen
	check(p.residents(g)==[first,second] and p.swimmers.size()==2,"both individual fish return when the saved walk reopens")
	var near_first:=Vector2(191,318)
	drag_to(p.DISH.get_center(),near_first)
	check(p.eater==first.id and not g.notes.has("west_pen_feed"),"the nearest fish turns before the rice is eaten")
	wait_water(.23);await capture("西渡鱼围里先转过来的是浅金尾")
	wait_water(4);check(not p.grain.is_finite() and g.notes.has("west_pen_feed"),"seeing the fish reach the rice records feeding")
	mouse(p.DISH.get_center(),true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(p.OUTLET,false)
	check(p.hand=="" and not p.grain.is_finite(),"switching away returns the pinch to the dish")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	drag_to(p.DISH.get_center(),p.OUTLET);wait_water(8.)
	check(p.residents(g).size()==2 and p.grain.is_finite(),"rice beyond the shut net cannot take any fish out")
	var id:int=p.eater
	click_book(p.PIN);wait_water(.15)
	await capture("红绳竹门外还有几粒米")
	wait_water(4.)
	check(p.residents(g).size()==1 and p.residents(g)[0].id!=id and g.notes.has("west_pen_river"),"just the fish that reached the open gate returns to the river")
	tap(KEY_ESCAPE);var third:=take_carp();pen();tap(KEY_1)
	tap(KEY_ESCAPE);var fourth:=take_carp();pen();tap(KEY_1)
	tap(KEY_ESCAPE);var fifth:=take_carp();pen();tap(KEY_1)
	check(p.residents(g).size()==3 and p.basket(g)==fifth and g.world.get("quay_carp_basket",false),"a full pen preserves the fish in hand")
	check(p.residents(g).has(third) and p.residents(g).has(fourth),"later catches keep their own sizes and colors")
	tap(KEY_ESCAPE);g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	# v0.9.85 stored just the two possession flags. A basket and a landed fish can coexist.
	var cfg:=ConfigFile.new();check(cfg.load(chapter_file)==OK,"read the existing save for migration coverage")
	var snapshot:Dictionary=cfg.get_value("episode","data")
	for name_ in ["west_carp_live","west_carp_creel","west_carp_count","west_pen_fish"]:snapshot.world.erase(name_)
	snapshot.world["quay_carp_landed"]=true;snapshot.world["quay_carp_basket"]=true
	chapter_file=dest.path_join("older-creel-%d.cfg"%Time.get_ticks_usec());cfg.set_value("episode","data",snapshot);cfg.save(chapter_file)
	spawn();tap(KEY_ENTER);pen();tap(KEY_1);tap(KEY_ESCAPE);fish_from_rod();tap(KEY_E);tap(KEY_ESCAPE);pen();tap(KEY_1)
	var old:Array=g.fish_pen.residents(g)
	check(old.size()==2 and old[0].id!=old[1].id,"both catches from an older save can enter the pen as distinct residents")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("LIVE_FISH_PEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
